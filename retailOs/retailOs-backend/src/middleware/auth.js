import { prisma } from '../config/prisma.js';
import { verifyAccessToken } from '../utils/token.js';

/**
 * Authentication Middleware
 * Validates JWT access token from Authorization header and attaches req.user.
 */
export async function authenticate(req, res, next) {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({
        success: false,
        error: 'Unauthorized',
        message: 'Authentication token is missing or malformed.',
      });
    }

    const token = authHeader.substring(7).trim();
    let decoded;

    try {
      decoded = verifyAccessToken(token);
    } catch (jwtErr) {
      const isExpired = jwtErr.name === 'TokenExpiredError';
      return res.status(401).json({
        success: false,
        error: isExpired ? 'TokenExpired' : 'Unauthorized',
        message: isExpired ? 'Access token has expired.' : 'Invalid access token.',
      });
    }

    if (!decoded.sub) {
      return res.status(401).json({
        success: false,
        error: 'Unauthorized',
        message: 'Invalid token payload.',
      });
    }

    // Verify user exists and is active in database
    const user = await prisma.user.findUnique({
      where: { id: decoded.sub },
      select: {
        id: true,
        email: true,
        name: true,
        phone: true,
        isActive: true,
      },
    });

    if (!user || !user.isActive) {
      return res.status(401).json({
        success: false,
        error: 'Unauthorized',
        message: 'User account is invalid or deactivated.',
      });
    }

    req.user = user;
    next();
  } catch (error) {
    next(error);
  }
}

/**
 * Tenant Isolation & Role-Based Authorization Middleware
 * Enforces business-level isolation: verifies the authenticated user has
 * an active membership in the target business with the permitted role(s).
 * 
 * Never trusts business IDs supplied by the frontend without checking membership!
 * 
 * @param {string[]} [allowedRoles=[]] Optional list of allowed roles (e.g. ['OWNER', 'MANAGER'])
 */
export function requireMembership(allowedRoles = []) {
  return async (req, res, next) => {
    try {
      if (!req.user || !req.user.id) {
        return res.status(401).json({
          success: false,
          error: 'Unauthorized',
          message: 'Authentication required before checking business permissions.',
        });
      }

      // Extract target businessId from header, params, or query
      const businessId =
        req.headers['x-business-id'] ||
        req.params.businessId ||
        req.query.businessId ||
        req.body?.businessId;

      if (!businessId) {
        return res.status(400).json({
          success: false,
          error: 'MissingBusinessId',
          message: 'Target business ID must be provided via the x-business-id header or request parameters.',
        });
      }

      // Query membership to verify tenant isolation
      const membership = await prisma.membership.findUnique({
        where: {
          userId_businessId: {
            userId: req.user.id,
            businessId,
          },
        },
        include: {
          business: {
            include: {
              branches: true,
            },
          },
        },
      });

      if (!membership) {
        return res.status(403).json({
          success: false,
          error: 'Forbidden',
          message: 'Access denied. You do not have membership in this business organization.',
        });
      }

      // Check role permissions if restricted
      if (allowedRoles.length > 0 && !allowedRoles.includes(membership.role)) {
        return res.status(403).json({
          success: false,
          error: 'Forbidden',
          message: `Access denied. Requires one of the following roles: ${allowedRoles.join(', ')}.`,
        });
      }

      // Attach verified tenant context to request
      req.membership = membership;
      req.business = membership.business;
      req.businessId = businessId;

      next();
    } catch (error) {
      next(error);
    }
  };
}
