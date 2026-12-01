import { prisma } from '../config/prisma.js';
import { hashPassword, comparePassword } from '../utils/password.js';
import { generateTokenPair, verifyRefreshToken, hashToken } from '../utils/token.js';

export class AuthService {
  /**
   * Registers a new user.
   * 
   * @param {Object} params
   * @param {string} params.email
   * @param {string} params.password
   * @param {string} params.name
   * @param {string} [params.phone]
   * @returns {Promise<{ user: Object, tokens: Object }>}
   */
  static async register({ email, password, name, phone }) {
    const normalizedEmail = email.trim().toLowerCase();

    // Check if user already exists
    const existing = await prisma.user.findUnique({
      where: { email: normalizedEmail },
      select: { id: true },
    });

    if (existing) {
      const err = new Error('An account with this email address already exists.');
      err.statusCode = 409;
      throw err;
    }

    const passwordHash = await hashPassword(password);

    const user = await prisma.user.create({
      data: {
        email: normalizedEmail,
        passwordHash,
        name: name.trim(),
        phone: phone ? phone.trim() : null,
      },
      select: {
        id: true,
        email: true,
        name: true,
        phone: true,
        isActive: true,
        createdAt: true,
      },
    });

    // Generate token pair and store hashed refresh token
    const tokenData = generateTokenPair(user);

    await prisma.refreshToken.create({
      data: {
        userId: user.id,
        tokenHash: tokenData.tokenHash,
        family: tokenData.family,
        expiresAt: tokenData.expiresAt,
      },
    });

    return {
      user: {
        ...user,
        memberships: [],
      },
      tokens: {
        accessToken: tokenData.accessToken,
        refreshToken: tokenData.refreshToken,
      },
    };
  }

  /**
   * Authenticates user with email and password.
   * 
   * @param {Object} params
   * @param {string} params.email
   * @param {string} params.password
   * @returns {Promise<{ user: Object, tokens: Object }>}
   */
  static async login({ email, password }) {
    const normalizedEmail = email.trim().toLowerCase();

    const user = await prisma.user.findUnique({
      where: { email: normalizedEmail },
      include: {
        memberships: {
          include: {
            business: {
              include: {
                branches: true,
              },
            },
          },
        },
      },
    });

    if (!user) {
      const err = new Error('Invalid email or password.');
      err.statusCode = 401;
      throw err;
    }

    if (!user.isActive) {
      const err = new Error('This user account has been deactivated. Please contact support.');
      err.statusCode = 403;
      throw err;
    }

    const isPasswordValid = await comparePassword(password, user.passwordHash);
    if (!isPasswordValid) {
      const err = new Error('Invalid email or password.');
      err.statusCode = 401;
      throw err;
    }

    // Generate tokens with a fresh session family
    const tokenData = generateTokenPair(user);

    await prisma.refreshToken.create({
      data: {
        userId: user.id,
        tokenHash: tokenData.tokenHash,
        family: tokenData.family,
        expiresAt: tokenData.expiresAt,
      },
    });

    // Format safe response
    const safeUser = {
      id: user.id,
      email: user.email,
      name: user.name,
      phone: user.phone,
      isActive: user.isActive,
      createdAt: user.createdAt,
      memberships: user.memberships.map((m) => ({
        id: m.id,
        role: m.role,
        isDefault: m.isDefault,
        business: {
          id: m.business.id,
          name: m.business.name,
          slug: m.business.slug,
          category: m.business.category,
          currency: m.business.currency,
          branches: m.business.branches,
        },
      })),
    };

    return {
      user: safeUser,
      tokens: {
        accessToken: tokenData.accessToken,
        refreshToken: tokenData.refreshToken,
      },
    };
  }

