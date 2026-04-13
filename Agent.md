# Agent.md - Chattick Project Documentation

## 1. Project Overview

**Name**: Chattick
**Type**: Flutter Mobile Application
**Description**: A comprehensive messaging and calling application built with Flutter. It features real-time chat, audio/video calls, offline synchronization, subscription management, and a referral system.

## 2. Technology Stack

### Core

- **Framework**: Flutter
- **Language**: Dart
- **State Management**: `flutter_riverpod`
- **Dependency Injection**: Riverpod (implied)

### Backend & Services (Firebase)

- **Authentication**: `firebase_auth`
- **Database**:
  - `cloud_firestore`: Main data storage.
  - `firebase_database` (Realtime Database): Likely for signaling/presence or active call states.
- **Storage**: `firebase_storage`
- **Functions**: `cloud_functions`
- **Messaging**: `firebase_messaging` (FCM) for push notifications.
- **App Check**: `firebase_app_check` for security.
- **Analytics**: `firebase_analytics`

### Local Storage & Offline

- **Database**: `isar` (High-performance NoSQL database)
- **Key-Value**: `shared_preferences`, `flutter_secure_storage`
- **Cache**: `flutter_cache_manager`

### Media & Communication

- **Video/Audio Calls**: `agora_rtc_engine`
- **Call UI/Management**: `flutter_callkit_incoming` (CallKit/ConnectionService integration)
- **Audio Playback/Recording**: `flutter_sound`, `just_audio`
- **Video Player**: `video_player`, `chewie`
- **Image/File**: `image_picker`, `file_picker`, `flutter_pdfview`

### Payments & Monetization

- **In-App Purchases**: `purchases_flutter` (RevenueCat)
- **Stripe**: Custom integration (inferred from `stripe_connect_events.dart`)

### Utilities

- **Navigation**: Custom routing (`routes.dart`)
- **Localization**: `flutter_localizations`, `intl`
- **Background Tasks**: `workmanager`
- **Deep Linking**: `app_links`
- **UI Responsiveness**: `flutter_screenutil`
- **Permissions**: `permission_handler`

## 3. Architecture & Project Structure

The project follows a feature-based or domain-based structure mixed with Clean Architecture principles.

### Key Directories (`lib/`)

- **`app_data/`**: Contains the core business logic, services, and data layer.
  - `service/`: Implementation of various services (Analytics, Auth, Call, Database, FCM, Sync, etc.).
  - `providers/`: Riverpod providers.
  - `resources/`: Strings, constants, assets.
  - `routes/`: Navigation configuration.
- **`screens/`**: UI components organized by feature.
  - Contains a massive number of screens (~300), suggesting a complex UI flow.
  - Likely organized as `screens/<feature>/<page>.dart`.
- **`global_widgets/`**: Reusable UI components used across the app.
- **`core/`**: Core utilities, logging (`AppLogger`), and base classes.
- **`local_database/`**: Isar database setup and helpers (`LocalDatabaseHelper`).
- **`models/`**: Data models (likely using `freezed` and `json_serializable` based on `pubspec.yaml`).
- **`themes/`**: App theming and styling logic.
- **`l10n/`**: Localization files.

### Initialization Flow (`main.dart`)

The app has a sophisticated initialization process:

1. **Pre-flight Check**: Network status check.
2. **Parallel Init**: Logging, Environment (`.env`), Orientation.
3. **Sequential Init**: Firebase, Local Database (Isar).
4. **Service Init**:
    - Janitor services (cleanup).
    - Sync Initializer (Offline sync).
    - Message deletion services (Disappearing messages).
5. **Deferred Init**: Non-critical services (Analytics, RevenueCat, FCM, App Check) are initialized in a queue to speed up startup.
6. **Permissions**: Checks and requests notification permissions.

## 4. Key Features & Implementation Details

### Offline Sync

- The app emphasizes offline capabilities.
- **SyncInitializer**: Manages synchronization of contacts, groups, and messages.
- **OutboxProcessor**: Likely handles sending pending messages when online.
- **Docs**: See `OFFLINE_SYNC_README.md` (mentioned in `README.md`).

### Calling (Audio/Video)

- Uses **Agora RTC** for media transport.
- Uses **CallKit** (via `flutter_callkit_incoming`) for native calling UI experience.
- **CallCoordinator**: Manages call state, signaling, and UI transitions.
- **Background Handling**: `BgTaskMethodBridge` handles background tasks for calls and sync.

### Chat

- **Features**: Text, Media, Disappearing Messages, Seen/Unseen status.
- **Services**:
  - `DeleteSeenMessagesService`
  - `MessageDisappearingService`
  - `WipeMessagesAfterService`

### Analytics

- Custom `AnalyticsService` wrapper around Firebase Analytics.
- Tracks session quality, DAU (Daily Active Users), and lifecycle events.

### Revenue & Referrals

- **RevenueCat**: Manages subscriptions.
- **ReferralService**: Handles deep links and install referrers to attribute installs.

## 5. Development Guidelines

- **Environment Variables**: stored in `.env`.
- **Code Generation**: Uses `build_runner` for `freezed`, `json_serializable`, and `isar_generator`.
  - Run: `dart run build_runner build --delete-conflicting-outputs`
- **Logging**: Use `AppLogger` instead of `print`.
- **Localization**: Use `AppLocalizations.of(context)` for strings.
- **State Management**: Use `ConsumerWidget` / `ConsumerStatefulWidget` (Riverpod).

## 6. Important Files

- `lib/main.dart`: Entry point.
- `pubspec.yaml`: Dependencies.
- `lib/app_data/service/sync/sync_initializer.dart`: Core sync logic.
- `lib/app_data/service/call/core/call_coordinator.dart`: Call management.
- `lib/firebase_options.dart`: Firebase configuration.

## 7. Performance Optimizations (Recent)

### Startup Optimization

- **Isolates**: Heavy JSON parsing and object mapping for Contacts and Group Members are offloaded to background isolates using `compute`.
- **Batch Processing**: `ContactSyncService` and `GroupMemberSyncService` process data in batches to avoid blocking the UI thread.
- **Optimized Group Sync**: `GroupMemberSyncService` avoids double-fetching user data by using the initial query result directly.

### Call Initiation Optimization

- **Optimistic UI**: `CallCoordinator.initiateCall` returns immediately to allow instant UI transition to the dialing screen.
- **Background Checks**: Permission requests, subscription enforcement, and analytics tracking run in the background *after* the UI transition.
- **Graceful Failure**: If background checks fail (e.g., no permissions), the call is ended programmatically with `CallEvent.end` and an error is shown.
