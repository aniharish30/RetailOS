import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { prisma } from '../../src/config/prisma.js';
import { requireMembership, authenticate } from '../../src/middleware/auth.js';
import { generateTokenPair } from '../../src/utils/token.js';

function mockReqRes(headers = {}, params = {}, query = {}, body = {}, user = null) {
  const req = {
    headers: { ...headers },
    params: { ...params },
    query: { ...query },
    body: { ...body },
    user,
  };
  let statusCode = 200;
  let responseData = null;
  let nextCalled = false;
  let nextError = null;

  const res = {
    status(code) {
      statusCode = code;
      return res;
    },
    json(data) {
      responseData = data;
      return res;
    },
  };

  const next = (err) => {
    nextCalled = true;
    nextError = err;
  };

  return {
    req,
    res,
    next,
    getStatus: () => statusCode,
    getData: () => responseData,
    wasNextCalled: () => nextCalled,
    getNextError: () => nextError,
  };
}

describe('Tenant Isolation & Role Authorization Middleware (requireMembership)', () => {
  const mockUser = { id: '11111111-1111-4111-a111-111111111111', email: 'owner@retailos.dev' };
  const mockBusinessId = '22222222-2222-4222-a222-222222222222';

  it('should return 401 if user is not authenticated', async () => {
    const { req, res, next, getStatus, getData } = mockReqRes({}, {}, {}, {}, null);
    const middleware = requireMembership(['OWNER']);
    await middleware(req, res, next);

    assert.strictEqual(getStatus(), 401);
    assert.strictEqual(getData().error, 'Unauthorized');
  });

  it('should return 400 if target business ID is not provided in headers, params, query, or body', async () => {
    const { req, res, next, getStatus, getData } = mockReqRes({}, {}, {}, {}, mockUser);
    const middleware = requireMembership(['OWNER']);
    await middleware(req, res, next);

    assert.strictEqual(getStatus(), 400);
    assert.strictEqual(getData().error, 'MissingBusinessId');
  });

  it('should return 403 Forbidden if user is NOT a member of the requested business (Tenant Isolation)', async () => {
    const origFindUnique = prisma.membership.findUnique;
    prisma.membership.findUnique = async () => null;

    try {
      const { req, res, next, getStatus, getData } = mockReqRes(
        { 'x-business-id': mockBusinessId },
        {},
        {},
        {},
        mockUser
      );
      const middleware = requireMembership(['OWNER']);
      await middleware(req, res, next);

      assert.strictEqual(getStatus(), 403);
      assert.strictEqual(getData().error, 'Forbidden');
      assert.ok(getData().message.includes('do not have membership'));
    } finally {
      prisma.membership.findUnique = origFindUnique;
    }
  });

  it('should return 403 Forbidden if user role is not allowed (Role-Based Access Control)', async () => {
    const origFindUnique = prisma.membership.findUnique;
    prisma.membership.findUnique = async () => ({
      id: 'mem-1',
      userId: mockUser.id,
      businessId: mockBusinessId,
      role: 'CASHIER', // Cashier attempting owner/manager action
      business: { id: mockBusinessId, name: 'Target Store', branches: [] },
    });

    try {
      const { req, res, next, getStatus, getData } = mockReqRes(
        { 'x-business-id': mockBusinessId },
        {},
        {},
        {},
        mockUser
      );
      const middleware = requireMembership(['OWNER', 'MANAGER']);
      await middleware(req, res, next);

      assert.strictEqual(getStatus(), 403);
      assert.strictEqual(getData().error, 'Forbidden');
      assert.ok(getData().message.includes('Requires one of the following roles'));
    } finally {
      prisma.membership.findUnique = origFindUnique;
    }
  });

  it('should allow access and attach tenant context when membership and role are valid', async () => {
    const fakeBusiness = { id: mockBusinessId, name: 'Target Store', branches: [{ id: 'br-1', name: 'Main' }] };
    const fakeMembership = {
      id: 'mem-1',
      userId: mockUser.id,
      businessId: mockBusinessId,
      role: 'OWNER',
      business: fakeBusiness,
    };

    const origFindUnique = prisma.membership.findUnique;
    prisma.membership.findUnique = async () => fakeMembership;

    try {
      const { req, res, next, wasNextCalled } = mockReqRes(
        { 'x-business-id': mockBusinessId },
        {},
        {},
        {},
        mockUser
      );
      const middleware = requireMembership(['OWNER']);
      await middleware(req, res, next);

      assert.strictEqual(wasNextCalled(), true);
      assert.deepStrictEqual(req.membership, fakeMembership);
      assert.deepStrictEqual(req.business, fakeBusiness);
      assert.strictEqual(req.businessId, mockBusinessId);
    } finally {
      prisma.membership.findUnique = origFindUnique;
    }
  });
});

describe('Authentication Middleware (authenticate)', () => {
  const activeUser = {
    id: '33333333-3333-4333-a333-333333333333',
    email: 'auth_user@retailos.dev',
    name: 'Auth User',
    phone: null,
    isActive: true,
  };

  it('should return 401 if Authorization header is missing', async () => {
    const { req, res, next, getStatus, getData } = mockReqRes();
    await authenticate(req, res, next);

    assert.strictEqual(getStatus(), 401);
    assert.strictEqual(getData().error, 'Unauthorized');
  });

  it('should return 401 if token is malformed', async () => {
    const { req, res, next, getStatus, getData } = mockReqRes({ authorization: 'Bearer bad.token.here' });
    await authenticate(req, res, next);

    assert.strictEqual(getStatus(), 401);
    assert.strictEqual(getData().error, 'Unauthorized');
  });

  it('should return 401 if user account is deactivated in database', async () => {
    const tokens = generateTokenPair(activeUser);
    const origFindUnique = prisma.user.findUnique;
    prisma.user.findUnique = async () => ({
      ...activeUser,
      isActive: false, // Deactivated
    });

    try {
      const { req, res, next, getStatus, getData } = mockReqRes({
        authorization: `Bearer ${tokens.accessToken}`,
      });
      await authenticate(req, res, next);

      assert.strictEqual(getStatus(), 401);
      assert.ok(getData().message.includes('deactivated'));
    } finally {
      prisma.user.findUnique = origFindUnique;
    }
  });

  it('should authenticate active user and attach req.user', async () => {
    const tokens = generateTokenPair(activeUser);
    const origFindUnique = prisma.user.findUnique;
    prisma.user.findUnique = async () => activeUser;

    try {
      const { req, res, next, wasNextCalled } = mockReqRes({
        authorization: `Bearer ${tokens.accessToken}`,
      });
      await authenticate(req, res, next);

      assert.strictEqual(wasNextCalled(), true);
      assert.strictEqual(req.user.id, activeUser.id);
      assert.strictEqual(req.user.email, activeUser.email);
    } finally {
      prisma.user.findUnique = origFindUnique;
    }
  });
});
