// Purchase routes (CRUD and stock receiving)
import { Router } from 'express';
import { PurchaseController } from '../controllers/purchaseController.js';
import { authenticate, requireMembership } from '../middleware/auth.js';
import { validateUuidParam, validatePurchaseCreate, validatePurchaseItemCreate, validateReceivePayload } from '../middleware/validate.js';

const router = Router();

// All purchase routes require authentication and membership
router.use(authenticate, requireMembership(['OWNER', 'MANAGER']));

// Create a purchase order
router.post('/', validatePurchaseCreate, PurchaseController.create);

// List purchases for current business
router.get('/', PurchaseController.list);

// Get purchase by id
router.get('/:purchaseId', validateUuidParam('purchaseId'), PurchaseController.getById);

// Add items to a purchase order
router.post('/:purchaseId/items', validateUuidParam('purchaseId'), validatePurchaseItemCreate, PurchaseController.addItems);

// Receive stock for a purchase order
router.post('/:purchaseId/receive', validateUuidParam('purchaseId'), validateReceivePayload, PurchaseController.receiveStock);

export default router;
