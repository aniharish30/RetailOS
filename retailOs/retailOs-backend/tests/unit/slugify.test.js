import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { slugify } from '../../src/utils/slugify.js';

describe('Slugify Utility', () => {
  it('should convert a simple string to lowercase slug', () => {
    assert.strictEqual(slugify('My Store'), 'my-store');
  });

  it('should handle multiple spaces and special characters', () => {
    assert.strictEqual(slugify('  Hello   World!!! '), 'hello-world');
  });

  it('should strip leading and trailing hyphens', () => {
    assert.strictEqual(slugify('---leading-trailing---'), 'leading-trailing');
  });

  it('should handle mixed case with numbers', () => {
    assert.strictEqual(slugify('Store 24x7 Express'), 'store-24x7-express');
  });

  it('should handle unicode-ish punctuation by removing it', () => {
    assert.strictEqual(slugify("Harish's Mart (Branch #1)"), 'harishs-mart-branch-1');
  });

  it('should return empty string for null or undefined', () => {
    assert.strictEqual(slugify(null), '');
    assert.strictEqual(slugify(undefined), '');
    assert.strictEqual(slugify(''), '');
  });

  it('should collapse underscores into hyphens', () => {
    assert.strictEqual(slugify('super_market_2024'), 'super-market-2024');
  });
});
