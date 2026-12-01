import 'dotenv/config';

export const config = {
  port: parseInt(process.env.PORT || '5000', 10),
  nodeEnv: process.env.NODE_ENV || 'development',
  isProduction: process.env.NODE_ENV === 'production',
  databaseUrl: process.env.DATABASE_URL,
  directUrl: process.env.DIRECT_URL,
  corsOrigin: process.env.CORS_ORIGIN || '*',

  // JWT Configuration
  jwtAccessSecret: process.env.JWT_ACCESS_SECRET || 'retailos-dev-jwt-access-secret-32-chars-min',
  jwtRefreshSecret: process.env.JWT_REFRESH_SECRET || 'retailos-dev-jwt-refresh-secret-32-chars-min',
  jwtAccessExpiry: process.env.JWT_ACCESS_EXPIRY || '15m',
  jwtRefreshExpiry: process.env.JWT_REFRESH_EXPIRY || '7d',
  jwtRefreshExpiryMs: 7 * 24 * 60 * 60 * 1000, // 7 days in milliseconds
};

if (!config.databaseUrl) {
  console.warn('⚠️  WARNING: DATABASE_URL environment variable is not defined.');
}
