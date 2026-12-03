import bcrypt from 'bcryptjs';

// Cost 10 is the widely used production standard and keeps logins
// responsive: with bcryptjs (pure JS) a cost-12 compare takes ~500 ms,
// cost 10 ~125 ms. Existing hashes keep verifying — bcrypt stores the
// cost inside each hash, so this only affects newly created hashes.
const SALT_ROUNDS = 10;

/**
 * Hashes a plaintext password securely using bcrypt.
 * 
 * @param {string} password 
 * @returns {Promise<string>}
 */
export async function hashPassword(password) {
  return bcrypt.hash(password, SALT_ROUNDS);
}

/**
 * Compares a plaintext password against a stored bcrypt hash.
 * 
 * @param {string} password 
 * @param {string} hash 
 * @returns {Promise<boolean>}
 */
export async function comparePassword(password, hash) {
  if (!password || !hash) return false;
  return bcrypt.compare(password, hash);
}
