import app from '../src/app.js';
import { disconnectPrisma, prisma } from '../src/config/prisma.js';

async function runAuthSuite() {
  console.log('🧪 Starting RetailOS Authentication & Onboarding Test Suite...\n');

  const server = app.listen(0);
  const port = server.address().port;
  const baseUrl = `http://localhost:${port}/api/v1`;

  let passed = 0;
  let failed = 0;

  function assert(condition, message) {
    if (condition) {
      console.log(`  ✅ PASS: ${message}`);
      passed++;
    } else {
      console.error(`  ❌ FAIL: ${message}`);
      failed++;
    }
  }

  // Unique test identifiers to clean up afterward
  const uniqueTag = Date.now().toString(36);
  const testEmail = `retailos_test_${uniqueTag}@example.com`;
  const testPassword = 'StrongPassword123!';
  const testName = 'Test Merchant User';

  let testUserId = null;
  let accessToken = null;
  let refreshToken = null;
  let createdBusinessId = null;

  try {
    // -------------------------------------------------------------
    // 1. User Registration
    // -------------------------------------------------------------
    console.log('1. Testing User Registration (POST /auth/register)...');

    // Validation: Empty email
    const emptyRes = await fetch(`${baseUrl}/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: '', password: testPassword, name: testName }),
    });
    assert(emptyRes.status === 400, 'Registration rejects empty email with 400');

    // Validation: Short password (<8 chars)
    const shortPassRes = await fetch(`${baseUrl}/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: testEmail, password: 'short', name: testName }),
    });
    assert(shortPassRes.status === 400, 'Registration rejects password < 8 chars with 400');

    // Successful Registration
    const regRes = await fetch(`${baseUrl}/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: testEmail, password: testPassword, name: testName, phone: '+919999900000' }),
    });
    const regData = await regRes.json();
    assert(regRes.status === 201, 'Registration succeeds with 201 Created');
    assert(regData.success === true, 'Success flag is true');
    assert(regData.data.user.email === testEmail.toLowerCase(), 'Returned user email matches');
    assert(typeof regData.data.tokens.accessToken === 'string', 'Received access token');
    assert(typeof regData.data.tokens.refreshToken === 'string', 'Received refresh token');
    assert(regData.data.user.passwordHash === undefined, 'Password hash is NEVER exposed');

    testUserId = regData.data.user.id;
    accessToken = regData.data.tokens.accessToken;
    refreshToken = regData.data.tokens.refreshToken;

    // Duplicate Registration Conflict
    const dupRes = await fetch(`${baseUrl}/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: testEmail, password: testPassword, name: testName }),
    });
    assert(dupRes.status === 409, 'Duplicate registration returns 409 Conflict');

    // -------------------------------------------------------------
    // 2. User Login
    // -------------------------------------------------------------
    console.log('\n2. Testing User Login (POST /auth/login)...');

    // Wrong password
    const wrongPassRes = await fetch(`${baseUrl}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: testEmail, password: 'IncorrectPassword' }),
    });
    assert(wrongPassRes.status === 401, 'Login with wrong password returns 401');

    // Non-existent email
    const nonExistentRes = await fetch(`${baseUrl}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: 'nonexistent@retailos.in', password: testPassword }),
    });
    assert(nonExistentRes.status === 401, 'Login with unknown email returns 401');

    // Successful Login
    const loginRes = await fetch(`${baseUrl}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: testEmail, password: testPassword }),
    });
    const loginData = await loginRes.json();
    assert(loginRes.status === 200, 'Valid login returns 200 OK');
    assert(loginData.data.user.id === testUserId, 'Login user ID matches registered ID');
    assert(typeof loginData.data.tokens.accessToken === 'string', 'Login returns fresh access token');
    assert(loginData.data.user.passwordHash === undefined, 'Login response never exposes password hash');

    // Update tokens with login tokens
    accessToken = loginData.data.tokens.accessToken;
    refreshToken = loginData.data.tokens.refreshToken;

    // -------------------------------------------------------------
    // 3. Authenticated Profile (GET /auth/me)
    // -------------------------------------------------------------
    console.log('\n3. Testing GET /auth/me (Protected Route)...');

    // Request without token
    const noTokenRes = await fetch(`${baseUrl}/auth/me`);
    assert(noTokenRes.status === 401, 'Request without token returns 401 Unauthorized');

    // Request with forged/invalid token
    const badTokenRes = await fetch(`${baseUrl}/auth/me`, {
      headers: { Authorization: 'Bearer forged.token.here' },
    });
    assert(badTokenRes.status === 401, 'Request with forged token returns 401');

    // Valid authenticated request
    const meRes = await fetch(`${baseUrl}/auth/me`, {
      headers: { Authorization: `Bearer ${accessToken}` },
    });
    const meData = await meRes.json();
    assert(meRes.status === 200, 'Request with valid Bearer token returns 200 OK');
    assert(meData.data.id === testUserId, 'Profile ID matches authenticated user');
    assert(Array.isArray(meData.data.memberships), 'Profile includes memberships array');

    // -------------------------------------------------------------
    // 4. Token Rotation (POST /auth/refresh)
    // -------------------------------------------------------------
    console.log('\n4. Testing Token Refresh & Rotation (POST /auth/refresh)...');

    const refreshRes = await fetch(`${baseUrl}/auth/refresh`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ refreshToken }),
    });
    const refreshData = await refreshRes.json();
    assert(refreshRes.status === 200, 'Token refresh returns 200 OK');
    assert(typeof refreshData.data.accessToken === 'string', 'Returned new access token');
    assert(typeof refreshData.data.refreshToken === 'string', 'Returned rotated refresh token');

    const newAccessToken = refreshData.data.accessToken;
    const newRefreshToken = refreshData.data.refreshToken;

    // Test Token Reuse Detection: attempting to use the old consumed refresh token must fail!
    const reuseRes = await fetch(`${baseUrl}/auth/refresh`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ refreshToken }),
    });
    assert(reuseRes.status === 401, 'Re-using consumed refresh token fails with 401 (Re-use detected)');

    // -------------------------------------------------------------
    // 5. Business Onboarding (Single Atomic Transaction)
    // -------------------------------------------------------------
    console.log('\n5. Testing Business Onboarding (POST /onboarding/business)...');

    const businessName = `Test Market ${uniqueTag}`;
    const onboardRes = await fetch(`${baseUrl}/onboarding/business`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${newAccessToken}`,
      },
      body: JSON.stringify({
        name: businessName,
        category: 'Supermarket',
        branchName: 'Downtown Flagship',
        branchLocation: '12th Cross, Indiranagar',
        branchPhone: '+918012345678',
        currency: 'INR',
      }),
    });
    const onboardData = await onboardRes.json();
    assert(onboardRes.status === 201, 'Onboarding returns 201 Created');
    assert(onboardData.data.business.name === businessName, 'Business name matches');
    assert(onboardData.data.membership.role === 'OWNER', 'User is assigned OWNER role');
    assert(onboardData.data.branch.name === 'Downtown Flagship', 'Default branch created');

    createdBusinessId = onboardData.data.business.id;

    // Verify GET /auth/me now shows the new business membership and branch
    const meAfterOnboardRes = await fetch(`${baseUrl}/auth/me`, {
      headers: { Authorization: `Bearer ${newAccessToken}` },
    });
    const meAfterOnboardData = await meAfterOnboardRes.json();
    assert(meAfterOnboardData.data.memberships.length >= 1, 'Memberships array populated after onboarding');
    const ownerMembership = meAfterOnboardData.data.memberships.find(m => m.business.id === createdBusinessId);
    assert(ownerMembership !== undefined, 'Business found in user memberships');
    assert(ownerMembership?.role === 'OWNER', 'Membership role confirmed as OWNER');
    assert(ownerMembership?.business.branches.length === 1, 'Default branch linked to business');

    // -------------------------------------------------------------
    // 6. Logout (POST /auth/logout)
    // -------------------------------------------------------------
    console.log('\n6. Testing Logout (POST /auth/logout)...');

    const logoutRes = await fetch(`${baseUrl}/auth/logout`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${newAccessToken}`,
      },
      body: JSON.stringify({ refreshToken: newRefreshToken }),
    });
    assert(logoutRes.status === 200, 'Logout returns 200 OK');

    // Attempting refresh after logout should fail
    const refreshAfterLogout = await fetch(`${baseUrl}/auth/refresh`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ refreshToken: newRefreshToken }),
    });
    assert(refreshAfterLogout.status === 401, 'Refresh token is rejected after logout');

  } catch (error) {
    console.error('Test execution exception:', error);
    failed++;
  } finally {
    // -------------------------------------------------------------
    // Cleanup: Strictly satisfy "Do not insert fake production business records"
    // -------------------------------------------------------------
    console.log('\n🧹 Cleaning up test records from database...');
    try {
      if (createdBusinessId) {
        await prisma.business.delete({ where: { id: createdBusinessId } });
        console.log('  Cleaned up test Business (and cascaded Memberships & Branches).');
      }
      if (testUserId) {
        await prisma.user.delete({ where: { id: testUserId } });
        console.log('  Cleaned up test User (and cascaded Refresh Tokens).');
      }
    } catch (cleanupErr) {
      console.warn('  Cleanup note:', cleanupErr.message);
    }

    server.close();
    await disconnectPrisma();
  }

  console.log(`\n========================================`);
  console.log(`Results: ${passed} Passed, ${failed} Failed`);
  console.log(`========================================\n`);

  process.exit(failed > 0 ? 1 : 0);
}

runAuthSuite();
