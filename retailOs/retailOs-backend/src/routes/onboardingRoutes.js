import { Router } from 'express';
import { OnboardingController } from '../controllers/onboardingController.js';
import { authenticate } from '../middleware/auth.js';
import { validateOnboarding } from '../middleware/validate.js';

const router = Router();

// POST /api/v1/onboarding/business (Authenticated owner onboarding)
router.post('/business', authenticate, validateOnboarding, OnboardingController.onboardBusiness);

export default router;
