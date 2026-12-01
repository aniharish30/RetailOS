import { AuthService } from '../services/authService.js';

export class AuthController {
  /**
   * POST /api/v1/auth/register
   * Registers a new user account
   */
  static async register(req, res, next) {
    try {
      const { email, password, name, phone } = req.body;
      const result = await AuthService.register({ email, password, name, phone });

      return res.status(201).json({
        success: true,
        message: 'Account registered successfully.',
        data: result,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * POST /api/v1/auth/login
   * Authenticates user and returns access + refresh tokens
   */
  static async login(req, res, next) {
    try {
      const { email, password } = req.body;
      const result = await AuthService.login({ email, password });

      return res.status(200).json({
        success: true,
        message: 'Authenticated successfully.',
        data: result,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * POST /api/v1/auth/refresh
   * Rotates refresh token and returns fresh token pair
   */
  static async refresh(req, res, next) {
    try {
      const { refreshToken } = req.body;
      const result = await AuthService.refresh(refreshToken);

      return res.status(200).json({
        success: true,
        message: 'Token refreshed successfully.',
        data: result,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * POST /api/v1/auth/logout
   * Revokes refresh token session
   */
  static async logout(req, res, next) {
    try {
      const { refreshToken } = req.body;
      const userId = req.user?.id;

      await AuthService.logout({ refreshToken, userId });

      return res.status(200).json({
        success: true,
        message: 'Session ended successfully.',
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * GET /api/v1/auth/me
   * Returns authenticated user profile and memberships
   */
  static async me(req, res, next) {
    try {
      const user = await AuthService.getCurrentUser(req.user.id);

      return res.status(200).json({
        success: true,
        data: user,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * POST /api/v1/auth/change-password
   * Updates password for the authenticated user
   */
  static async changePassword(req, res, next) {
    try {
      const { currentPassword, newPassword } = req.body;
      const userId = req.user.id;

      await AuthService.changePassword({ userId, currentPassword, newPassword });

      return res.status(200).json({
        success: true,
        message: 'Password changed successfully.',
      });
    } catch (error) {
      next(error);
    }
  }
}
