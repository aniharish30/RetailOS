import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { prisma } from '../../src/config/prisma.js';
import { PurchaseController } from '../../src/controllers/purchaseController.js';
import { PurchaseService } from '../../src/services/purchaseService.js';
import { validatePurchaseCreate } from '../../src/middleware/validate.js';

const BIZ_A = '22222222-2222-4222-a222-222222222222';
const BIZ_B = '33333333-3333-4333-a333-333333333333';
const BRANCH = '44444444-4444-4444-a444-444444444444';

function fakeRes() {
  return {
    statusCode: null,
    body: null,
    status(code) { this.statusCode = code; return this; },
    json(payload) { this.body = payload; return this; },
  };
}

describe('Purchase tenant isolation', () => {
  it('create uses the verified req.businessId, never a body businessId', async () => {
    const origBranch = prisma.branch.findFirst;
    const origCreate = prisma.purchase.create;
    let createdWith = null;
    prisma.branch.findFirst = async () => ({ id: BRANCH });
    prisma.purchase.create = async ({ data }) => { createdWith = data; return { id: 'p1', ...data }; };
    try {
      const req = {
        businessId: BIZ_A,
        user: { id: 'user-1' },
        body: { businessId: BIZ_B, branchId: BRANCH, supplierName: 'Supplier' },
      };
      const res = fakeRes();
      await PurchaseController.create(req, res, (err) => { throw err; });
      assert.equal(res.statusCode, 201);
      assert.equal(createdWith.businessId, BIZ_A);
    } finally {
      prisma.branch.findFirst = origBranch;
      prisma.purchase.create = origCreate;
    }
  });

  it('validator rejects a body businessId that differs from the verified tenant', () => {
    const req = { businessId: BIZ_A, body: { businessId: BIZ_B, branchId: BRANCH, supplierName: 'S' } };
    const res = fakeRes();
    let nextCalled = false;
    validatePurchaseCreate(req, res, () => { nextCalled = true; });
    assert.equal(res.statusCode, 403);
    assert.equal(nextCalled, false);
  });

  it('validator no longer requires businessId in the body', () => {
    const req = { businessId: BIZ_A, body: { branchId: BRANCH, supplierName: 'S' } };
    const res = fakeRes();
    let nextCalled = false;
    validatePurchaseCreate(req, res, () => { nextCalled = true; });
    assert.equal(nextCalled, true);
  });

  it('createPurchase rejects a branch from another business', async () => {
    const origBranch = prisma.branch.findFirst;
    prisma.branch.findFirst = async () => null;
    try {
      await assert.rejects(
        () => PurchaseService.createPurchase({
          businessId: BIZ_A, branchId: BRANCH, supplierName: 'S', createdById: 'user-1',
        }),
        (err) => err.statusCode === 404,
      );
    } finally {
      prisma.branch.findFirst = origBranch;
    }
  });

  it('addItems rejects products from another business', async () => {
    const origFindUnique = prisma.purchase.findUnique;
    const origProductFindMany = prisma.product.findMany;
    prisma.purchase.findUnique = async () => ({ businessId: BIZ_A, status: 'ORDERED' });
    prisma.product.findMany = async () => []; // product belongs to BIZ_B
    try {
      await assert.rejects(
        () => PurchaseService.addItemsToPurchase('purchase-1', BIZ_A, [
          { productId: 'product-of-b', orderedQuantity: 1, unitCost: 10 },
        ]),
        (err) => err.statusCode === 404,
      );
    } finally {
      prisma.purchase.findUnique = origFindUnique;
      prisma.product.findMany = origProductFindMany;
    }
  });
});
