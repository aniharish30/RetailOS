# RetailOS Deployment Runbook

Verified state on `develop`: backend tests 101/101, Flutter tests 29/29,
`flutter analyze` 0 errors/warnings, `flutter build web --release` succeeds,
Prisma schema valid, 3 migrations (init, auth/onboarding,
products/purchases/inventory).

## What is real vs mock (read before demoing)

Real (backed by the API + database): register, login, session restore,
onboarding (business + branch), AI Assistant (needs a valid `AI_API_KEY`),
purchase/inventory backend APIs with tenant isolation.

Still mock in the Flutter app (no backend module yet): Dashboard numbers,
POS, Products list, Customers, Reports. Do not present these as live data.

## 1. Database (Neon)

Use a Neon project in a region close to your users (Singapore for India).
Copy both connection strings from the Neon console:

- `DATABASE_URL` — pooled connection string (host contains `-pooler`)
- `DIRECT_URL` — direct connection string (used by migrations)

Apply migrations (creates/updates tables; safe to re-run):

```bash
cd retailOs/retailOs-backend
npm install
npx prisma migrate deploy
```

No seed is needed: the first user registers in the app and onboarding
creates the business and branch.

## 2. Backend environment

Create `retailOs/retailOs-backend/.env` (see `.env.example`). Required
for production:

| Variable | Value |
|---|---|
| `NODE_ENV` | `production` |
| `PORT` | provided by host, or `5000` |
| `DATABASE_URL` | Neon pooled URL |
| `DIRECT_URL` | Neon direct URL |
| `JWT_ACCESS_SECRET` | unique random string, **at least 32 chars** |
| `JWT_REFRESH_SECRET` | different unique random string, **at least 32 chars** |
| `CORS_ORIGIN` | your web app origin, e.g. `https://app.yourdomain.com` |
| `AI_API_KEY` | key for the provider in `AI_BASE_URL` (assistant disabled without it) |
| `AI_MODEL` | e.g. `gpt-4o-mini` (must exist on that provider) |
| `AI_BASE_URL` | e.g. `https://api.openai.com/v1` (must match the key's provider) |

The server **refuses to start** in production if either JWT secret is
missing, still the dev default, or under 32 characters. Generate secrets
with e.g. `node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"`.

Never commit `.env`. Never put secrets in the Flutter app.

## 3. Start the backend

```bash
cd retailOs/retailOs-backend
npm install
npm start
```

Verify: `GET http://<host>:<port>/api/health` returns OK, and the log
shows `Connected to Neon PostgreSQL database.`

## 4. Flutter app

Point the app at the deployed API at build time (no trailing slash):

```bash
# Web
flutter build web --release --dart-define=API_BASE_URL=https://api.yourdomain.com

# Android APK
flutter build apk --release --dart-define=API_BASE_URL=https://api.yourdomain.com
```

For a phone test against your PC on the same Wi-Fi, use the PC's LAN IP
instead: `--dart-define=API_BASE_URL=http://192.168.x.x:5000`, allow
Node.js through Windows Firewall on Private networks, and uninstall the
old app first so the new icon/name show.

Before a public Play Store release: serve the API over HTTPS and remove
`android:usesCleartextTraffic="true"` from
`android/app/src/main/AndroidManifest.xml`.

## 5. Smoke test after deploy

1. Register a new account, complete onboarding.
2. Sign out, sign in again (login should feel fast; bcrypt cost is 10).
3. Open the AI Assistant — header should show Online; ask "which
   products are low on stock?" (clean "could not load" or real data,
   never a technical error).
4. Confirm the app name shows **RetailOS** with the hp icon on the phone.

If the assistant returns 401 from the provider, the key does not match
`AI_BASE_URL`/`AI_MODEL` — check all three belong to the same provider,
then restart the backend to reload `.env`.
