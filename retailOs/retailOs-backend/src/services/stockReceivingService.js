// src/services/stockReceivingService.js
import { prisma, Decimal } from '../config/prisma.js';
import crypto from 'node:crypto';

/** Compute deterministic payload hash for idempotency */
function computePayloadHash({ purchaseId, branchId, items }) {
  const normalized = items
    .map(i => ({
      purchaseItemId: i.purchaseItemId,
      quantityReceived: Number(i.quantityReceived),
    }))
    .sort((a, b) => a.purchaseItemId.localeCompare(b.purchaseItemId));
  return crypto
    .createHash('sha256')
    .update(JSON.stringify({ purchaseId, branchId, items: normalized }))
    .digest('hex');
}

/**
 * Service handling stock receiving for a purchase order.
 * Implements row‑level locking (SELECT … FOR UPDATE), idempotency, tenant isolation,
 * inventory upserts, and stock‑movement records.
 */
export class StockReceivingService {
  static async receivePurchaseItems({
    businessId,
    branchId,
    userId,
    purchaseId,
    idempotencyKey,
    receiptNumber,
    items,
    notes,
  }) {
    const payloadHash = computePayloadHash({ purchaseId, branchId, items });

    // ---- fast‑path idempotency check ----
    const existing = await prisma.purchaseReceipt.findUnique({
      where: { businessId_idempotencyKey: { businessId, idempotencyKey } },
      include: { items: true },
    });

    if (existing) {
      if (existing.purchaseId !== purchaseId || existing.requestHash !== payloadHash) {
        const err = new Error('Idempotency key reused with mismatched payload.');
        err.statusCode = 409;
        err.code = 'IDEMPOTENCY_PAYLOAD_MISMATCH';
        throw err;
      }
      return { status: 'IDEMPOTENT_REPLAY', receipt: existing };
    }

    // ---- transaction with explicit row locks ----
    return await prisma.$transaction(async tx => {
      // Lock purchase row
      const purchaseRows = await tx.$queryRaw`
        SELECT * FROM "public"."purchases"
        WHERE "id" = ${purchaseId} AND "businessId" = ${businessId}
        FOR UPDATE`
      ;
      if (purchaseRows.length === 0) {
        const err = new Error('Purchase not found.');
        err.statusCode = 404;
        throw err;
      }
      const purchase = purchaseRows[0];

      // Verify branch ownership
      if (purchase.branchId !== branchId) {
        const err = new Error('Branch mismatch for receipt.');
        err.statusCode = 400;
        err.code = 'BRANCH_MISMATCH';
        throw err;
      }

      // Purchase must be receivable
      if (!['ORDERED', 'PARTIALLY_RECEIVED'].includes(purchase.status)) {
        const err = new Error(`Cannot receive stock for purchase in status ${purchase.status}.`);
        err.statusCode = 400;
        err.code = 'INVALID_PURCHASE_STATUS';
        throw err;
      }

      // Lock each purchase item that will be updated (ordered by id to avoid deadlocks)
      const purchaseItemIds = items.map(i => i.purchaseItemId).sort();
      const lockedItemsRows = await tx.$queryRaw`
        SELECT * FROM "public"."purchase_items"
        WHERE "id" = ANY(${purchaseItemIds}::uuid[])
        FOR UPDATE`
      ;
      const itemMap = new Map();
      lockedItemsRows.forEach(pi => itemMap.set(pi.id, pi));

      // Create receipt record
      const receipt = await tx.purchaseReceipt.create({
        data: {
          businessId,
          branchId,
          purchaseId,
          receiptNumber,
          idempotencyKey,
          requestHash: payloadHash,
          receivedById: userId,
          notes,
        },
      });

      const receiptItems = [];

      for (const reqItem of items) {
        const purchaseItem = itemMap.get(reqItem.purchaseItemId);
        if (!purchaseItem || purchaseItem.purchaseId !== purchaseId) {
          const err = new Error(`PurchaseItem ${reqItem.purchaseItemId} not found for this purchase.`);
          err.statusCode = 400;
          err.code = 'RELATIONSHIP_MISMATCH';
          throw err;
        }

        const qty = new Decimal(reqItem.quantityReceived);
        const alreadyReceived = new Decimal(purchaseItem.receivedQuantity);
        const ordered = new Decimal(purchaseItem.orderedQuantity);
        if (alreadyReceived.plus(qty).gt(ordered)) {
          const err = new Error(
            `Received quantity ${qty} exceeds ordered amount (${ordered}) for item ${purchaseItem.id}.`
          );
          err.statusCode = 400;
          err.code = 'EXCEEDS_ORDERED_QUANTITY';
          throw err;
        }

        // Update receivedQuantity on PurchaseItem
        await tx.purchaseItem.update({
          where: { id: purchaseItem.id },
          data: { receivedQuantity: alreadyReceived.plus(qty) },
        });

        // Create receipt line
        const receiptItem = await tx.purchaseReceiptItem.create({
          data: {
            businessId,
            receiptId: receipt.id,
            purchaseItemId: purchaseItem.id,
            productId: purchaseItem.productId,
            receivedQuantity: qty,
            unitCost: purchaseItem.unitCost,
          },
        });
        receiptItems.push(receiptItem);

        // Upsert inventory (branch‑product)
        await tx.inventory.upsert({
          where: {
            businessId_branchId_productId: {
              businessId,
              branchId,
              productId: purchaseItem.productId,
            },
          },
          create: {
            businessId,
            branchId,
            productId: purchaseItem.productId,
            quantity: qty,
            lastRestockedAt: new Date(),
          },
          update: {
            quantity: { increment: qty },
            lastRestockedAt: new Date(),
          },
        });

        // Record stock movement
        await tx.stockMovement.create({
          data: {
            businessId,
            branchId,
            productId: purchaseItem.productId,
            quantity: qty,
            movementType: 'RECEIPT',
            referenceId: receipt.id,
          },
        });
      }

      // Update purchase status based on totals
      const totals = await tx.purchaseItem.aggregate({
        where: { purchaseId },
        _sum: { orderedQuantity: true, receivedQuantity: true },
      });
      const newStatus =
        new Decimal(totals._sum.receivedQuantity).equals(totals._sum.orderedQuantity)
          ? 'RECEIVED'
          : 'PARTIALLY_RECEIVED';
      await tx.purchase.update({
        where: { id: purchaseId },
        data: { status: newStatus },
      });

      return { status: 'OK', receipt: { ...receipt, items: receiptItems } };
    });
  }
}
