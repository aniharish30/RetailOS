/**
 * Minimal in-memory rate limiter middleware.
 *
 * Suitable for a single-instance deployment (the current RetailOS
 * backend). If the backend is later scaled to multiple instances,
 * replace the Map with a shared store (e.g. Redis) — the middleware
 * interface stays the same.
 *
 * @param {object} options
 * @param {number} options.windowMs - window length in milliseconds
 * @param {number} options.max - max requests per key per window
 * @param {(req) => string} [options.keyFn] - defaults to the
 *   authenticated user id, falling back to the client IP.
 */
export function createRateLimiter({ windowMs, max, keyFn, message } = {}) {
  const hits = new Map(); // key -> { count, resetAt }

  const getKey =
    keyFn ?? ((req) => req.user?.id || req.ip || 'anonymous');

  return function rateLimiter(req, res, next) {
    const now = Date.now();
    const key = getKey(req);

    let entry = hits.get(key);
    if (!entry || now >= entry.resetAt) {
      entry = { count: 0, resetAt: now + windowMs };
      hits.set(key, entry);
    }

    entry.count += 1;

    if (entry.count > max) {
      return res.status(429).json({
        success: false,
        error: 'TooManyRequests',
        message: message || 'Too many requests. Please wait a moment and try again.',
      });
    }

    // Opportunistic cleanup so the map cannot grow without bound.
    if (hits.size > 10000) {
      for (const [k, v] of hits) {
        if (now >= v.resetAt) hits.delete(k);
      }
    }

    return next();
  };
}
