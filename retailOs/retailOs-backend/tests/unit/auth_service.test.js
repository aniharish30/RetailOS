import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { prisma } from '../../src/config/prisma.js';
import { AuthService } from '../../src/services/authService.js';
import { OnboardingService } from '../../src/services/onboardingService.js';
import { hashPassword } from '../../src/utils/password.js';
import { generateTokenPair, hashToken } from '../../src/utils/token.js';

describe('AuthService (with safe mocks)', () => {
  const dummyUser = {
    id: '44444444-4444-4444-a444-444444444444',
    email: 'merchant@retailos.in',
    name: 'Merchant User',
    phone: '+919876543210',
    isActive: true,
    createdAt: new Date(),
  };

  describe('register', () => {
    it('should throw 409 Conflict if email already exists', async () => {
      const origFindUnique = prisma.user.findUnique;
      prisma.user.findUnique = async () => ({ id: 'existing-id' });

      try {
        await assert.rejects(
          async () => {
            await AuthService.register({
              email: dummyUser.email,
              password: 'StrongPassword123!',
              name: dummyUser.name,
            });
          },
          (err) => {
            assert.strictEqual(err.statusCode, 409);
            assert.ok(err.message.includes('already exists'));
            return true;
          }
        );
      } finally {
        prisma.user.findUnique = origFindUnique;
      }
    });

    it('should register successfully and never return passwordHash', async () => {
      const origFindUnique = prisma.user.findUnique;
      const origUserCreate = prisma.user.create;
      const origTokenCreate = prisma.refreshToken.create;

      prisma.user.findUnique = async () => null;
      prisma.user.create = async () => dummyUser;
      prisma.refreshToken.create = async () => ({ id: 'tok-1' });

      try {
        const result = await AuthService.register({
          email: dummyUser.email,
          password: 'StrongPassword123!',
          name: dummyUser.name,
          phone: dummyUser.phone,
        });

        assert.strictEqual(result.user.email, dummyUser.email);
        assert.strictEqual(result.user.passwordHash, undefined);
        assert.ok(typeof result.tokens.accessToken === 'string');
        assert.ok(typeof result.tokens.refreshToken === 'string');
      } finally {
        prisma.user.findUnique = origFindUnique;
        prisma.user.create = origUserCreate;
        prisma.refreshToken.create = origTokenCreate;
      }
    });
  });

  describe('login', () => {
    it('should throw 401 if user does not exist', async () => {
      const origFindUnique = prisma.user.findUnique;
      prisma.user.findUnique = async () => null;

      try {
        await assert.rejects(
          async () => {
            await AuthService.login({ email: 'unknown@example.com', password: 'Password123!' });
          },
          (err) => {
            assert.strictEqual(err.statusCode, 401);
            assert.strictEqual(err.message, 'Invalid email or password.');
            return true;
          }
        );
      } finally {
        prisma.user.findUnique = origFindUnique;
      }
    });

    it('should throw 403 if account is deactivated', async () => {
      const origFindUnique = prisma.user.findUnique;
      prisma.user.findUnique = async () => ({
        ...dummyUser,
        isActive: false,
        memberships: [],
      });

      try {
        await assert.rejects(
          async () => {
            await AuthService.login({ email: dummyUser.email, password: 'Password123!' });
          },
          (err) => {
            assert.strictEqual(err.statusCode, 403);
            assert.ok(err.message.includes('deactivated'));
            return true;
          }
        );
      } finally {
        prisma.user.findUnique = origFindUnique;
      }
    });

    it('should throw 401 if password does not match', async () => {
      const realHash = await hashPassword('CorrectPassword123!');
      const origFindUnique = prisma.user.findUnique;
      prisma.user.findUnique = async () => ({
        ...dummyUser,
        passwordHash: realHash,
        memberships: [],
      });

      try {
        await assert.rejects(
          async () => {
            await AuthService.login({ email: dummyUser.email, password: 'WrongPassword456!' });
          },
          (err) => {
            assert.strictEqual(err.statusCode, 401);
            assert.strictEqual(err.message, 'Invalid email or password.');
            return true;
          }
        );
      } finally {
        prisma.user.findUnique = origFindUnique;
      }
    });

    it('should log in successfully with correct credentials and return memberships', async () => {
      const realHash = await hashPassword('CorrectPassword123!');
      const mockBusiness = {
        id: 'biz-1',
        name: 'SuperMart',
        slug: 'supermart',
        category: 'Grocery',
        currency: 'INR',
        branches: [{ id: 'br-1', name: 'Main Branch' }],
      };

      const origFindUnique = prisma.user.findUnique;
      const origTokenCreate = prisma.refreshToken.create;

      prisma.user.findUnique = async () => ({
        ...dummyUser,
        passwordHash: realHash,
        memberships: [
          {
            id: 'mem-1',
            role: 'OWNER',
            isDefault: true,
            business: mockBusiness,
          },
        ],
      });
      prisma.refreshToken.create = async () => ({ id: 'tok-2' });

      try {
        const result = await AuthService.login({ email: dummyUser.email, password: 'CorrectPassword123!' });

        assert.strictEqual(result.user.id, dummyUser.id);
        assert.strictEqual(result.user.passwordHash, undefined);
        assert.strictEqual(result.user.memberships.length, 1);
        assert.strictEqual(result.user.memberships[0].role, 'OWNER');
        assert.ok(typeof result.tokens.accessToken === 'string');
        assert.ok(typeof result.tokens.refreshToken === 'string');
      } finally {
        prisma.user.findUnique = origFindUnique;
        prisma.refreshToken.create = origTokenCreate;
      }
    });
  });

  describe('refresh', () => {
    it('should throw 401 for an invalid or forged refresh token string', async () => {
      await assert.rejects(
        async () => {
          await AuthService.refresh('not.a.valid.jwt');
        },
        (err) => {
          assert.strictEqual(err.statusCode, 401);
          return true;
        }
      );
    });

    it('should detect token reuse and revoke token family', async () => {
      const tokenData = generateTokenPair(dummyUser);
      let familyRevoked = false;

      const origFindUnique = prisma.refreshToken.findUnique;
      const origUpdateMany = prisma.refreshToken.updateMany;

      prisma.refreshToken.findUnique = async () => ({
        id: 'revoked-tok',
        tokenHash: tokenData.tokenHash,
        family: tokenData.family,
        isRevoked: true, // Already consumed / stolen!
        user: dummyUser,
      });

      prisma.refreshToken.updateMany = async ({ where }) => {
        if (where.family === tokenData.family) {
          familyRevoked = true;
        }
        return { count: 2 };
      };

      try {
        await assert.rejects(
          async () => {
            await AuthService.refresh(tokenData.refreshToken);
          },
          (err) => {
            assert.strictEqual(err.statusCode, 401);
            assert.ok(err.message.includes('revoked or has already been used'));
            return true;
          }
        );
        assert.strictEqual(familyRevoked, true, 'Whole token family must be revoked upon reuse detection');
      } finally {
        prisma.refreshToken.findUnique = origFindUnique;
        prisma.refreshToken.updateMany = origUpdateMany;
      }
    });
  });

  describe('logout', () => {
    it('should revoke token by token hash when refreshToken provided', async () => {
      let revokedHash = null;
      const origUpdateMany = prisma.refreshToken.updateMany;

      prisma.refreshToken.updateMany = async ({ where }) => {
        revokedHash = where.tokenHash;
        return { count: 1 };
      };

      try {
        const rawToken = 'test-token-to-revoke';
        await AuthService.logout({ refreshToken: rawToken });
        assert.strictEqual(revokedHash, hashToken(rawToken));
      } finally {
        prisma.refreshToken.updateMany = origUpdateMany;
      }
    });
  });

  describe('changePassword', () => {
    it('should reject short new password (< 8 chars)', async () => {
      await assert.rejects(
        async () => {
          await AuthService.changePassword({
            userId: dummyUser.id,
            currentPassword: 'CurrentPassword123!',
            newPassword: 'short',
          });
        },
        (err) => {
          assert.strictEqual(err.statusCode, 400);
          return true;
        }
      );
    });

    it('should reject incorrect current password', async () => {
      const realHash = await hashPassword('CorrectCurrent123!');
      const origFindUnique = prisma.user.findUnique;
      prisma.user.findUnique = async () => ({ id: dummyUser.id, passwordHash: realHash });

      try {
        await assert.rejects(
          async () => {
            await AuthService.changePassword({
              userId: dummyUser.id,
              currentPassword: 'WrongPassword123!',
              newPassword: 'BrandNewPassword123!',
            });
          },
          (err) => {
            assert.strictEqual(err.statusCode, 401);
            assert.ok(err.message.includes('Current password is incorrect'));
            return true;
          }
        );
      } finally {
        prisma.user.findUnique = origFindUnique;
      }
    });

    it('should change password successfully when current password matches', async () => {
      const realHash = await hashPassword('CorrectCurrent123!');
      const origFindUnique = prisma.user.findUnique;
      const origUpdate = prisma.user.update;

      let updatedHash = null;
      prisma.user.findUnique = async () => ({ id: dummyUser.id, passwordHash: realHash });
      prisma.user.update = async ({ data }) => {
        updatedHash = data.passwordHash;
        return { id: dummyUser.id };
      };

      try {
        const result = await AuthService.changePassword({
          userId: dummyUser.id,
          currentPassword: 'CorrectCurrent123!',
          newPassword: 'BrandNewPassword123!',
        });

        assert.strictEqual(result.success, true);
        assert.ok(typeof updatedHash === 'string' && updatedHash.length > 0);
      } finally {
        prisma.user.findUnique = origFindUnique;
        prisma.user.update = origUpdate;
      }
    });
  });
});

