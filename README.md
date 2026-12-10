# Rezeh Marketplace

Recovered Flutter project archive containing two related applications:

- `my_first_project/` — customer marketplace and delivery app.
- `rezeh_admin_app/` — administrative management app.

## Customer app features found in the source
Authentication screen, home and store browsing, product details, search, cart, checkout, payment verification, order history, profile, merchant panel, settlements, and admin screens.

## Admin app features found in the source
Order/delivery-group management, merchant management, rider management, approval workflows, and Firestore service methods.

## Important architecture warning
The customer app's `DataRepository` reads and writes a hard-coded Windows path:
`C:/Users/HP/AndroidStudioProjects/rezeh_shared_data.json`.
That path is not portable to Android devices or other computers. The admin app contains a Firestore service, but the two applications are not yet proven to share a complete, consistent cloud data model. This needs redesign before production.

## Recovery policy
Only source/configuration files should be committed. Generated build output, Gradle caches, Dart tool caches, local machine settings, and compiled binaries from the 359 MB archive are intentionally excluded. The original archive included substantial generated build/cache material.

## Build
Open each folder separately in Flutter tooling, run `flutter pub get`, then `flutter analyze` and device builds. Current SDK constraints and dependency versions should be verified against the installed Flutter SDK.

## Status
Original source archive located and audited. The repository still contains only a partial source recovery; see `RECOVERY_STATUS.md` and `ARCHITECTURE.md`. Not production-ready. Authentication, shared cloud synchronization, order splitting, payments, security rules, and real device testing remain unverified.
