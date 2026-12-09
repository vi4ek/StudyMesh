# StudyMesh Project Memory

## Overview
- **App:** StudyMesh (offline-first study group messenger)
- **Repo:** https://github.com/vi4ek/StudyMesh.git
- **Workspace:** `c:\VIVEK\Projects\Flutter\studymesh`

## Architecture & Rules
- **Stack:** Flutter (`3.50.2`), Dart (`3.14.2`), Provider, Firebase Auth, Cloud Firestore, Firebase Messaging, Hive (`hive_flutter`), `connectivity_plus`, `uuid`, `intl`, `nearby_connections`, `permission_handler`.
- **Separation of concerns:** No Firebase calls inside `screens/` or `widgets/`—all backend/device logic lives in `services/` and `data/`, state in `providers/`.
- **Offline-first & deduplication:** Messages are saved to Hive (`lib/data/message_cache.dart`) as `pending` first with a UUID v4 `clientId`, sent via the abstract `MessageTransport` (`FirebaseTransport` and/or `NearbyTransport`), and deduplicated by `clientId` in `ChatProvider`.

## Local Environment (`C:\`)
*(Note: `G:\` is Google Drive, so all SDKs/caches were installed on `C:\`.)*
- **Flutter SDK:** `C:\src\flutter`
- **Java (JDK 17):** `C:\Java\jdk-17` (`JAVA_HOME`)
- **Android SDK:** `C:\Android\Sdk` (`ANDROID_HOME`, SDK 36.0.0, `platform-tools`, `build-tools;36.0.0`, `build-tools;28.0.3`)
- **Caches:** `PUB_CACHE=C:\.pub-cache`, `GRADLE_USER_HOME=C:\.gradle`
- **CLIs:** `firebase.cmd` (npm `firebase-tools`) and `flutterfire` (`1.5.0`)

## Completed Phases (Git History)
1. **Phase 1 (`ab69e73`):** Project setup, Firebase & Hive init, theme, routes, splash screen.
2. **Phase 2 (`cb41dd7`):** Email/password auth (`AppUser`, `AuthService`, `AuthProvider`, `Validators`, login/signup/splash screens).
3. **Phase 3 (`61c1534`):** Groups, 6-char `inviteCodes`, `GroupService`, `GroupProvider`, `GroupTile`, group screens, `firestore.rules`.
4. **Phase 4 (`0094396`):** Offline-first chat, `MessageTransport`, `FirebaseTransport`, Hive `MessageCache`, `ChatProvider`, chat UI, `messages` security rules.
5. **Phase 5 (`f46cea8`):** `ConnectivityService`, `ConnectionBanner`, auto-retry of pending/failed messages on reconnect.
6. **Phase 6 (`4486a9a`):** `NotificationService` (FCM) and TypeScript Cloud Function (`functions/src/index.ts`).
7. **Phase 7 (`83904c0`):** Navigation fix, cleanup, `README.md` with architecture, APK build steps, and 10 interview Q&As.
8. **Phase 8 (`cd9f9c1`):** `NearbyTransport` (Android P2P host/client), dual-transport `clientId` dedup, Android permissions, `PermissionsScreen`.
9. **Setup (`0821a76`):** Platform runners (`flutter create`), `nearby_transport.dart` import fix, `test/widget_test.dart` (`flutter analyze` 0 errors, `flutter test` passing).

## Remaining Interactive Steps
```powershell
firebase.cmd login
flutterfire configure
firebase.cmd deploy --only firestore:rules
flutter run
```
