import { PrismaPg } from '@prisma/adapter-pg';
import pkg from '../../generated/prisma/index.js';
import { config } from './env.js';
import 'dotenv/config';

const { PrismaClient } = pkg;
export const Decimal = pkg.Prisma.Decimal;

let prismaInstance = null;

export function getPrismaClient() {
  if (!prismaInstance) {
    if (!config.databaseUrl) {
      throw new Error('DATABASE_URL is required to initialize Prisma Client.');
    }

    const adapter = new PrismaPg({
      connectionString: config.databaseUrl,
      max: 10,
      idleTimeoutMillis: 30000,
      connectionTimeoutMillis: 10000,
    });

    prismaInstance = new PrismaClient({
      adapter,
      log: config.isProduction ? ['error', 'warn'] : ['query', 'error', 'warn'],
    });
  }

  return prismaInstance;
}

/**
 * Carefully designed lazy Prisma client.
 *
 * Why this exists:
 * - Importing this module must never require DATABASE_URL or open a
 *   database connection. Previously `export const prisma = getPrismaClient()`
 *   did both at import time, which crashed unit tests that only import
 *   `prisma` in order to replace individual methods with mocks.
 * - Reading a method (e.g. saving `const orig = prisma.user.findUnique`)
 *   or replacing it (`prisma.user.findUnique = mock`, as the unit tests in
 *   tests/unit/auth_service.test.js and tests/unit/isolation.test.js do)
 *   must not initialise the real client either.
 *
 * How it works (no Proxy):
 * - `prisma` is a plain object with one explicit delegate object per
 *   Prisma model in prisma/schema.prisma, plus the client-level methods
 *   used in this codebase ($transaction, $queryRaw, ...).
 * - Every delegate method is a stable, own, writable property, so tests
 *   can save it, replace it with a mock and restore it afterwards —
 *   exactly the pattern the existing tests use.
 * - A delegate method only calls getPrismaClient() when it is actually
 *   invoked and has not been replaced. That is the first moment a real
 *   database connection can be created, and getPrismaClient() still
 *   throws a clear error at that point if DATABASE_URL is missing.
 * - Production behaviour is unchanged: services import { prisma } as
 *   before and their calls are forwarded, arguments and return values
 *   untouched, to the same singleton PrismaClient created by
 *   getPrismaClient(). $transaction callbacks receive the real
 *   transaction client from the real PrismaClient.
 */
const PRISMA_MODELS = [
  'user',
  'business',
  'membership',
  'branch',
  'refreshToken',
  'product',
  'purchase',
  'purchaseItem',
  'purchaseReceipt',
  'purchaseReceiptItem',
  'inventory',
  'stockMovement',
];

const PRISMA_DELEGATE_METHODS = [
  'findUnique',
  'findUniqueOrThrow',
  'findFirst',
  'findFirstOrThrow',
  'findMany',
  'create',
  'createMany',
  'createManyAndReturn',
  'update',
  'updateMany',
  'updateManyAndReturn',
  'upsert',
  'delete',
  'deleteMany',
  'count',
  'aggregate',
  'groupBy',
];

const PRISMA_CLIENT_METHODS = [
  '$transaction',
  '$queryRaw',
  '$queryRawUnsafe',
  '$executeRaw',
  '$executeRawUnsafe',
  '$connect',
  '$disconnect',
];

function createLazyModelDelegate(modelName) {
  const delegate = {};

  for (const methodName of PRISMA_DELEGATE_METHODS) {
    delegate[methodName] = (...args) =>
      getPrismaClient()[modelName][methodName](...args);
  }

  return delegate;
}

function createLazyPrismaClient() {
  const client = {};

  for (const modelName of PRISMA_MODELS) {
    client[modelName] = createLazyModelDelegate(modelName);
  }

  for (const methodName of PRISMA_CLIENT_METHODS) {
    client[methodName] = (...args) => getPrismaClient()[methodName](...args);
  }

  return client;
}

export const prisma = createLazyPrismaClient();

export async function checkDatabaseHealth() {
  try {
    await prisma.$queryRaw`SELECT 1`;
    return { connected: true };
  } catch (error) {
    return {
      connected: false,
      error: config.isProduction ? 'Database connection unavailable' : error.message,
    };
  }
}

export async function disconnectPrisma() {
  if (prismaInstance) {
    await prismaInstance.$disconnect();
    prismaInstance = null;
  }
}
