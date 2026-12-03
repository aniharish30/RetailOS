import { config } from '../config/env.js';

/**
 * 404 Handler for undefined routes
 */
export function notFoundHandler(req, res, next) {
  res.status(404).json({
    success: false,
    error: 'Not Found',
    message: `Cannot ${req.method} ${req.originalUrl}`,
  });
}

/**
 * Centralized application error handler
 * Ensures database credentials and internal details are never leaked.
 */
export function errorHandler(err, req, res, next) {
  // If headers already sent, delegate to default Express error handler
  if (res.headersSent) {
    return next(err);
  }

  // Handle JSON parsing errors from express.json()
  if (err instanceof SyntaxError && err.status === 400 && 'body' in err) {
    return res.status(400).json({
      success: false,
      error: 'Invalid JSON',
      message: 'The request body contains malformed JSON.',
    });
  }

  // Handle Prisma unique constraint violation (code P2002)
  if (err.code === 'P2002') {
    const target = Array.isArray(err.meta?.target) ? err.meta.target.join(', ') : err.meta?.target || 'field';
    return res.status(409).json({
      success: false,
      error: 'Conflict',
      message: `A record with this ${target} already exists.`,
    });
  }

  // Handle Prisma record not found (code P2025)
  if (err.code === 'P2025') {
    return res.status(404).json({
      success: false,
      error: 'Not Found',
      message: 'The requested resource does not exist.',
    });
  }

  // Handle custom application errors with an explicit statusCode
  const statusCode = err.statusCode || (err.status >= 400 && err.status < 600 ? err.status : 500);

  // Safe error logging (avoid logging sensitive payload/env info)
  if (statusCode >= 500) {
    console.error(`[ERROR] ${req.method} ${req.url} - ${err.message || 'Internal Server Error'}`);
    if (!config.isProduction && err.stack) {
      console.error(err.stack);
    }
  }

  // Clean error response: server-side errors (5xx) NEVER expose their
  // raw message to clients, in any environment — Prisma/DB errors carry
  // table names, SQL fragments and other internals. The real error is
  // logged above for developers. Client errors (<500) keep their
  // message: those are authored, user-safe strings (validation,
  // auth, conflict, ...).
  const clientMessage = statusCode >= 500
    ? 'An unexpected internal server error occurred.'
    : (err.message || 'Internal Server Error');

  res.status(statusCode).json({
    success: false,
    error: err.name || (statusCode >= 500 ? 'Internal Server Error' : 'Error'),
    message: clientMessage,
  });
}
