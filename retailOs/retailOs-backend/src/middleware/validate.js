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

/**
 * Validates request payload for creating a new business (legacy endpoint).
 */
export function validateCreateBusiness(req, res, next) {
  const { name, slug } = req.body || {};

  if (!name || typeof name !== 'string' || name.trim().length === 0) {
    return res.status(400).json({
      success: false,
      error: 'Validation Error',
      message: 'Business name is required.',
    });
  }

  const trimmedName = name.trim();
  if (trimmedName.length < 2 || trimmedName.length > 100) {
    return res.status(400).json({
      success: false,
      error: 'Validation Error',
      message: 'Business name must be between 2 and 100 characters long.',
    });
  }

  if (slug !== undefined && slug !== null) {
    if (typeof slug !== 'string' || slug.trim().length === 0) {
      return res.status(400).json({
        success: false,
        error: 'Validation Error',
        message: 'If provided, slug must be a non-empty string.',
      });
    }

    const trimmedSlug = slug.trim();
    if (trimmedSlug.length < 2 || trimmedSlug.length > 100) {
      return res.status(400).json({
        success: false,
        error: 'Validation Error',
        message: 'Slug must be between 2 and 100 characters long.',
      });
    }

    if (!SLUG_REGEX.test(trimmedSlug)) {
      return res.status(400).json({
        success: false,
        error: 'Validation Error',
        message: 'Slug must contain only lowercase letters, numbers, and single hyphens between words.',
      });
    }
  }

  req.body.name = trimmedName;
  if (slug) {
    req.body.slug = slug.trim();
  }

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
        error: 'Validation Error',
        message: `Invalid identifier format for '${paramName}'. Must be a valid UUID.`,
      });
    }

    next();
  };
}
