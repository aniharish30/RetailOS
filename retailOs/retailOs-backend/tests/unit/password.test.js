import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { hashPassword, comparePassword } from '../../src/utils/password.js';

describe('Password Utilities', () => {
  it('should hash a password and not return the plaintext', async () => {
    const plain = 'MySecurePass123!';
    const hash = await hashPassword(plain);

    assert.ok(typeof hash === 'string', 'Hash must be a string');
    assert.ok(hash.length > 0, 'Hash must not be empty');
    assert.notStrictEqual(hash, plain, 'Hash must differ from plaintext');
  });

  it('should produce different hashes for the same password (bcrypt salting)', async () => {
    const plain = 'SamePassword789!';
    const hash1 = await hashPassword(plain);
    const hash2 = await hashPassword(plain);

    assert.notStrictEqual(hash1, hash2, 'Two hashes of the same password must differ due to salt');
  });

  it('should verify a correct password against its hash', async () => {
    const plain = 'CorrectPassword!';
    const hash = await hashPassword(plain);

    const result = await comparePassword(plain, hash);
    assert.strictEqual(result, true, 'Correct password must verify against its hash');
  });

  it('should reject an incorrect password against a hash', async () => {
    const plain = 'CorrectPassword!';
    const hash = await hashPassword(plain);

    const result = await comparePassword('WrongPassword!', hash);
    assert.strictEqual(result, false, 'Wrong password must not verify');
  });

  it('should return false when password or hash is empty/null', async () => {
    assert.strictEqual(await comparePassword('', 'somehash'), false);
    assert.strictEqual(await comparePassword('password', ''), false);
    assert.strictEqual(await comparePassword(null, 'hash'), false);
    assert.strictEqual(await comparePassword('password', null), false);
  });
});
