# REZEH source recovery status

This repository is a recovery of the original Flutter project archive. The recovered files are not yet a verified, runnable release.

## Recovered in this pass

- Customer app entry point and product/store/cart models (recovered earlier)
- Customer authentication screen
- Customer bottom navigation
- Customer home/marketplace screen
- Customer cart provider
- Customer data repository
- Admin database service (recovered earlier)
- Original customer and admin dependency manifests

## Verified blockers in the archived source

1. **Device-to-device data sharing is not implemented.** Both customer and admin source files refer to the same hard-coded Windows path:
   `C:/Users/HP/AndroidStudioProjects/rezeh_shared_data.json`.
   That path cannot provide shared storage between Android phones or separate installations.
2. **Authentication is only a demo.** The customer sign-in screen accepts any non-empty email and password after a delay. It does not authenticate a real user.
3. **Order submission is local-file based.** The customer API service contains commented-out Firebase calls and returns success from a placeholder method.
4. **Admin Firestore integration is incomplete.** The archived admin database service imports Cloud Firestore, but the original admin dependency manifest does not declare the package. The admin main app itself still uses the legacy Windows JSON file approach.
5. **No production configuration is included.** Firebase platform configuration, verified security rules, production credentials, payment gateway configuration, and live delivery integrations were not found in the recovered source examined so far.

## Not yet recovered

The archive also contains additional customer screens, widgets, services, tests, and native platform files, plus the full admin application entry point and platform files. These must be added before a complete source-tree or build verification can be claimed.

## Safety

Do not add Firebase service-account keys, private API tokens, signing keys, passwords, or other secrets to this public repository. Public repository contents can be viewed and downloaded by anyone.

## Verification status

- Source archive inspected: yes
- All original source files uploaded: no
- Flutter dependency resolution: not verified
- Android debug build: not verified
- Real authentication and cloud sync: not implemented/verified
- Production readiness: no
