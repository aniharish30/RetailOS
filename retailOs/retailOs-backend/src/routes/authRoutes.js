import { Router } from 'express';
import { AuthController } from '../controllers/authController.js';
import { authenticate } from '../middleware/auth.js';
import {
  validateRegister,
  validateLogin,
  validateRefreshToken,
} from '../middleware/validate.js';

const router = Router();

// POST /api/v1/auth/register
router.post('/register', validateRegister, AuthController.register);

// POST /api/v1/auth/login
router.post('/login', validateLogin, AuthController.login);

// POST /api/v1/auth/refresh
router.post('/refresh', validateRefreshToken, AuthController.refresh);

// POST /api/v1/auth/logout
router.post('/logout', AuthController.logout);

// POST /api/v1/auth/change-password (Authenticated)
router.post('/change-password', authenticate, AuthController.changePassword);

// GET /api/v1/auth/me (Authenticated)
router.get('/me', authenticate, AuthController.me);

export default router;
