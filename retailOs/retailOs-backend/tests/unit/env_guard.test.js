import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const backendDir = path.dirname(path.dirname(path.dirname(fileURLToPath(import.meta.url))));

function loadEnv(extraEnv) {
  return execFileSync(
    process.execPath,
    ['-e', "import('./src/config/env.js').then(() => console.log('loaded'))"],
    { cwd: backendDir, env: { ...process.env, ...extraEnv }, encoding: 'utf8' }
  );
}

test('production refuses dev JWT secrets', () => {
  assert.throws(
    () => loadEnv({ NODE_ENV: 'production', JWT_ACCESS_SECRET: '', JWT_REFRESH_SECRET: '' }),
    /JWT_ACCESS_SECRET/
  );
});

test('production loads with strong unique JWT secrets', () => {
  const out = loadEnv({
    NODE_ENV: 'production',
    JWT_ACCESS_SECRET: 'a'.repeat(40),
    JWT_REFRESH_SECRET: 'b'.repeat(40),
    CORS_ORIGIN: 'https://example.com',
  });
  assert.match(out, /loaded/);
});

test('development still loads with dev defaults', () => {
  const out = loadEnv({ NODE_ENV: 'development', JWT_ACCESS_SECRET: '', JWT_REFRESH_SECRET: '' });
  assert.match(out, /loaded/);
});