  /**
   * Rotates a refresh token and issues a new access/refresh token pair.
   * Implements strict token re-use detection (revokes entire token family if stolen token is presented).
   * 
   * @param {string} rawRefreshToken 
   * @returns {Promise<{ accessToken: string, refreshToken: string }>}
   */
  static async refresh(rawRefreshToken) {
    if (!rawRefreshToken || typeof rawRefreshToken !== 'string') {
      const err = new Error('Refresh token is required.');
      err.statusCode = 400;
      throw err;
    }

    let decoded;
    try {
      decoded = verifyRefreshToken(rawRefreshToken);
    } catch {
      const err = new Error('Invalid or expired refresh token.');
      err.statusCode = 401;
      throw err;
    }

    const currentHash = hashToken(rawRefreshToken);

    const storedToken = await prisma.refreshToken.findUnique({
      where: { tokenHash: currentHash },
      include: { user: true },
    });

    // Token reuse detection: if token not found or already revoked, revoke all tokens in family
    if (!storedToken || storedToken.isRevoked) {
      if (storedToken && storedToken.family) {
        await prisma.refreshToken.updateMany({
          where: { family: storedToken.family },
          data: { isRevoked: true },
        });
      }
      const err = new Error('Refresh token was revoked or has already been used.');
      err.statusCode = 401;
      throw err;
    }

    // Check expiration date
    if (new Date() > storedToken.expiresAt) {
      await prisma.refreshToken.update({
        where: { id: storedToken.id },
        data: { isRevoked: true },
      });
      const err = new Error('Refresh token has expired.');
      err.statusCode = 401;
      throw err;
    }

    // Check user is active
    if (!storedToken.user || !storedToken.user.isActive) {
      const err = new Error('User account is inactive.');
      err.statusCode = 403;
      throw err;
    }

    // Invalidate the consumed refresh token
    await prisma.refreshToken.update({
      where: { id: storedToken.id },
      data: { isRevoked: true },
    });

    // Issue new token pair preserving the token family
    const newTokenData = generateTokenPair(storedToken.user, storedToken.family);

    await prisma.refreshToken.create({
      data: {
        userId: storedToken.user.id,
        tokenHash: newTokenData.tokenHash,
        family: storedToken.family,
        expiresAt: newTokenData.expiresAt,
      },
    });

    return {
      accessToken: newTokenData.accessToken,
      refreshToken: newTokenData.refreshToken,
    };
  }

  /**
   * Revokes the provided refresh token session.
   * 
   * @param {Object} params
   * @param {string} [params.refreshToken]
   * @param {string} [params.userId]
   * @returns {Promise<void>}
   */
  static async logout({ refreshToken, userId }) {
    if (refreshToken) {
      const tokenHash = hashToken(refreshToken);
      await prisma.refreshToken.updateMany({
        where: { tokenHash },
        data: { isRevoked: true },
      });
    } else if (userId) {
      // Invalidate all active tokens for this user
      await prisma.refreshToken.updateMany({
        where: { userId, isRevoked: false },
        data: { isRevoked: true },
      });
    }
  }

  /**
   * Returns current authenticated user profile with business memberships.
   * 
   * @param {string} userId 
   * @returns {Promise<Object>}
   */
  static async getCurrentUser(userId) {
    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        email: true,
        name: true,
        phone: true,
        isActive: true,
        createdAt: true,
        memberships: {
          include: {
            business: {
              include: {
                branches: true,
              },
            },
          },
        },
      },
    });

    if (!user) {
      const err = new Error('User not found.');
      err.statusCode = 404;
      throw err;
    }

    return {
      id: user.id,
      email: user.email,
      name: user.name,
      phone: user.phone,
      isActive: user.isActive,
      createdAt: user.createdAt,
      memberships: user.memberships.map((m) => ({
        id: m.id,
        role: m.role,
        isDefault: m.isDefault,
        business: {
          id: m.business.id,
          name: m.business.name,
          slug: m.business.slug,
          category: m.business.category,
          currency: m.business.currency,
          branches: m.business.branches,
        },
      })),
    };
  }

  /**
   * Changes the authenticated user's password.
   * 
   * @param {Object} params
   * @param {string} params.userId
   * @param {string} params.currentPassword
   * @param {string} params.newPassword
   * @returns {Promise<{ success: boolean }>}
   */
  static async changePassword({ userId, currentPassword, newPassword }) {
    if (!currentPassword || !newPassword) {
      const err = new Error('Current password and new password are required.');
      err.statusCode = 400;
      throw err;
    }

    if (typeof newPassword !== 'string' || newPassword.length < 8) {
      const err = new Error('New password must be at least 8 characters long.');
      err.statusCode = 400;
      throw err;
    }

    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, passwordHash: true },
    });

    if (!user) {
      const err = new Error('User not found.');
      err.statusCode = 404;
      throw err;
    }

    const isMatch = await comparePassword(currentPassword, user.passwordHash);
    if (!isMatch) {
      const err = new Error('Current password is incorrect.');
      err.statusCode = 401;
      throw err;
    }

    const newHash = await hashPassword(newPassword);
    await prisma.user.update({
      where: { id: userId },
      data: { passwordHash: newHash },
    });

    return { success: true };
  }
}
