import { describe, it } from 'node:test';
import assert from 'node:assert/strict';

// We test the validator middleware functions by calling them with mock req/res/next
import {
  validateRegister,
  validateLogin,
  validateRefreshToken,
  validateOnboarding,
  validateCreateBusiness,
  validateUuidParam,
} from '../../src/middleware/validate.js';

function mockReqResNext(body = {}, params = {}) {
  const req = { body, params };
  let statusCode = null;
  let responseBody = null;
  let nextCalled = false;

  const res = {
    status(code) {
      statusCode = code;
      return res;
    },
    json(data) {
      responseBody = data;
      return res;
    },
  };

  const next = () => {
    nextCalled = true;
  };

  return { req, res, next, getStatus: () => statusCode, getBody: () => responseBody, wasNextCalled: () => nextCalled };
}

describe('Validation Middleware', () => {
  describe('validateRegister', () => {
    it('should reject empty email', () => {
      const { req, res, next, getStatus } = mockReqResNext({ email: '', password: 'ValidPass1!', name: 'Test' });
      validateRegister(req, res, next);
      assert.strictEqual(getStatus(), 400);
    });

    it('should reject invalid email format', () => {
      const { req, res, next, getStatus } = mockReqResNext({ email: 'notanemail', password: 'ValidPass1!', name: 'Test' });
      validateRegister(req, res, next);
      assert.strictEqual(getStatus(), 400);
    });

    it('should reject password shorter than 8 chars', () => {
      const { req, res, next, getStatus } = mockReqResNext({ email: 'a@b.com', password: 'short', name: 'Test' });
      validateRegister(req, res, next);
      assert.strictEqual(getStatus(), 400);
    });

    it('should reject empty name', () => {
      const { req, res, next, getStatus } = mockReqResNext({ email: 'a@b.com', password: 'ValidPass1!', name: '' });
      validateRegister(req, res, next);
      assert.strictEqual(getStatus(), 400);
    });

    it('should pass valid registration data and normalize email', () => {
      const { req, res, next, wasNextCalled } = mockReqResNext({
        email: '  Test@Example.COM  ',
        password: 'SecurePass123',
        name: '  Harish  ',
        phone: ' +919999900000 ',
      });
      validateRegister(req, res, next);
      assert.strictEqual(wasNextCalled(), true);
      assert.strictEqual(req.body.email, 'test@example.com');
      assert.strictEqual(req.body.name, 'Harish');
      assert.strictEqual(req.body.phone, '+919999900000');
    });
  });

  describe('validateLogin', () => {
    it('should reject missing email', () => {
      const { req, res, next, getStatus } = mockReqResNext({ password: 'pass' });
      validateLogin(req, res, next);
      assert.strictEqual(getStatus(), 400);
    });

    it('should reject empty password', () => {
      const { req, res, next, getStatus } = mockReqResNext({ email: 'a@b.com', password: '' });
      validateLogin(req, res, next);
      assert.strictEqual(getStatus(), 400);
    });

    it('should pass valid login data', () => {
      const { req, res, next, wasNextCalled } = mockReqResNext({ email: 'User@Test.com', password: 'pass123' });
      validateLogin(req, res, next);
      assert.strictEqual(wasNextCalled(), true);
      assert.strictEqual(req.body.email, 'user@test.com');
    });
  });

  describe('validateRefreshToken', () => {
    it('should reject missing refreshToken', () => {
      const { req, res, next, getStatus } = mockReqResNext({});
      validateRefreshToken(req, res, next);
      assert.strictEqual(getStatus(), 400);
    });

    it('should reject empty string refreshToken', () => {
      const { req, res, next, getStatus } = mockReqResNext({ refreshToken: '   ' });
      validateRefreshToken(req, res, next);
      assert.strictEqual(getStatus(), 400);
    });

    it('should pass valid refreshToken', () => {
      const { req, res, next, wasNextCalled } = mockReqResNext({ refreshToken: '  abc.def.ghi  ' });
      validateRefreshToken(req, res, next);
      assert.strictEqual(wasNextCalled(), true);
      assert.strictEqual(req.body.refreshToken, 'abc.def.ghi');
    });
  });

  describe('validateOnboarding', () => {
    it('should reject business name shorter than 2 characters', () => {
      const { req, res, next, getStatus } = mockReqResNext({ name: 'A' });
      validateOnboarding(req, res, next);
      assert.strictEqual(getStatus(), 400);
    });

    it('should reject invalid slug format', () => {
      const { req, res, next, getStatus } = mockReqResNext({ name: 'Valid Store', slug: 'BAD SLUG!!' });
      validateOnboarding(req, res, next);
      assert.strictEqual(getStatus(), 400);
    });

    it('should pass valid onboarding payload and normalize', () => {
      const { req, res, next, wasNextCalled } = mockReqResNext({
        name: '  My Supermarket  ',
        category: '  Grocery  ',
        slug: 'my-supermarket',
        currency: 'inr',
      });
      validateOnboarding(req, res, next);
      assert.strictEqual(wasNextCalled(), true);
      assert.strictEqual(req.body.name, 'My Supermarket');
      assert.strictEqual(req.body.category, 'Grocery');
      assert.strictEqual(req.body.currency, 'INR');
    });
  });

  describe('validateCreateBusiness', () => {
    it('should reject empty business name', () => {
      const { req, res, next, getStatus } = mockReqResNext({ name: '' });
      validateCreateBusiness(req, res, next);
      assert.strictEqual(getStatus(), 400);
    });

    it('should reject invalid slug format', () => {
      const { req, res, next, getStatus } = mockReqResNext({ name: 'Valid', slug: 'NOT-Valid!' });
      validateCreateBusiness(req, res, next);
      assert.strictEqual(getStatus(), 400);
    });

    it('should pass valid business creation data', () => {
      const { req, res, next, wasNextCalled } = mockReqResNext({ name: '  Test Business  ' });
      validateCreateBusiness(req, res, next);
      assert.strictEqual(wasNextCalled(), true);
      assert.strictEqual(req.body.name, 'Test Business');
    });
  });

  describe('validateUuidParam', () => {
    it('should reject non-UUID params', () => {
      const { req, res, next, getStatus } = mockReqResNext({}, { id: 'not-a-uuid' });
      validateUuidParam('id')(req, res, next);
      assert.strictEqual(getStatus(), 400);
    });

    it('should pass a valid UUID', () => {
      const { req, res, next, wasNextCalled } = mockReqResNext({}, { id: 'a1b2c3d4-e5f6-4890-abcd-ef1234567890' });
      validateUuidParam('id')(req, res, next);
      assert.strictEqual(wasNextCalled(), true);
    });
  });
});
