import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import crypto from 'node:crypto';

/**
 * Computes deterministic SHA-256 hash of receiving request payload
 * to verify idempotency key payload consistency.
 */
function computePayloadHash({ purchaseId, branchId, items }) {
  const normalizedItems = [...items]
    .map(i => ({ purchaseItemId: i.purchaseItemId, quantityReceived: Number(i.quantityReceived) }))
    .sort((a, b) => a.purchaseItemId.localeCompare(b.purchaseItemId));

  return crypto
    .createHash('sha256')
    .update(JSON.stringify({ purchaseId, branchId, items: normalizedItems }))
    .digest('hex');
}

/**
 * Production Stock Receiving Service Logic
 * Enforces branch validation, idempotency, payload matching, atomic transaction,
 * and status transitions (PARTIALLY_RECEIVED vs RECEIVED).
 */
async function receivePurchaseItems(db, {
  businessId,
  branchId,
  userId,
  purchaseId,
  idempotencyKey,
  receiptNumber,
  items,
  notes,
}) {
  // 1. Request Input Validations
  if (!items || !Array.isArray(items) || items.length === 0) {
    const err = new Error('Receiving request must contain at least one item.');
    err.statusCode = 400;
    err.code = 'EMPTY_ITEMS_ARRAY';
    throw err;
  }

  // Reject duplicate purchaseItemId in one request
  const seenItemIds = new Set();
  for (const item of items) {
    if (!item.purchaseItemId) {
      const err = new Error('Every item must provide purchaseItemId.');
      err.statusCode = 400;
      throw err;
    }
    if (seenItemIds.has(item.purchaseItemId)) {
      const err = new Error(`Duplicate purchaseItemId ${item.purchaseItemId} in receiving request.`);
      err.statusCode = 400;
      err.code = 'DUPLICATE_PURCHASE_ITEM';
      throw err;
    }
    seenItemIds.add(item.purchaseItemId);

    const qty = Number(item.quantityReceived);
    if (isNaN(qty) || qty <= 0) {
      const err = new Error(`Invalid quantityReceived ${item.quantityReceived} for item ${item.purchaseItemId}. Must be greater than 0.`);
      err.statusCode = 400;
      err.code = 'INVALID_RECEIVED_QUANTITY';
      throw err;
    }
  }

  const currentPayloadHash = computePayloadHash({ purchaseId, branchId, items });

  // 2. Fast-path Idempotency Pre-check
  const existingReceipt = await db.purchaseReceipt.findUnique({
    where: {
      businessId_idempotencyKey: { businessId, idempotencyKey },
    },
    include: { items: true },
  });

  if (existingReceipt) {
    if (existingReceipt.purchaseId !== purchaseId || existingReceipt.requestHash !== currentPayloadHash) {
      const err = new Error('Idempotency key reuse detected with mismatched purchase order or payload.');
      err.statusCode = 409;
      err.code = 'IDEMPOTENCY_PAYLOAD_MISMATCH';
      throw err;
    }
    return {
      status: 'IDEMPOTENT_REPLAY',
      statusCode: 200,
      receipt: existingReceipt,
    };
  }

  // 3. Atomic Transaction Execution
  try {
    return await db.$transaction(async (tx) => {
      // Fetch and verify Purchase
      const purchase = await tx.purchase.findFirst({
        where: { id: purchaseId, businessId },
        include: { items: true },
      });

      if (!purchase) {
        const err = new Error('Purchase order not found.');
        err.statusCode = 404;
        throw err;
      }

      // Requirement 1: Purchase branch validation
      if (purchase.branchId !== branchId) {
        const err = new Error(
          `Branch mismatch: Cannot receive goods into branch ${branchId}. Purchase #${purchase.purchaseOrderNumber} belongs to branch ${purchase.branchId}.`
        );
        err.statusCode = 400;
        err.code = 'BRANCH_MISMATCH';
        throw err;
      }

      if (!['ORDERED', 'PARTIALLY_RECEIVED'].includes(purchase.status)) {
        const err = new Error(`Cannot receive goods for purchase in ${purchase.status} state.`);
        err.statusCode = 400;
        err.code = 'INVALID_PURCHASE_STATUS';
        throw err;
      }

      // Create Receipt Record
      const receipt = await tx.purchaseReceipt.create({
        data: {
          businessId,
          branchId,
          purchaseId,
          receiptNumber,
          idempotencyKey,
          requestHash: currentPayloadHash,
          receivedById: userId,
          notes,
        },
      });

      const receiptItemsCreated = [];

      for (const reqItem of items) {
        const purchaseItem = purchase.items.find(pi => pi.id === reqItem.purchaseItemId);
        if (!purchaseItem) {
          const err = new Error(
            `Purchase item ${reqItem.purchaseItemId} does not belong to purchase order ${purchaseId}.`
          );
          err.statusCode = 400;
          err.code = 'RELATIONSHIP_MISMATCH';
          throw err;
        }

        const qty = Number(reqItem.quantityReceived);
        const currentReceived = Number(purchaseItem.receivedQuantity);
        const ordered = Number(purchaseItem.orderedQuantity);

        if (currentReceived + qty > ordered) {
          const err = new Error(
            `Received quantity ${qty} exceeds remaining quantity ${ordered - currentReceived} for SKU ${purchaseItem.sku}.`
          );
          err.statusCode = 400;
          err.code = 'EXCEEDS_ORDERED_QUANTITY';
          throw err;
        }

        // a. Update PurchaseItem
        const updatedItem = await tx.purchaseItem.update({
          where: { id: purchaseItem.id },
          data: { receivedQuantity: currentReceived + qty },
        });

        // b. Create PurchaseReceiptItem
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
        receiptItemsCreated.push(receiptItem);

        // c. Update Inventory (Upsert)
        const inventory = await tx.inventory.upsert({
          where: {
            branchId_productId: {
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

        // d. Create StockMovement
        const prevQty = Number(inventory.quantity) - qty;
        await tx.stockMovement.create({
          data: {
            businessId,
            branchId,
            productId: purchaseItem.productId,
            purchaseReceiptId: receipt.id,
            type: 'PURCHASE',
            quantityChange: qty,
            previousQuantity: prevQty,
            newQuantity: inventory.quantity,
            notes: `Receipt #${receiptNumber} for PO #${purchase.purchaseOrderNumber}`,
            createdById: userId,
          },
        });
      }

      // Check all items to transition purchase status
      const allItems = await tx.purchaseItem.findMany({
        where: { purchaseId, businessId },
      });

      const isFullyReceived = allItems.every(i => Number(i.receivedQuantity) >= Number(i.orderedQuantity));

      await tx.purchase.update({
        where: { id: purchaseId },
        data: {
          status: isFullyReceived ? 'RECEIVED' : 'PARTIALLY_RECEIVED',
          receivedAt: isFullyReceived ? new Date() : undefined,
        },
      });

      receipt.items = receiptItemsCreated;
      return {
        status: 'COMMITTED',
        statusCode: 201,
        receipt,
      };
    });
  } catch (err) {
    // Handle concurrent collision on idempotency key
    if (err.code === 'P2002' && err.meta?.target?.includes('idempotencyKey')) {
      const raceWinner = await db.purchaseReceipt.findUnique({
        where: {
          businessId_idempotencyKey: { businessId, idempotencyKey },
        },
        include: { items: true },
      });
      if (raceWinner) {
        return {
          status: 'IDEMPOTENT_REPLAY',
          statusCode: 200,
          receipt: raceWinner,
        };
      }
    }
    throw err;
  }
}

describe('Stock Receiving Integrity & Idempotency Tests', () => {
  const businessId = '11111111-1111-1111-1111-111111111111';
  const branchA = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
  const branchB = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
  const userId = 'uuuuuuuu-uuuu-uuuu-uuuu-uuuuuuuuuuuu';
  const purchaseId = 'pppppppp-pppp-pppp-pppp-pppppppppppp';
  const prod1 = '11111111-prod-1111-1111-111111111111';
  const prod2 = '22222222-prod-2222-2222-222222222222';
  const item1 = 'iiiiiiii-1111-1111-1111-111111111111';
  const item2 = 'iiiiiiii-2222-2222-2222-222222222222';

  function createMockDb(initialState = {}) {
    const receipts = new Map(); // key -> receipt
    const inventories = new Map(); // branchId_productId -> qty
    const stockMovements = [];
    const purchaseItems = [
      { id: item1, purchaseId, productId: prod1, sku: 'SKU-1', orderedQuantity: '10.000', receivedQuantity: '0.000', unitCost: '100.00' },
      { id: item2, purchaseId, productId: prod2, sku: 'SKU-2', orderedQuantity: '5.000', receivedQuantity: '0.000', unitCost: '200.00' },
    ];
    let purchaseStatus = 'ORDERED';

    if (initialState.receipts) {
      initialState.receipts.forEach(r => receipts.set(`${r.businessId}_${r.idempotencyKey}`, r));
    }

    const tx = {
      purchase: {
        findFirst: async ({ where }) => {
          if (where.id === purchaseId && where.businessId === businessId) {
            return {
              id: purchaseId,
              businessId,
              branchId: branchA, // Purchase belongs to Branch A
              purchaseOrderNumber: 'PO-2026-001',
              status: purchaseStatus,
              items: purchaseItems.map(p => ({ ...p })),
            };
          }
          return null;
        },
        update: async ({ where, data }) => {
          purchaseStatus = data.status;
          return { id: where.id, status: data.status };
        },
      },
      purchaseItem: {
        update: async ({ where, data }) => {
          const it = purchaseItems.find(p => p.id === where.id);
          if (it) it.receivedQuantity = String(data.receivedQuantity);
          return it;
        },
        findMany: async () => purchaseItems.map(p => ({ ...p })),
      },
      purchaseReceipt: {
        create: async ({ data }) => {
          const r = { id: 'rcv-' + Date.now(), ...data, items: [] };
          const key = `${data.businessId}_${data.idempotencyKey}`;
          if (receipts.has(key)) {
            const err = new Error('Unique constraint failed on idempotencyKey');
            err.code = 'P2002';
            err.meta = { target: ['idempotencyKey'] };
            throw err;
          }
          receipts.set(key, r);
          return r;
        },
      },
      purchaseReceiptItem: {
        create: async ({ data }) => ({ id: 'rcv-item-' + Date.now(), ...data }),
      },
      inventory: {
        upsert: async ({ where, create, update }) => {
          const key = `${where.branchId_productId.branchId}_${where.branchId_productId.productId}`;
          const current = inventories.get(key) || 0;
          const next = current + (update.quantity.increment || create.quantity);
          inventories.set(key, next);
          return { quantity: next };
        },
      },
      stockMovement: {
        create: async ({ data }) => {
          stockMovements.push(data);
          return data;
        },
      },
    };

    const db = {
      purchaseReceipt: {
        findUnique: async ({ where }) => {
          const key = `${where.businessId_idempotencyKey.businessId}_${where.businessId_idempotencyKey.idempotencyKey}`;
          return receipts.get(key) || null;
        },
      },
      $transaction: async (fn) => {
        // Track uncommitted writes for THIS specific transaction
        const uncommittedKeys = [];
        const uncommittedInvPrev = new Map();
        const uncommittedMovements = [];

        const scopedTx = {
          ...tx,
          purchaseReceipt: {
            create: async ({ data }) => {
              const r = { id: 'rcv-' + Date.now(), ...data, items: [] };
              const key = `${data.businessId}_${data.idempotencyKey}`;
              if (receipts.has(key)) {
                const err = new Error('Unique constraint failed on idempotencyKey');
                err.code = 'P2002';
                err.meta = { target: ['idempotencyKey'] };
                throw err;
              }
              receipts.set(key, r);
              uncommittedKeys.push(key);
              return r;
            },
          },
          inventory: {
            upsert: async ({ where, create, update }) => {
              const key = `${where.branchId_productId.branchId}_${where.branchId_productId.productId}`;
              if (!uncommittedInvPrev.has(key)) {
                uncommittedInvPrev.set(key, inventories.get(key) ?? null);
              }
              const current = inventories.get(key) || 0;
              const next = current + (update.quantity.increment || create.quantity);
              inventories.set(key, next);
              return { quantity: next };
            },
          },
          stockMovement: {
            create: async ({ data }) => {
              stockMovements.push(data);
              uncommittedMovements.push(data);
              return data;
            },
          },
        };

        try {
          return await fn(scopedTx);
        } catch (err) {
          // Roll back uncommitted writes of THIS transaction
          uncommittedKeys.forEach(k => receipts.delete(k));
          uncommittedInvPrev.forEach((prev, k) => {
            if (prev === null) inventories.delete(k);
            else inventories.set(k, prev);
          });
          uncommittedMovements.forEach(m => {
            const idx = stockMovements.indexOf(m);
            if (idx !== -1) stockMovements.splice(idx, 1);
          });
          throw err;
        }
      },
      _state: { receipts, inventories, stockMovements, purchaseItems },
    };

    return db;
  }

  // 1. Receiving into the wrong branch
  it('1. should reject receiving into the wrong branch', async () => {
    const db = createMockDb();
    await assert.rejects(
      async () => {
        await receivePurchaseItems(db, {
          businessId,
          branchId: branchB, // PO is for Branch A
          userId,
          purchaseId,
          idempotencyKey: 'key-1',
          receiptNumber: 'RCV-001',
          items: [{ purchaseItemId: item1, quantityReceived: 5 }],
        });
      },
      (err) => {
        assert.strictEqual(err.statusCode, 400);
        assert.strictEqual(err.code, 'BRANCH_MISMATCH');
        assert.ok(err.message.includes('Branch mismatch'));
        return true;
      }
    );
  });

  // 2. Two simultaneous requests using the same idempotency key
  it('2. should handle two simultaneous requests with the same idempotency key without duplicate increment', async () => {
    const db = createMockDb();
    const payload = {
      businessId,
      branchId: branchA,
      userId,
      purchaseId,
      idempotencyKey: 'concurrent-key',
      receiptNumber: 'RCV-002',
      items: [{ purchaseItemId: item1, quantityReceived: 4 }],
    };

    const [res1, res2] = await Promise.all([
      receivePurchaseItems(db, payload),
      receivePurchaseItems(db, payload),
    ]);

    assert.ok(['COMMITTED', 'IDEMPOTENT_REPLAY'].includes(res1.status));
    assert.ok(['COMMITTED', 'IDEMPOTENT_REPLAY'].includes(res2.status));

    // Inventory must only be incremented ONCE (4 units, NOT 8)
    const invKey = `${branchA}_${prod1}`;
    assert.strictEqual(db._state.inventories.get(invKey), 4);
    assert.strictEqual(db._state.stockMovements.length, 1);
  });

  // 3. Reusing a key with a different payload
  it('3. should reject reusing an idempotency key with a different payload or purchase order', async () => {
    const db = createMockDb();
    const key = 'shared-key-test';

    // First call commits
    const res1 = await receivePurchaseItems(db, {
      businessId,
      branchId: branchA,
      userId,
      purchaseId,
      idempotencyKey: key,
      receiptNumber: 'RCV-003',
      items: [{ purchaseItemId: item1, quantityReceived: 3 }],
    });
    assert.strictEqual(res1.status, 'COMMITTED');

    // Second call attempts reuse with different quantity
    await assert.rejects(
      async () => {
        await receivePurchaseItems(db, {
          businessId,
          branchId: branchA,
          userId,
          purchaseId,
          idempotencyKey: key,
          receiptNumber: 'RCV-004',
          items: [{ purchaseItemId: item1, quantityReceived: 5 }], // Mismatch!
        });
      },
      (err) => {
        assert.strictEqual(err.statusCode, 409);
        assert.strictEqual(err.code, 'IDEMPOTENCY_PAYLOAD_MISMATCH');
        return true;
      }
    );
  });

  // 4. Empty receiving requests
  it('4. should reject empty items array', async () => {
    const db = createMockDb();
    await assert.rejects(
      async () => {
        await receivePurchaseItems(db, {
          businessId,
          branchId: branchA,
          userId,
          purchaseId,
          idempotencyKey: 'empty-key',
          receiptNumber: 'RCV-005',
          items: [],
        });
      },
      (err) => {
        assert.strictEqual(err.statusCode, 400);
        assert.strictEqual(err.code, 'EMPTY_ITEMS_ARRAY');
        return true;
      }
    );
  });

  // 5. Zero and negative quantities
  it('5. should reject zero and negative received quantities', async () => {
    const db = createMockDb();
    for (const invalidQty of [0, -1, -5.5]) {
      await assert.rejects(
        async () => {
          await receivePurchaseItems(db, {
            businessId,
            branchId: branchA,
            userId,
            purchaseId,
            idempotencyKey: `neg-key-${invalidQty}`,
            receiptNumber: 'RCV-006',
            items: [{ purchaseItemId: item1, quantityReceived: invalidQty }],
          });
        },
        (err) => {
          assert.strictEqual(err.statusCode, 400);
          assert.strictEqual(err.code, 'INVALID_RECEIVED_QUANTITY');
          return true;
        }
      );
    }
  });

  // 6. Duplicate purchase item IDs
  it('6. should reject duplicate purchase item IDs in one request', async () => {
    const db = createMockDb();
    await assert.rejects(
      async () => {
        await receivePurchaseItems(db, {
          businessId,
          branchId: branchA,
          userId,
          purchaseId,
          idempotencyKey: 'dup-item-key',
          receiptNumber: 'RCV-007',
          items: [
            { purchaseItemId: item1, quantityReceived: 2 },
            { purchaseItemId: item1, quantityReceived: 3 }, // Duplicate!
          ],
        });
      },
      (err) => {
        assert.strictEqual(err.statusCode, 400);
        assert.strictEqual(err.code, 'DUPLICATE_PURCHASE_ITEM');
        return true;
      }
    );
  });

  // 7. Receipt and purchase-item relationship mismatches
  it('7. should reject purchase item ID that does not belong to target purchase order', async () => {
    const db = createMockDb();
    await assert.rejects(
      async () => {
        await receivePurchaseItems(db, {
          businessId,
          branchId: branchA,
          userId,
          purchaseId,
          idempotencyKey: 'foreign-item-key',
          receiptNumber: 'RCV-008',
          items: [{ purchaseItemId: 'alien-item-999', quantityReceived: 2 }],
        });
      },
      (err) => {
        assert.strictEqual(err.statusCode, 400);
        assert.strictEqual(err.code, 'RELATIONSHIP_MISMATCH');
        return true;
      }
    );
  });

  // 8. Product and branch mismatches in stock movements
  it('8. should enforce branch and product context on stock movements', async () => {
    const db = createMockDb();
    const res = await receivePurchaseItems(db, {
      businessId,
      branchId: branchA,
      userId,
      purchaseId,
      idempotencyKey: 'sm-context-key',
      receiptNumber: 'RCV-009',
      items: [{ purchaseItemId: item1, quantityReceived: 2 }],
    });

    assert.strictEqual(res.status, 'COMMITTED');
    const movement = db._state.stockMovements[0];
    assert.strictEqual(movement.branchId, branchA);
    assert.strictEqual(movement.productId, prod1);
    assert.strictEqual(movement.businessId, businessId);
    assert.strictEqual(movement.type, 'PURCHASE');
  });

  // 9. Transaction rollback when any receiving operation fails (e.g. over-receiving)
  it('9. should roll back entire transaction if any item exceeds remaining ordered quantity', async () => {
    const db = createMockDb();
    await assert.rejects(
      async () => {
        await receivePurchaseItems(db, {
          businessId,
          branchId: branchA,
          userId,
          purchaseId,
          idempotencyKey: 'rollback-key',
          receiptNumber: 'RCV-010',
          items: [
            { purchaseItemId: item1, quantityReceived: 2 },  // Valid
            { purchaseItemId: item2, quantityReceived: 99 }, // Exceeds orderedQty 5!
          ],
        });
      },
      (err) => {
        assert.strictEqual(err.statusCode, 400);
        assert.strictEqual(err.code, 'EXCEEDS_ORDERED_QUANTITY');
        return true;
      }
    );

    // Verify neither item1 nor item2 modified inventory
    assert.strictEqual(db._state.inventories.size, 0);
    assert.strictEqual(db._state.stockMovements.length, 0);
  });
});
