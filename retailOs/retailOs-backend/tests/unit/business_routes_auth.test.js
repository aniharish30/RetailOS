import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { prisma } from '../../src/config/prisma.js';
import { BusinessController } from '../../src/controllers/businessController.js';
import businessRoutes from '../../src/routes/businessRoutes.js';

const BIZ_A = '22222222-2222-4222-a222-222222222222';
const BIZ_B = '33333333-3333-4333-a333-333333333333';

function fakeRes() {
  return {
    statusCode: null,
    body: null,
    status(code) { this.statusCode = code; return this; },
    json(payload) { this.body = payload; return this; },
  };
}

describe('Business routes authorization', () => {
  it('exposes no public POST / route (creation is onboarding-only)', () => {
    const layers = businessRoutes.stack ?? [];
    const postLayers = layers.filter(
      (layer) => layer.route && layer.route.methods && layer.route.methods.post,
    );
    assert.equal(postLayers.length, 0);
  });

  it('getById rejects reading a business other than the verified tenant', async () => {
    const orig = prisma.business.findUnique;
    let queried = false;
    prisma.business.findUnique = async () => { queried = true; return null; };
    try {
      const req = { businessId: BIZ_A, params: { id: BIZ_B } };
      const res = fakeRes();
      await BusinessController.getById(req, res, (err) => { throw err; });
      assert.equal(res.statusCode, 403);
      assert.equal(queried, false);
    } finally {
      prisma.business.findUnique = orig;
    }
  });

  it('getById returns the business for a verified member of it', async () => {
    const orig = prisma.business.findUnique;
    prisma.business.findUnique = async ({ where }) => ({
      id: where.id, name: 'Shop A', slug: 'shop-a', createdAt: new Date(0),
    });
    try {
      const req = { businessId: BIZ_A, params: { id: BIZ_A } };
      const res = fakeRes();
      await BusinessController.getById(req, res, (err) => { throw err; });
      assert.equal(res.statusCode, 200);
      assert.equal(res.body.data.id, BIZ_A);
    } finally {
      prisma.business.findUnique = orig;
    }
  });
});
