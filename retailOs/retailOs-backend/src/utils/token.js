import crypto from 'node:crypto';
import jwt from 'jsonwebtoken';
import { config } from '../config/env.js';

/**
 * Computes a SHA-256 hash of a raw token string for secure database storage.
 * 
 * @param {string} token 
 * @returns {string}
 */
export function hashToken(token) {
  return crypto.createHash('sha256').update(token).digest('hex');
}

/**
 * Generates an Access Token and Refresh Token pair for a user.
 * 
 * @param {Object} user 
 * @param {string} [existingFamily] UUID representing token family (for rotation)
 * @returns {{ accessToken: string, refreshToken: string, tokenHash: string, family: string, expiresAt: Date }}
 */
export function generateTokenPair(user, existingFamily = null) {
  const family = existingFamily || crypto.randomUUID();
  const jti = crypto.randomUUID();

  // Access Token: Short-lived (15 minutes by default)
  const accessToken = jwt.sign(
    {
      sub: user.id,
      email: user.email,
      name: user.name,
      type: 'access',
    },
    config.jwtAccessSecret,
    {
      expiresIn: config.jwtAccessExpiry,
    }
  );

  // Refresh Token: Long-lived (7 days by default)
  const refreshToken = jwt.sign(
    {
      sub: user.id,
      jti,
      family,
      type: 'refresh',
    },
    config.jwtRefreshSecret,
    {
      expiresIn: config.jwtRefreshExpiry,
    }
  );

  const tokenHash = hashToken(refreshToken);
  const expiresAt = new Date(Date.now() + config.jwtRefreshExpiryMs);

  return {
    accessToken,
    refreshToken,
    tokenHash,
    family,
    expiresAt,
  };
}

/**
 * Verifies and decodes an access token.
 * 
 * @param {string} token 
 * @returns {Object} decoded payload
 */
export function verifyAccessToken(token) {
  return jwt.verify(token, config.jwtAccessSecret);
}

/**
 * Verifies and decodes a refresh token.
 * 
 * @param {string} token 
 * @returns {Object} decoded payload
 */
export function verifyRefreshToken(token) {
  return jwt.verify(token, config.jwtRefreshSecret);
}
