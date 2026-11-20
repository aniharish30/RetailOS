import { checkDatabaseHealth } from '../config/prisma.js';
import { config } from '../config/env.js';

export class HealthController {
  /**
   * GET /api/health
   * Health check endpoint reporting service and database status
   */
  static async getHealth(req, res) {
    const dbStatus = await checkDatabaseHealth();
    const isHealthy = dbStatus.connected;

    const statusCode = isHealthy ? 200 : 503;

    return res.status(statusCode).json({
      status: isHealthy ? 'ok' : 'degraded',
      service: 'RetailOS Backend API',
      version: '1.0.0',
      timestamp: new Date().toISOString(),
      uptimeSeconds: Math.floor(process.uptime()),
      environment: config.nodeEnv,
      database: isHealthy ? 'connected' : 'disconnected',
    });
  }
}
