# StudyMesh

An offline-first study group messenger built with Flutter, Provider, Firebase, Hive, and Nearby Connections.

## Features

- **Authentication:** Email/password sign up and login with profile storage in Cloud Firestore (`users/{uid}`).
- **Study Groups:** Create groups with 6-character invite codes (`inviteCodes/{code}`), join by code, view members, and leave groups.
- **Offline-First Chat:** Messages are persisted locally in Hive as `pending` first, sent via an abstract `MessageTransport`, and deduplicated by `clientId` (UUID v4).
- **Connectivity & Auto-Retry:** Live online/offline banner via `connectivity_plus` with automatic retry of `pending` and `failed` messages when connectivity returns.
- **Push Notifications:** FCM token registration and Cloud Function trigger on new group messages.
- **Offline P2P Mesh (Android):** `NearbyTransport` using `nearby_connections` with host-relayed messaging and cross-transport deduplication.

## Tech Stack

- **Framework:** Flutter (Dart, null-safe)
- **State Management:** Provider (`AuthProvider`, `GroupProvider`, `ChatProvider`)
- **Backend:** Firebase Auth, Cloud Firestore, Firebase Cloud Messaging, Cloud Functions (TypeScript)
- **Local Storage:** Hive (`hive_flutter`)
- **Networking / P2P:** `connectivity_plus`, `nearby_connections`, `permission_handler`
- **Utilities:** `uuid`, `intl`

## Architecture

```
+-------------------------------------------------------------+
|                        UI (screens/ & widgets/)             |
|  SplashScreen  HomeScreen  ChatScreen  GroupInfoScreen ...  |
+------------------------------+------------------------------+
                               | context.watch / read
                               v
+-------------------------------------------------------------+
|                     State (providers/)                      |
|     AuthProvider       GroupProvider       ChatProvider     |
+--------+---------------------+-------------------+----------+
         |                     |                   |
         v                     v                   v
+----------------+   +------------------+   +-----------------+
|  AuthService   |   |   GroupService   |   |  MessageCache   |
|  NotifService  |   |                  |   |     (Hive)      |
+--------+-------+   +---------+--------+   +-----------------+
         |                     |                   ^
         v                     v                   |
+----------------------------------------+         |
|          Cloud Firestore / FCM         |         |
+----------------------------------------+         |
                                                   |
         +-----------------------------------------+
         |
         v
+-------------------------------------------------------------+
|              MessageTransport (abstract)                    |
+------------------------------+------------------------------+
               |                               |
               v                               v
+-----------------------------+ +-----------------------------+
|     FirebaseTransport       | |      NearbyTransport        |
| (groups/{id}/messages)      | |  (Android Nearby P2P)       |
+-----------------------------+ +-----------------------------+
```

## Setup Steps

1. **Generate platform files & install dependencies:**
   ```bash
   flutter create . --project-name studymesh
   flutter pub get
   ```
2. **Configure Firebase:**
   - Create a Firebase project and enable **Authentication (Email/Password)** and **Cloud Firestore**.
   - Run:
     ```bash
     firebase login
     flutterfire configure
     ```
   - Deploy security rules:
     ```bash
     firebase deploy --only firestore:rules
     ```
3. **Run the app:**
   ```bash
   flutter run
   ```

## Building a Release APK

```bash
flutter build apk --release
```

Rename the output APK cleanly for distribution:
```bash
# Output location: build/app/outputs/flutter-apk/app-release.apk
mv build/app/outputs/flutter-apk/app-release.apk build/app/outputs/flutter-apk/StudyMesh-v1.0.0.apk
```

## Screenshots

| Splash & Auth | Study Groups | Offline-First Chat |
| --- | --- | --- |
| _Add screenshot_ | _Add screenshot_ | _Add screenshot_ |

## 10 Interview Questions & Short Answers

1. **Why put messaging behind an abstract `MessageTransport` interface?**
   It decouples `ChatProvider` and the UI from Firebase, letting us add `NearbyTransport` (P2P) or swap backends without changing state or UI code.
2. **How do you prevent duplicate messages when retrying or receiving from multiple transports?**
   Every message gets a client-generated UUID (`clientId`) before sending. `FirebaseTransport` uses `clientId` as the Firestore document ID, and `ChatProvider` deduplicates by `clientId`.
3. **How does offline-first sending work?**
   `ChatProvider` writes the message to Hive immediately with `status = pending`, notifies the UI, and then attempts `transport.send()`. On failure, it marks `failed`; on reconnect, it retries.
4. **Why keep all Firebase calls in `services/` instead of widgets?**
   Separation of concerns: widgets stay pure UI, providers manage state and business rules, and services are easy to mock in tests.
5. **How do Firestore security rules protect `groups` and `messages`?**
   Only authenticated users in `group.memberIds` can read the group or read/create messages, and `senderId` must match `request.auth.uid`.
6. **Why store `inviteCodes/{code}` as a separate collection?**
   It allows O(1) lookup by 6-character code without exposing or querying all `groups` documents.
7. **How does `GroupProvider` react when a user logs out or switches accounts?**
   `ChangeNotifierProxyProvider<AuthProvider, GroupProvider>` calls `bindUser(uid)`, which cancels the old Firestore stream and subscribes to the new user's groups.
8. **Why does `ChatProvider` load Hive before subscribing to the transport stream?**
   So cached messages render instantly on screen open even with zero internet connectivity.
9. **What triggers automatic retry of failed/pending messages?**
   `ConnectivityService` streams `connectivity_plus` state transitions; when transitioning from offline to online, `ChatProvider` runs `retryAllPendingAndFailed()`.
10. **What are the billing requirements for FCM Cloud Functions?**
    Deploying Cloud Functions requires Firebase's **Blaze (pay-as-you-go)** plan, though it has a generous free tier. Without Blaze, clients still work offline/online via Firestore listeners without push notifications.
