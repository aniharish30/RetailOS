const UUID_REGEX = /^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$/;

/**
 * Validates request payload for creating a new business.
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

    // Slug format: lowercase letters, numbers, and hyphens only
    const SLUG_REGEX = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;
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
 * Validates that req.params.id is a valid UUID.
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
