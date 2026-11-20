import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../../generated/prisma/client.ts';
import { config } from './env.js';

let prismaInstance = null;

export function getPrismaClient() {
  if (!prismaInstance) {
    if (!config.databaseUrl) {
      throw new Error('DATABASE_URL is required to initialize Prisma Client.');
    }

    const adapter = new PrismaPg({
      connectionString: config.databaseUrl,
    });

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
}
