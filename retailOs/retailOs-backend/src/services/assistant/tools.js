import { prisma } from '../../config/prisma.js';
import { config } from '../../config/env.js';

/**
 * Read-only business-data tools for the AI Assistant.
 *
 * Security rules (do not weaken):
 * - Every function here takes `businessId` from the VERIFIED tenant
 *   context (req.membership, set by requireMembership middleware).
 *   The user's message and the AI model can never choose the business.
 * - Read-only: no creates, updates or deletes, ever.
 * - Results are small, plain summaries (names, quantities, counts)
 *   suitable for putting into the model context. No credentials, no
 *   user records, no other business's data.
 * - Sales / invoice / customer questions have NO tool yet: those
 *   modules do not exist in the backend today, so the assistant must
 *   say the data is not available instead of inventing numbers.
 */

const MAX_ITEMS = 10;

function toNumber(decimal) {
  // Prisma Decimal -> plain number for display purposes.
  return decimal == null ? 0 : Number(decimal);
}

/** Products at or below the low-stock threshold for one business. */
export async function getLowStockItems(businessId, threshold = config.aiLowStockThreshold) {
  const rows = await prisma.inventory.findMany({
    where: { businessId },
    include: {
      product: { select: { name: true, sku: true } },
      branch: { select: { name: true } },
    },
    orderBy: { quantity: 'asc' },
    take: 100,
  });

  const low = rows
    .map((row) => ({
      product: row.product.name,
      sku: row.product.sku,
      branch: row.branch.name,
      quantity: toNumber(row.quantity),
    }))
    .filter((item) => item.quantity <= threshold)
    .slice(0, MAX_ITEMS);

  return { threshold, items: low };
}

/** Total product count and out-of-stock count for one business. */
export async function getInventorySummary(businessId) {
  const [productCount, inventoryRows] = await Promise.all([
    prisma.product.count({ where: { businessId } }),
    prisma.inventory.findMany({
      where: { businessId },
      select: { quantity: true },
    }),
  ]);

  const outOfStock = inventoryRows.filter((row) => toNumber(row.quantity) <= 0).length;

  return { productCount, trackedItems: inventoryRows.length, outOfStock };
}

/** Recent purchase orders for one business (last `days` days). */
export async function getRecentPurchases(businessId, days = 30) {
  const since = new Date(Date.now() - days * 24 * 60 * 60 * 1000);

  const purchases = await prisma.purchase.findMany({
    where: { businessId, createdAt: { gte: since } },
    include: {
      branch: { select: { name: true } },
      items: { select: { orderedQuantity: true, receivedQuantity: true, unitCost: true } },
    },
    orderBy: { createdAt: 'desc' },
    take: MAX_ITEMS,
  });

  return purchases.map((purchase) => ({
    supplier: purchase.supplierName,
    status: purchase.status,
    branch: purchase.branch.name,
    date: purchase.createdAt.toISOString().slice(0, 10),
    totalOrdered: purchase.items.reduce((sum, i) => sum + toNumber(i.orderedQuantity), 0),
    totalReceived: purchase.items.reduce((sum, i) => sum + toNumber(i.receivedQuantity), 0),
    totalValue: purchase.items.reduce(
      (sum, i) => sum + toNumber(i.orderedQuantity) * toNumber(i.unitCost),
      0,
    ),
  }));
}

/**
 * Detects which data tools (if any) a question needs and runs them.
 * Detection is deterministic keyword matching on the server — the AI
 * model does not decide which queries run or with what parameters.
 *
 * Returns { toolResults: { name: result }, usedTools: string[] }.
 */
export async function runDataToolsForQuestion(message, businessId) {
  const text = (message || '').toLowerCase();
  const toolResults = {};
  const usedTools = [];

  // Each tool runs in isolation: if one data source fails (for example
  // a database table that does not exist yet), the failure is logged
  // server-side and that tool is reported as { unavailable: true } —
  // the raw error NEVER reaches the model or the user, and the rest of
  // the chat (help answers, other tools) keeps working.
  async function runTool(name, fn) {
    usedTools.push(name);
    try {
      toolResults[name] = await fn();
    } catch (err) {
      console.error(`[assistant] data tool "${name}" failed:`, err);
      toolResults[name] = { unavailable: true };
    }
  }

  if (
    text.includes('low stock') ||
    text.includes('low in stock') ||
    text.includes('out of stock') ||
    text.includes('running low') ||
    text.includes('reorder')
  ) {
    await runTool('lowStock', () => getLowStockItems(businessId));
  }

  if (
    text.includes('how many products') ||
    text.includes('inventory summary') ||
    text.includes('stock summary') ||
    text.includes('total products')
  ) {
    await runTool('inventorySummary', () => getInventorySummary(businessId));
  }

  if (
    text.includes('recent purchase') ||
    text.includes('latest purchase') ||
    text.includes('purchases this month') ||
    text.includes('recent purchases')
  ) {
    await runTool('recentPurchases', () => getRecentPurchases(businessId));
  }

  return { toolResults, usedTools };
}

/**
 * Question patterns about modules that have no backend data yet
 * (sales/invoices/customers). The assistant must be honest about this
 * instead of inventing figures.
 */
export function detectUnavailableDataQuestion(message) {
  const text = (message || '').toLowerCase();
  const patterns = [
    "today's total sales",
    'todays total sales',
    'total sales today',
    'sales today',
    'how many invoices',
    'invoices were generated',
    'invoices today',
    'sold the most',
    'best selling',
    'best-selling',
    'outstanding balance',
    'customers owe',
    'customer balance',
  ];
  return patterns.some((pattern) => text.includes(pattern));
}
