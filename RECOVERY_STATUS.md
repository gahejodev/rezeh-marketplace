# REZEH source recovery and verification status

## Original archive recovered
- Located the original `Rezeh.zip` in the user's Library (359,760,488 bytes).
- Archive contains 1,384 entries and approximately 1.28 GB uncompressed, largely generated Flutter build/cache/plugin material.
- Filtered source/configuration audit found 194 non-generated candidate files (~754 KB).
- The customer Flutter project contains the full source for its screens, widgets, models and services.
- The admin Flutter project contains its full `main.dart` and Firestore service source.
- The current GitHub repository still has only a partial recovery. The archive has been inspected and extracted locally; the remaining original Dart files have not yet all been committed to this repository.

## Verified source blockers
1. Customer and admin code both use the non-portable hard-coded Windows path `C:/Users/HP/AndroidStudioProjects/rezeh_shared_data.json`.
2. Customer authentication is a demo: any non-empty email/password proceeds after a delay.
3. Customer order API is a stub. `placeRealOrder` returns `true` without writing to Firestore; SMS OTP and live menu methods are also placeholders.
4. Admin's Firestore service imports `cloud_firestore`, but the admin dependency manifest does not declare it; the admin UI's main data manager still reads/writes the Windows JSON path.
5. The archived admin UI hard-codes a 15% platform commission. The Merchant Portal preview uses an illustrative 8%. Neither rate is an approved production configuration; remove hard-coded rates and configure a server-side merchant agreement.
6. No Rezeh Firebase project ID, Firebase app configuration, verified security rules, payment provider credentials, or live settlement integration was found in the archive or prior project context.

## Required recovery and completion work
- Restore the remaining original customer screens/widgets and admin app source without build caches or machine-specific files.
- Reconcile package dependencies and native Android project configuration.
- Replace the Windows file bridge with one shared cloud backend used by customer app, admin app and merchant portal.
- Implement real authentication, role-based access, merchant ownership and backend-enforced order transitions.
- Implement server-side multi-shop order splitting, substitutions requiring customer approval, refunds/adjustments and inventory reservation.
- Implement a verified ledger and weekly merchant settlement process.
- Add emulator, rules, unit, integration and Android device tests before release.

## Business rules to preserve
See `ARCHITECTURE.md`. Merchants manage stock, preparation, packaging, riders and delivery. Multi-shop carts become separate merchant orders. Merchant responses are accept all, accept with changes (customer approval required), or reject. No separate Rezeh rider portal in the initial product. Rezeh's platform service/delivery fees, delivery margin, commission and subscriptions must be calculated by trusted backend logic; exact commission rates must be configured per merchant agreement.

## Current verification
- Original archive located and source inspected: yes
- Full original source restored to GitHub: no
- Flutter dependency resolution/build: not verified
- Customer/admin cloud sync: not implemented
- Production authentication/security/payment/settlements: not implemented
- Production readiness: no

## Follow-up audit — 24 December 2026
- Re-confirmed that the original `Rezeh.zip` archive is present in the user's Library (359,760,488 bytes). The archive contains 1,384 entries; only original Dart source/test files are candidates for restoration. Generated build output, caches and platform plugin symlinks must stay excluded.
- Compared the archive with the current GitHub tree. Nineteen original Dart files are absent from the repository: 17 under the customer project and 2 under the admin project. The customer app's reachable import graph is incomplete, so the checked-in customer app is not currently a self-contained build.
- Hardened the checked-in customer auth screen: arbitrary non-empty email/password values no longer navigate into the app as if authentication succeeded. Guest/demo browsing remains available through the explicit “Skip for now” action.
- The hard-coded Windows JSON bridge and demo order flow remain unresolved. Do not represent checkout as a real order until a shared backend and trusted order API are implemented.
- No Firebase project ID, Auth setup, Firestore rules, payment sandbox or payout provider was inferred or fabricated.


## Checkout safety correction — 24 December 2026
- Replaced the customer repository's local Windows-file order writer with a fail-closed checkout method. Empty carts are rejected; non-empty checkout now raises an explicit unsupported-backend error rather than writing a pretend local order or swallowing storage failures.
- This prevents the repository service from claiming an order was placed when no shared backend exists. The restored checkout UI still needs review to ensure it catches and displays this error without clearing the cart or showing a success screen.
- This is a safety stop, not a completed checkout implementation. Configure and test a shared authenticated backend before enabling real orders.

- Follow-up inspection of the original archived checkout screens found that `cart_screen.dart` awaits `placeOrder` and then clears the cart/navigates to success without a catch; `payment_verification_screen.dart` also schedules the same flow without a catch. The fail-closed service now prevents false success and the await stops before cart clearing, but the current archived UI will surface an unhandled async error instead of a polished checkout message. These two screens are still absent from the checked-in repository and must be restored/updated before the customer app can be considered buildable or checkout UX acceptable.
