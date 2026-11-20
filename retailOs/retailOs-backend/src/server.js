import app from './app.js';
import { config } from './config/env.js';
import { checkDatabaseHealth, disconnectPrisma } from './config/prisma.js';

async function bootstrap() {
  console.log('🚀 Initializing RetailOS Backend...');

  // Verify database connectivity on startup
  const health = await checkDatabaseHealth();
  if (health.connected) {
    console.log('✅ Connected to Neon PostgreSQL database.');
  } else {
    console.warn('⚠️  Database connectivity check failed on startup:', health.error);
  }

  const server = app.listen(config.port, () => {
    console.log(`📡 RetailOS Server listening on port ${config.port} [${config.nodeEnv}]`);
    console.log(`   Health Check: http://localhost:${config.port}/api/health`);
    console.log(`   Business API: http://localhost:${config.port}/api/v1/businesses`);
  });

  // Graceful shutdown handling
  const shutdown = async (signal) => {
    console.log(`\n🛑 Received ${signal}. Starting graceful shutdown...`);
    server.close(async () => {
      console.log('🔒 HTTP server closed.');
      await disconnectPrisma();
      console.log('🔌 Database connection closed. Goodbye.');
      process.exit(0);
    });

    // Force close if graceful shutdown hangs
    setTimeout(() => {
      console.error('⚠️  Forced shutdown after 10s timeout.');
      process.exit(1);
    }, 10000).unref();
  };

  process.on('SIGTERM', () => shutdown('SIGTERM'));
  process.on('SIGINT', () => shutdown('SIGINT'));
}

bootstrap().catch((err) => {
  console.error('❌ Fatal error during server bootstrap:', err);
  process.exit(1);
});
