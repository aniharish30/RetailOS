import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { generateTokenPair, verifyAccessToken, verifyRefreshToken, hashToken } from '../../src/utils/token.js';

const mockUser = {
  id: 'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
  email: 'test@retailos.dev',
  name: 'Test User',
};

describe('Token Utilities', () => {
  describe('generateTokenPair', () => {
    it('should generate accessToken, refreshToken, tokenHash, family, and expiresAt', () => {
      const result = generateTokenPair(mockUser);

      assert.ok(typeof result.accessToken === 'string' && result.accessToken.length > 0, 'accessToken exists');
      assert.ok(typeof result.refreshToken === 'string' && result.refreshToken.length > 0, 'refreshToken exists');
      assert.ok(typeof result.tokenHash === 'string' && result.tokenHash.length === 64, 'tokenHash is a 64-char SHA-256 hex');
      assert.ok(typeof result.family === 'string' && result.family.length > 0, 'family UUID exists');
      assert.ok(result.expiresAt instanceof Date, 'expiresAt is a Date');
      assert.ok(result.expiresAt > new Date(), 'expiresAt is in the future');
    });

    it('should use an existing family UUID when provided', () => {
      const existingFamily = '11111111-2222-3333-4444-555555555555';
      const result = generateTokenPair(mockUser, existingFamily);

      assert.strictEqual(result.family, existingFamily, 'Family UUID must be preserved when passed');
    });

    it('should generate a new family UUID when not provided', () => {
      const r1 = generateTokenPair(mockUser);
      const r2 = generateTokenPair(mockUser);

      assert.notStrictEqual(r1.family, r2.family, 'Two calls without existingFamily should produce different families');
    });

    it('should produce different refresh tokens for different calls (each has unique jti)', () => {
      const r1 = generateTokenPair(mockUser);
      const r2 = generateTokenPair(mockUser);

      // Refresh tokens always differ because each embeds a random jti
      assert.notStrictEqual(r1.refreshToken, r2.refreshToken, 'Refresh tokens should differ');
      assert.notStrictEqual(r1.tokenHash, r2.tokenHash, 'Token hashes should differ');
    });
  });

  describe('verifyAccessToken', () => {
    it('should decode a valid access token with correct claims', () => {
      const { accessToken } = generateTokenPair(mockUser);
      const decoded = verifyAccessToken(accessToken);

      assert.strictEqual(decoded.sub, mockUser.id, 'sub claim matches user ID');
      assert.strictEqual(decoded.email, mockUser.email, 'email claim matches');
      assert.strictEqual(decoded.name, mockUser.name, 'name claim matches');
      assert.strictEqual(decoded.type, 'access', 'type is access');
    });

    it('should throw for a tampered access token', () => {
      const { accessToken } = generateTokenPair(mockUser);
      const tampered = accessToken.slice(0, -5) + 'XXXXX';

      assert.throws(() => verifyAccessToken(tampered), 'Should throw for tampered token');
    });

    it('should throw for a completely invalid string', () => {
      assert.throws(() => verifyAccessToken('not.a.real.token'), 'Should throw for invalid token');
    });
  });

  describe('verifyRefreshToken', () => {
    it('should decode a valid refresh token with correct claims', () => {
      const { refreshToken } = generateTokenPair(mockUser);
      const decoded = verifyRefreshToken(refreshToken);

      assert.strictEqual(decoded.sub, mockUser.id, 'sub claim matches user ID');
      assert.strictEqual(decoded.type, 'refresh', 'type is refresh');
      assert.ok(typeof decoded.jti === 'string', 'jti exists');
      assert.ok(typeof decoded.family === 'string', 'family exists');
    });

    it('should throw for a tampered refresh token', () => {
      const { refreshToken } = generateTokenPair(mockUser);
      const tampered = refreshToken.slice(0, -5) + 'ZZZZZ';

      assert.throws(() => verifyRefreshToken(tampered), 'Should throw for tampered refresh token');
    });
  });

  describe('hashToken', () => {
    it('should produce a consistent SHA-256 hex hash', () => {
      const token = 'some-refresh-token-string';
      const h1 = hashToken(token);
      const h2 = hashToken(token);

      assert.strictEqual(h1, h2, 'Same input should produce same hash');
      assert.strictEqual(h1.length, 64, 'SHA-256 hex should be 64 chars');
    });

    it('should produce different hashes for different inputs', () => {
      const h1 = hashToken('token-a');
      const h2 = hashToken('token-b');

      assert.notStrictEqual(h1, h2, 'Different inputs should hash differently');
    });
  });
});
