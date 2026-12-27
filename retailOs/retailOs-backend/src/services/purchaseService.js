import { prisma, Decimal } from '../config/prisma.js';

/** Service layer for purchase order management */
export class PurchaseService {
  /** Create a new purchase order */
  static async createPurchase({ businessId, branchId, supplierName, createdById }) {
    const branch = await prisma.branch.findFirst({
      where: { id: branchId, businessId },
      select: { id: true },
    });
    if (!branch) {
      const err = new Error('Branch not found or does not belong to this business.');
      err.statusCode = 404;
      throw err;
    }
    return await prisma.purchase.create({
      data: {
        businessId,
        branchId,
        supplierName: supplierName.trim(),
        status: 'ORDERED',
      },
    });
  }

  /** List all purchases for a given business */
  static async listPurchases(businessId) {
    return await prisma.purchase.findMany({
      where: { businessId },
      include: { items: true, receipts: true },
      orderBy: { createdAt: 'desc' },
    });
  }

  /** Get a single purchase with tenant isolation */
  static async getPurchaseById(purchaseId, businessId) {
    const purchase = await prisma.purchase.findUnique({
      where: { id: purchaseId },
      include: { items: true, receipts: true },
    });
    if (!purchase || purchase.businessId !== businessId) {
      const err = new Error('Purchase not found or does not belong to this business.');
      err.statusCode = 404;
      throw err;
    }
    return purchase;
  }

  /** Add items to a purchase (only when still ORDERED) */
  static async addItemsToPurchase(purchaseId, businessId, items) {
    const purchase = await prisma.purchase.findUnique({
      where: { id: purchaseId },
      select: { businessId: true, status: true },
    });
    if (!purchase || purchase.businessId !== businessId) {
      const err = new Error('Purchase not found or does not belong to this business.');
      err.statusCode = 404;
      throw err;
    }
    if (purchase.status !== 'ORDERED') {
      const err = new Error('Can only add items to purchases in ORDERED state.');
      err.statusCode = 400;
      throw err;
    }

    const productIds = items.map(it => it.productId);
    const ownedProducts = await prisma.product.findMany({
      where: { id: { in: productIds }, businessId },
      select: { id: true },
    });
    if (ownedProducts.length !== productIds.length) {
      const err = new Error('One or more products do not belong to this business.');
      err.statusCode = 404;
      throw err;
    }

    const data = items.map(it => ({
      purchaseId,
      productId: it.productId,
      orderedQuantity: new Decimal(it.orderedQuantity),
      unitCost: new Decimal(it.unitCost),
      receivedQuantity: new Decimal(0),
    }));

    await prisma.purchaseItem.createMany({ data, skipDuplicates: true });
    return await this.getPurchaseById(purchaseId, businessId);
  }
}
