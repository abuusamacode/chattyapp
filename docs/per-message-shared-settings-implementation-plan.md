# Per-message Shared Settings — Implementation Plan

Date: 2025-10-22

This document records the PRD summary, repository-specific findings, and a concrete implementation plan to attach a snapshot of shared settings to every message (individual and group) at send time.

## Summary

- Goal: Persist the active chat "shared settings" as a per-message snapshot when a message is created. Use that snapshot for all message-level authorizations and rendering, so changing chat-level settings doesn't affect old messages.
- Migration rule (requested): If a message lacks `sharedSettings`, treat all boolean flags as `false` and `wipeMessagesAfter` as `"never"`.

## PRD short summary

See the full PRD previously saved; key points repeated briefly:

- Add `sharedSettings` and `sharedSettingsVersion` to the message model and to the message payload written to the server.
- Capture snapshot at local message creation time (not at upload time) and persist it in Isar and the outbox payload.
- Use message.snapshot for validation (copy/forward/export/screenshot) and rendering.
- Migration: local migration sets missing snapshots to all-false; do not push migrated snapshots to server by default.

## Files discovered (where changes are required)

- Message model (remote DTO): `lib/screens/dashboard/chats/chat/model/message_model.dart`
- Local Isar message model: `lib/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart` (class `LocalMessageModel`)
- Local chat service (creation & sync): `lib/screens/dashboard/chats/chat/local_database/service/local_chat_service.dart`
- Send flow (message payloads): `lib/screens/dashboard/chats/chat/service/chat_service.dart`
- Outbox enqueue: `lib/app_data/repository/messages_repository.dart` (calls accept firebasePayload)
- Shared settings model: `lib/app_data/model/chat_room_custom_variable.dart` (class `SharedChatSettingsModel`)
- Validation: `lib/screens/dashboard/chats/chat/service/share_settings_validator.dart`
- Message UI consumers: `lib/screens/dashboard/chats/chat/widgets/chat_bubbles/received_message_bubble.dart` and `.../send_message_bubble.dart`
- Group chat equivalents: `lib/screens/drawer/manage_groups/service/group_chat_service.dart` and group models

## Concrete per-file implementation plan

1) `message_model.dart`

- Add fields:
  - `final SharedChatSettingsModel? sharedSettings;`
  - `final int? sharedSettingsVersion;`
- Parse `sharedSettings` in `fromJson(...)` using `SharedChatSettingsModel.fromJson(...)` when present.

2) `local_chat_room_model.dart` (Isar model)

- Add embedded `LocalSharedChatSettings? sharedChatSettings` to `LocalMessageModel` (Isar embedded class `LocalSharedChatSettings` already exists).
- Update `LocalMessageModel.fromRemote` to map `MessageModel.sharedSettings` -> `LocalSharedChatSettings.fromModel(...)`.
- Update `LocalMessageModel.toRemote()`/`toRemote()` mapping to include `sharedSettings` when converting to `MessageModel`.
- Add defaults in constructor: `isPinned` and `isStarred` already present — add `sharedChatSettings` default to `null` and preserve backward compatibility.

3) `local_chat_service.dart`

- In `sendLocalMessage(...)` set the new message object's `sharedChatSettings` immediately at creation time:
  - If local chat room exists, use `chatRoom.sharedChatSettings`, otherwise use `defaultChatRoomSettings.sharedChatSettings`.
- In `syncChatRoomFromFirebase(...)`, when parsing incoming messages `MessageModel.fromJson(...)`, the `sharedSettings` field will be parsed; ensure `LocalMessageModel.fromRemote` picks it up.

4) `chat_service.dart`

- For every `firebase` message payload created (maps named `messageData`, `firebaseMessage`, etc.), add fields:
  - `"sharedSettings": defaultChatRoomSettings.sharedChatSettings.toJson(),`
  - `"sharedSettingsVersion": 1,`
- Ensure `enqueueMessageOutbox(...)` is called with `firebasePayload` containing the snapshot so the outbox stores it.

5) `messages_repository.dart`

- No essential change required; ensure callers include `sharedSettings` in `firebasePayload`. Optionally include `sharedSettings` in `preChangeSnapshotJson` for debugging.

6) UI: `received_message_bubble.dart` / `send_message_bubble.dart`

- Prefer passing `message.sharedSettings` to widget constructors when available. If `sharedSettings` missing, fall back to chat-level `sharedChatSettings` (but migration will write snapshots to local messages).
- Update copy/forward handlers to validate against message snapshot when present (use new helper in validator) to avoid remote DB read.

7) `share_settings_validator.dart`

- Add helper functions to validate against a given `SharedChatSettingsModel` snapshot synchronously (e.g., `isActionAllowedBySnapshot(...)`, `validateSnapshotAndPerform(...)`) to use from UI when message-level snapshot is present.

8) Migration: add new migration file under `lib/local_database/migrations/migrate_messages_add_shared_settings.dart`

- Logic:
  - Query all `LocalMessageModel` entries where `sharedChatSettings` is null.
  - For each, set `sharedChatSettings` to `LocalSharedChatSettings.fromModel(SharedChatSettingsModel(...))` with the following rule (per your request):
    - `wipeMessagesAfter: 'never'`
    - All booleans: `screenshots`, `messageCopy`, `messageForward`, `messageSharing`, `messageExport`, `messageDeliveryStatus`, `savedMediaToGallery`, `coverMessages`, `clearMessageOffscreen` => `false`.
  - Batch updates in transactions (e.g., 500–1000 records) and track progress in a preferences key `migration_messages_shared_settings_v1_done` to avoid re-running.
- Do not automatically push these migrated snapshots to the server (avoids wide writes). New outgoing messages will continue to include the snapshot.

9) Cloud Functions (`functions/src/...`) — optional

- If server-side functions create messages, add `sharedSettings` there if the server can determine the snapshot. If not, server-side writes should omit the field and client-side migration/fallback handles missing snapshots.

## Message payload example

When writing a message to RTDB/Firestore, include:

```
"sharedSettings": {
  "wipeMessagesAfter": "never",
  "screenshots": false,
  "messageCopy": false,
  ...
},
"sharedSettingsVersion": 1
```

## Tests to add

- Unit:
  - `MessageModel.fromJson` parses `sharedSettings` correctly.
  - `LocalMessageModel.fromRemote` and `toRemote` map `sharedSettings` correctly.
  - Validator helper `isActionAllowedBySnapshot` works for each action.
- Integration:
  - Send message -> local message stores snapshot and outbox payload includes it.
  - Change chat-level settings, send another message -> snapshots differ and behaviors differ accordingly.
  - Migration test: create messages without snapshot, run migrator, verify snapshots set to all-false.

## Rollout & Monitoring

- Release in internal beta; monitor logs for migration errors and messages without snapshot.
- Add optional analytics event `message_sent_with_sharedSettings` for first rollout to measure adoption.

## Next steps / options

- Option A: I implement the code changes and a draft PR (includes model changes, send-flow updates, migration runner, and tests). Note: you'll need to run `flutter pub run build_runner build --delete-conflicting-outputs` locally to regenerate Isar `.g.dart` files after changes.
- Option B: I produce exact patch diffs for each file so you can apply, run codegen, and test locally.
- Option C: Implement incrementally: (1) MessageModel and send-flow payloads + tests, then (2) Isar model + migration + UI wiring.

---

(Record saved to project memory as `per-message-shared-settings-implementation-plan.md`.)