describe('OnboardingService (with safe mocks)', () => {
  const dummyUser = { id: '55555555-5555-4555-a555-555555555555', isActive: true };

  it('should reject business name shorter than 2 characters', async () => {
    await assert.rejects(
      async () => {
        await OnboardingService.onboardBusiness({ userId: dummyUser.id, name: 'X' });
      },
      (err) => {
        assert.strictEqual(err.statusCode, 400);
        return true;
      }
    );
  });

  it('should execute atomic transaction creating business, owner membership, and default branch', async () => {
    const origUserFind = prisma.user.findUnique;
    const origBizFind = prisma.business.findUnique;
    const origTransaction = prisma.$transaction;

    prisma.user.findUnique = async () => dummyUser;
    prisma.business.findUnique = async () => null;

    prisma.$transaction = async (fn) => {
      const mockTx = {
        business: {
          create: async ({ data }) => ({
            id: 'biz-created-id',
            ...data,
          }),
        },
        membership: {
          findFirst: async () => null,
          create: async ({ data }) => ({
            id: 'mem-created-id',
            ...data,
          }),
        },
        branch: {
          create: async ({ data }) => ({
            id: 'branch-created-id',
            ...data,
          }),
        },
      };
      return await fn(mockTx);
    };

    try {
      const result = await OnboardingService.onboardBusiness({
        userId: dummyUser.id,
        name: 'Apex Supermarket',
        category: 'Grocery',
        branchName: 'Main Store',
      });

      assert.strictEqual(result.business.name, 'Apex Supermarket');
      assert.strictEqual(result.membership.role, 'OWNER');
      assert.strictEqual(result.branch.name, 'Main Store');
      assert.strictEqual(result.branch.isDefault, true);
    } finally {
      prisma.user.findUnique = origUserFind;
      prisma.business.findUnique = origBizFind;
      prisma.$transaction = origTransaction;
    }
  });
});
