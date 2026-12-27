const UUID_REGEX = /^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$/;
const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const SLUG_REGEX = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;

/**
 * Validates request payload for user registration.
 */
export function validateRegister(req, res, next) {
  const { email, password, name, phone } = req.body || {};

  if (!email || typeof email !== 'string' || !EMAIL_REGEX.test(email.trim())) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'A valid email address is required.',
    });
  }

  if (!password || typeof password !== 'string' || password.length < 8) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'Password must be at least 8 characters long.',
    });
  }

  if (!name || typeof name !== 'string' || name.trim().length < 2 || name.trim().length > 100) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'Full name is required and must be between 2 and 100 characters long.',
    });
  }

  req.body.email = email.trim().toLowerCase();
  req.body.name = name.trim();
  if (phone && typeof phone === 'string') {
    req.body.phone = phone.trim();
  }
  next();
}

/**
 * Validates request payload for user login.
 */
export function validateLogin(req, res, next) {
  const { email, password } = req.body || {};

  if (!email || typeof email !== 'string' || !EMAIL_REGEX.test(email.trim())) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'A valid email address is required.',
    });
  }

  if (!password || typeof password !== 'string' || password.length === 0) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'Password is required.',
    });
  }

  req.body.email = email.trim().toLowerCase();
  next();
}

/**
 * Validates refresh token endpoint payload.
 */
export function validateRefreshToken(req, res, next) {
  const { refreshToken } = req.body || {};

  if (!refreshToken || typeof refreshToken !== 'string' || refreshToken.trim().length === 0) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'refreshToken is required in the request body.',
    });
  }

  req.body.refreshToken = refreshToken.trim();
  next();
}

/**
 * Validates business onboarding payload.
 */
export function validateOnboarding(req, res, next) {
  const { name, category, slug, branchName, branchLocation, currency } = req.body || {};

  if (!name || typeof name !== 'string' || name.trim().length < 2 || name.trim().length > 100) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'Business name is required and must be between 2 and 100 characters long.',
    });
  }

  if (slug) {
    const trimmedSlug = slug.trim().toLowerCase();
    if (!SLUG_REGEX.test(trimmedSlug)) {
      return res.status(400).json({
        success: false,
        error: 'ValidationError',
        message: 'Custom slug must contain only lowercase letters, numbers, and hyphens.',
      });
    }
    req.body.slug = trimmedSlug;
  }

  req.body.name = name.trim();
  if (category && typeof category === 'string') req.body.category = category.trim();
  if (branchName && typeof branchName === 'string') req.body.branchName = branchName.trim();
  if (branchLocation && typeof branchLocation === 'string') req.body.branchLocation = branchLocation.trim();
  if (currency && typeof currency === 'string') req.body.currency = currency.trim().toUpperCase();

  next();
}

const ASSISTANT_SCREENS = [
  'dashboard',
  'pos',
  'products',
  'inventory',
  'purchases',
  'customers',
  'reports',
  'settings',
];

/**
 * Validates the AI Assistant chat payload.
 * Body: { message (required, 1-1000 chars), screen? (known screen key),
 *         branchId? (uuid string), history? (array, max 20 items) }
 */
export function validateAssistantChat(req, res, next) {
  const { message, screen, branchId, history } = req.body || {};

  if (!message || typeof message !== 'string' || message.trim().length === 0) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'A non-empty message is required.',
    });
  }

  if (message.length > 1000) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'Message is too long. Please keep it under 1000 characters.',
    });
  }

  if (screen !== undefined && !ASSISTANT_SCREENS.includes(screen)) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'Unknown screen context.',
    });
  }

  if (branchId !== undefined && typeof branchId !== 'string') {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'branchId must be a string.',
    });
  }

  if (history !== undefined && (!Array.isArray(history) || history.length > 20)) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'history must be an array of at most 20 items.',
    });
  }

  req.body.message = message.trim();
  next();
}

/**
 * Validates request payload for creating a new business (legacy endpoint).
 */
export function validateCreateBusiness(req, res, next) {
  const { name, slug } = req.body || {};

  if (!name || typeof name !== 'string' || name.trim().length === 0) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'Business name is required.',
    });
  }

  const trimmedName = name.trim();
  if (trimmedName.length < 2 || trimmedName.length > 100) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'Business name must be between 2 and 100 characters long.',
    });
  }

  if (slug !== undefined && slug !== null) {
    if (typeof slug !== 'string' || slug.trim().length === 0) {
      return res.status(400).json({
        success: false,
        error: 'ValidationError',
        message: 'If provided, slug must be a non-empty string.',
      });
    }
    const trimmedSlug = slug.trim();
    if (trimmedSlug.length < 2 || trimmedSlug.length > 100) {
      return res.status(400).json({
        success: false,
        error: 'ValidationError',
        message: 'Slug must be between 2 and 100 characters long.',
      });
    }
    if (!SLUG_REGEX.test(trimmedSlug)) {
      return res.status(400).json({
        success: false,
        error: 'ValidationError',
        message: 'Slug must contain only lowercase letters, numbers, and single hyphens between words.',
      });
    }
    req.body.slug = trimmedSlug;
  }

  req.body.name = trimmedName;
  next();
}

