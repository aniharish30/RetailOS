import { Router } from 'express';
import { BusinessController } from '../controllers/businessController.js';
import { authenticate, requireMembership } from '../middleware/auth.js';
import { validateUuidParam } from '../middleware/validate.js';

const router = Router();

// Business creation goes through authenticated onboarding
// (POST /api/v1/onboarding/business), which also creates the owner's
// membership and default branch. There is intentionally no public
// POST /api/v1/businesses: it created orphan tenants with no owner.

// GET /api/v1/businesses/:id - Get business by UUID (members only;
// x-business-id header must match :id, enforced in the controller)
router.get(
  '/:id',
  authenticate,
  requireMembership(),
  validateUuidParam('id'),
  BusinessController.getById,
);

export default router;
