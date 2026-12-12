# Evently quick handoff

## Changes in this pass
- Removed hardcoded Hossam/John profile names from app UI; home and profile now read Firebase Auth display name/email.
- Registration now saves the entered display name and signs out after successful account creation so the user can sign in normally.
- Splash now routes authenticated users to the app and unauthenticated users to sign-in.
- Added logout.
- Implemented Firebase password-reset email flow.
- Added event time selection (stored in the existing eventDate timestamp) and optional event location field.
- Added required title/description validation and controller disposal on the edited screens.
- Implemented favorites search by event title/category.
- Added Firestore security rules scoped to the authenticated owner and composite indexes for the app's user-scoped queries.

## Required before demo
1. In Firebase Console, open Firestore Database > Rules and publish the contents of `firestore.rules` (or deploy using Firebase CLI).
2. Deploy indexes from `firestore.indexes.json`; composite indexes may take a few minutes to build.
3. Run `flutter pub get`, `flutter analyze`, and `flutter run` on the target Android device.
4. Test register, sign in, reset password, create event, favorite/unfavorite, search favorites, logout, and sign in again.

## Known limitations not completed in this pass
- The Map tab is still a placeholder; a real map requires a maps SDK/API key and event coordinates (the current event form stores a plain-text location only).
- Google sign-in button remains a UI-only action; it requires OAuth configuration and a Google sign-in integration.
- iOS Firebase options still refer to the older Firebase project. Android config is set to `evently-d93a0` / `com.habiba.evently`.
- Existing Firestore event documents created before `userId` ownership was added may not appear under the new user-scoped rules/queries; migrate or remove test data as appropriate.
- Flutter SDK was not available in the editing environment, so `flutter analyze` and runtime tests could not be run here.