/**
 * Validates that req.params[paramName] is a valid UUID.
 */
export function validateUuidParam(paramName = 'id') {
  return (req, res, next) => {
    const value = req.params[paramName];
    if (!value || !UUID_REGEX.test(value)) {
      return res.status(400).json({
        success: false,
        error: 'ValidationError',
        message: `Invalid identifier format for '${paramName}'. Must be a valid UUID.`,
      });
    }
    next();
  };
}

/**
 * Validates payload for creating a purchase order.
 */
export function validatePurchaseCreate(req, res, next) {
  const { businessId, branchId, supplierName } = req.body || {};

  // businessId is verified by requireMembership (req.businessId) and is not
  // required in the body. If a client still sends one, it must match the
  // verified tenant — a mismatch is a cross-business attempt, not a typo
  // we silently honour.
  if (businessId !== undefined && businessId !== req.businessId) {
    return res.status(403).json({
      success: false,
      error: 'Forbidden',
      message: 'businessId does not match the verified business for this request.',
    });
  }

  if (!branchId || typeof branchId !== 'string' || !UUID_REGEX.test(branchId)) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'Valid branchId is required.',
    });
  }

  if (!supplierName || typeof supplierName !== 'string' || supplierName.trim().length === 0) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'Supplier name is required.',
    });
  }

  req.body.branchId = branchId;
  req.body.supplierName = supplierName.trim();
  next();
}

/**
 * Validates payload for adding items to a purchase order.
 */
export function validatePurchaseItemCreate(req, res, next) {
  const { items } = req.body || {};
  if (!Array.isArray(items) || items.length === 0) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'At least one purchase item must be provided.',
    });
  }
  const seen = new Set();
  for (const it of items) {
    const { productId, orderedQuantity, unitCost } = it;
    if (!productId || typeof productId !== 'string') {
      return res.status(400).json({
        success: false,
        error: 'ValidationError',
        message: 'Each item must have a valid productId.',
      });
    }
    if (seen.has(productId)) {
      return res.status(400).json({
        success: false,
        error: 'ValidationError',
        message: `Duplicate productId ${productId} in items.`,
      });
    }
    seen.add(productId);
    if (orderedQuantity === undefined || isNaN(Number(orderedQuantity)) || Number(orderedQuantity) <= 0) {
      return res.status(400).json({
        success: false,
        error: 'ValidationError',
        message: 'orderedQuantity must be a positive number.',
      });
    }
    if (unitCost === undefined || isNaN(Number(unitCost)) || Number(unitCost) < 0) {
      return res.status(400).json({
        success: false,
        error: 'ValidationError',
        message: 'unitCost must be a non‑negative number.',
      });
    }
  }
  req.body.items = items;
  next();
}

/**
 * Validates payload for receiving stock.
 */
export function validateReceivePayload(req, res, next) {
  const { idempotencyKey, receiptNumber, branchId, items } = req.body || {};

  if (!idempotencyKey || typeof idempotencyKey !== 'string' || idempotencyKey.trim().length === 0) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'idempotencyKey is required.',
    });
  }

  if (!receiptNumber || typeof receiptNumber !== 'string' || receiptNumber.trim().length === 0) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'receiptNumber is required.',
    });
  }

  if (!branchId || typeof branchId !== 'string' || branchId.trim().length === 0) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'branchId is required.',
    });
  }

  if (!Array.isArray(items) || items.length === 0) {
    return res.status(400).json({
      success: false,
      error: 'ValidationError',
      message: 'At least one receipt item must be provided.',
    });
  }

  const seen = new Set();
  for (const it of items) {
    const { purchaseItemId, quantityReceived } = it;
    if (!purchaseItemId || typeof purchaseItemId !== 'string') {
      return res.status(400).json({
        success: false,
        error: 'ValidationError',
        message: 'purchaseItemId is required for each receipt item.',
      });
    }
    if (seen.has(purchaseItemId)) {
      return res.status(400).json({
        success: false,
        error: 'ValidationError',
        message: `Duplicate purchaseItemId ${purchaseItemId} in receipt.`,
      });
    }
    seen.add(purchaseItemId);
    if (quantityReceived === undefined || isNaN(Number(quantityReceived)) || Number(quantityReceived) <= 0) {
      return res.status(400).json({
        success: false,
        error: 'ValidationError',
        message: 'quantityReceived must be a positive number.',
      });
    }
  }

  req.body.idempotencyKey = idempotencyKey.trim();
  req.body.receiptNumber = receiptNumber.trim();
  req.body.branchId = branchId.trim();
  req.body.items = items;
  next();
}
