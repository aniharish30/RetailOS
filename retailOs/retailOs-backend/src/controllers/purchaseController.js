import { PurchaseService } from '../services/purchaseService.js';
import { StockReceivingService } from '../services/stockReceivingService.js';

/**
 * Controller for purchase‑order endpoints.
 * All routes are protected by authentication and requireMembership middleware,
 * which guarantees that req.user, req.businessId and req.membership are present.
 */
export class PurchaseController {
  // POST /v1/purchases
  static async create(req, res, next) {
    try {
      const { branchId, supplierName } = req.body;
      const purchase = await PurchaseService.createPurchase({
        // Tenant comes from requireMembership, never from the request body:
        // a body businessId could point at another business.
        businessId: req.businessId,
        branchId,
        supplierName,
        createdById: req.user.id,
      });
      res.status(201).json({ success: true, data: purchase });
    } catch (err) {
      next(err);
    }
  }

  // GET /v1/purchases
  static async list(req, res, next) {
    try {
      const purchases = await PurchaseService.listPurchases(req.businessId);
      res.json({ success: true, data: purchases });
    } catch (err) {
      next(err);
    }
  }

  // GET /v1/purchases/:purchaseId
  static async getById(req, res, next) {
    try {
      const purchase = await PurchaseService.getPurchaseById(
        req.params.purchaseId,
        req.businessId,
      );
      res.json({ success: true, data: purchase });
    } catch (err) {
      next(err);
    }
  }

  // POST /v1/purchases/:purchaseId/items
  static async addItems(req, res, next) {
    try {
      const updated = await PurchaseService.addItemsToPurchase(
        req.params.purchaseId,
        req.businessId,
        req.body.items,
      );
      res.json({ success: true, data: updated });
    } catch (err) {
      next(err);
    }
  }

  // POST /v1/purchases/:purchaseId/receive
  static async receiveStock(req, res, next) {
    try {
      const { purchaseId } = req.params;
      const {
        idempotencyKey,
        receiptNumber,
        branchId,
        items,
        notes,
      } = req.body;

      const receipt = await StockReceivingService.receivePurchaseItems({
        businessId: req.businessId,
        branchId,
        userId: req.user.id,
        purchaseId,
        idempotencyKey,
        receiptNumber,
        items,
        notes,
      });
      res.json({ success: true, data: receipt });
    } catch (err) {
      next(err);
    }
  }
}
