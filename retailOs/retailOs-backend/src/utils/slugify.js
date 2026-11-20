/**
 * Converts a string into a clean, URL-safe slug.
 * - Converts to lowercase
 * - Replaces whitespace and non-alphanumeric characters with hyphens
 * - Removes repeated hyphens
 * - Strips leading and trailing hyphens
 * 
 * @param {string} text
 * @returns {string}
 */
export function slugify(text) {
  if (!text || typeof text !== 'string') {
    return '';
  }

  return text
    .toString()
    .toLowerCase()
    .trim()
    .replace(/[^\w\s-]/g, '') // Remove non-word characters except hyphen and spaces
    .replace(/[\s_-]+/g, '-')   // Replace spaces, underscores, and consecutive hyphens with a single hyphen
    .replace(/^-+|-+$/g, '');   // Trim leading/trailing hyphens
}
