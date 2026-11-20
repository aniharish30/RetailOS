import { Router } from 'express';
import { BusinessController } from '../controllers/businessController.js';
import { validateCreateBusiness, validateUuidParam } from '../middleware/validate.js';

const router = Router();

// POST /api/v1/businesses - Register a new business
router.post('/', validateCreateBusiness, BusinessController.create);

// GET /api/v1/businesses/:id - Get business by UUID
router.get('/:id', validateUuidParam('id'), BusinessController.getById);

export default router;
