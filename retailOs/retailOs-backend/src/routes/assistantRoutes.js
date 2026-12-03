// AI Assistant routes
import { Router } from 'express';
import { AssistantController } from '../controllers/assistantController.js';
import { authenticate, requireMembership } from '../middleware/auth.js';
import { validateAssistantChat } from '../middleware/validate.js';
import { createRateLimiter } from '../middleware/rateLimit.js';

const router = Router();

// Every assistant route requires a signed-in user who is a verified
// member of the target business (x-business-id header). The verified
// membership — never the request body — decides which business's data
// the assistant may see.
router.use(authenticate, requireMembership());

// Availability check (used by the app to show online status).
router.get('/status', AssistantController.status);

// Chat: rate-limited per user to protect the AI provider quota/cost.
router.post(
  '/chat',
  createRateLimiter({ windowMs: 60 * 1000, max: 20 }),
  validateAssistantChat,
  AssistantController.chat,
);

export default router;
