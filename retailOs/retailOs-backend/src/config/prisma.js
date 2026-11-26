import pg from 'pg';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../../generated/prisma/client.ts';
import { config } from './env.js';

let prismaInstance = null;
let poolInstance = null;

export function getPrismaClient() {
  if (!prismaInstance) {
    if (!config.databaseUrl) {
      throw new Error('DATABASE_URL is required to initialize Prisma Client.');
    }

    // Use a pg.Pool for robust connection management with Neon serverless
    poolInstance = new pg.Pool({
      connectionString: config.databaseUrl,
      max: 10,
      idleTimeoutMillis: 30000,
      connectionTimeoutMillis: 10000,
    });

    const adapter = new PrismaPg(poolInstance);

    prismaInstance = new PrismaClient({
      adapter,
      log: config.isProduction ? ['error', 'warn'] : ['query', 'error', 'warn'],
    });
  }

  return prismaInstance;
}

export const prisma = getPrismaClient();

export async function checkDatabaseHealth() {
  try {
    // Perform a lightweight ping to the database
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
  if (poolInstance) {
    await poolInstance.end();
    poolInstance = null;
  }
}
