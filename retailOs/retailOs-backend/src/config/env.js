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

  // AI Assistant Configuration (server-side only — never expose to clients)
  // The assistant is disabled (status endpoint reports unavailable and
  // chat returns 503) until AI_API_KEY is set.
  aiProvider: process.env.AI_PROVIDER || 'openai-compatible',
  aiApiKey: process.env.AI_API_KEY || '',
  aiModel: process.env.AI_MODEL || 'gpt-4o-mini',
  aiBaseUrl: process.env.AI_BASE_URL || 'https://api.openai.com/v1',
  aiLowStockThreshold: parseInt(process.env.AI_LOW_STOCK_THRESHOLD || '10', 10),
};

// Production guard: never run with the hardcoded dev JWT secrets.
// Anyone who has seen this repo could forge login tokens for any user.
const DEV_JWT_SECRETS = new Set([
  'retailos-dev-jwt-access-secret-32-chars-min',
  'retailos-dev-jwt-refresh-secret-32-chars-min',
]);
if (config.isProduction) {
  for (const [name, value] of [
    ['JWT_ACCESS_SECRET', config.jwtAccessSecret],
    ['JWT_REFRESH_SECRET', config.jwtRefreshSecret],
  ]) {
    if (!value || DEV_JWT_SECRETS.has(value) || value.length < 32) {
      throw new Error(
        `${name} must be set to a unique secret of at least 32 characters in production.`
      );
    }
  }
  if (config.corsOrigin === '*') {
    console.warn('WARNING: CORS_ORIGIN is "*" in production. Set it to your app origin.');
  }
}

if (!config.databaseUrl) {
  console.warn('⚠️  WARNING: DATABASE_URL environment variable is not defined.');
}
