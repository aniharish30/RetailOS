import { Router } from 'express';
import { AuthController } from '../controllers/authController.js';
import { authenticate } from '../middleware/auth.js';
import { createRateLimiter } from '../middleware/rateLimit.js';
import {
  validateRegister,
  validateLogin,
  validateRefreshToken,
} from '../middleware/validate.js';

const router = Router();

// Brute-force guard for credential endpoints: per-IP, generous enough
// for a shop's shared Wi-Fi (many staff behind one NAT address).
const authLimiter = createRateLimiter({
  windowMs: 15 * 60 * 1000,
  max: 100,
  keyFn: (req) => req.ip || 'anonymous',
  message: 'Too many attempts. Please wait a few minutes and try again.',
});

// POST /api/v1/auth/register
router.post('/register', authLimiter, validateRegister, AuthController.register);

// POST /api/v1/auth/login
router.post('/login', authLimiter, validateLogin, AuthController.login);

// POST /api/v1/auth/refresh
router.post('/refresh', authLimiter, validateRefreshToken, AuthController.refresh);

// POST /api/v1/auth/logout
router.post('/logout', AuthController.logout);

// POST /api/v1/auth/change-password (Authenticated)
router.post('/change-password', authenticate, AuthController.changePassword);

// GET /api/v1/auth/me (Authenticated)
router.get('/me', authenticate, AuthController.me);

export default router;
