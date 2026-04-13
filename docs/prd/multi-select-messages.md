# PRD: Multi-message selection for copy / forward / shared-actions

Status: Draft
Author: GitHub Copilot (working with repo context)
Date: 2025-10-24

## Summary

Currently the app allows long-pressing a single message to perform actions such as Copy, Forward, Delete, and apply message-shared settings (visibility, screenshot protection, per-message options). We want to allow users to select multiple messages (multi-select) and perform the same actions on the selection. The message-specific shared settings must remain authoritative per message; when multiple messages are selected and their per-message shared settings differ, the UI should only present actions/settings that are commonly available to all selected messages. Users should be able to copy or forward multiple messages in a single operation.

Goals

- Enable multi-message selection (tap-to-select + toolbar actions) in chat threads and message lists while preserving message-specific shared settings.
- Actions supported: Copy, Forward, Delete, Save (attachments), Share, and any other message-level actions already available for single selection.
- If selected messages have different per-message shared settings, only present the intersection (common) of allowed actions and settings to the user.
- Keep backward compatibility: single-message long-press behavior must remain unchanged.
- Ensure efficient performance for large selections and robust error handling for mixed-type messages (text, media, ephemeral, protected).

Out of scope

- Bulk editing of per-message shared settings (e.g., applying a different screenshot-protection level to multiple messages). This PRD only covers showing and enforcing existing per-message snapshots and presenting the common subset when multiple messages are selected.

## UX / Interaction

User flows

1. Enter selection

   - Long-press on a message still opens the single-message action sheet as today.
   - Add a new "Select" action in single-message action sheet to enter multi-select mode, or allow tapping a small selection checkbox icon in message UI to toggle selection mode.
   - Tapping other messages toggles their selection; a top-bar selection toolbar appears with count and action buttons.

2. Selection toolbar

   - Displays selected count and action icons for common actions: Copy, Forward, Delete, Save, Share, More (ellipsis).
   - If a selected message contains attachments, the toolbar must enable Save only if all selected messages have saveable attachments; otherwise grey it out.
   - If a message is protected by screenshot-protection (or other restrictions), an action (e.g., Copy) is enabled only if allowed for all selected messages.
   - Pressing an action performs the operation on the selected set, following the same per-message enforcement rules applied individually (e.g., copying text only for messages that allow copying; for those that don't, they are omitted from the resulting copied content and user is informed when appropriate).

3. Action results

   - Copy: Combine copyable parts of messages into a single clipboard payload; preserve simple boundaries (e.g., message separators and sender/timestamp optionally based on UX spec). If some messages had copy disabled, exclude them and show a subtle toast: "X messages copied; Y were protected and excluded." If none could be copied, show an error/toast.
   - Forward: Build a forwarding payload containing only the forwardable content. For messages that cannot be forwarded, exclude them or show a confirmation prompt listing excluded messages. The forward UI should display previews for included messages only.
   - Delete: Delete each message the user has permission to delete. For messages that cannot be deleted, disable the Delete button or prompt user with a detailed confirmation listing which messages will be deleted.

Wireframe / toolbar states (overview)

- No selection: normal chat UI.
- Single selection: unchanged — retains long-press menu and single-item preview.
- Multi-selection: top toolbar with count and action buttons. Disabled actions appear greyed out with tooltip/long-press explanation.

Accessibility

- Keyboard navigation for desktop/tablet; screen reader announcements for selection count and which actions are available/unavailable.

## Data contract & architecture

Contracts

- Message model already contains `sharedSettings` snapshot per `per-message-shared-settings-record` memory. Continue to rely on this field for enforcement.
- When building the UI for a selection, compute the intersection of allowed actions derived from each message's `sharedSettings` snapshot and the message type (text/media/etc) + local permissions (e.g., user is the sender / conversation permissions).

API / Client changes

- No server change required for copy/forward/delete actions triggered from the client; messages already contain `sharedSettings` at send time. Forwarding may create new messages and must attach the current conversation's shared settings snapshot at send-time (existing behavior).
- Add client-side helper functions:

  - computeSelectionCapabilities(messages: Message[]): SelectionCapabilities

    - returns { canCopy: bool, canForward: bool, canDelete: bool, canSaveAttachments: bool, commonSharedSettings: SharedSettingsIntersection }

  - buildCopyPayload(messages: Message[], options): CopyPayload

  - buildForwardPayload(messages: Message[], options): ForwardPayload

- UI: MultiSelectController / provider to manage selection state (selected message IDs, computed capabilities).

Data shapes (TypeScript interfaces)

- Message (existing): { id, senderId, body, attachments, sharedSettings?: SharedSettings, ... }

- SelectionCapabilities: {
      canCopy: boolean;
      canForward: boolean;
      canDelete: boolean;
      canSaveAttachments: boolean;
      commonSharedSettings: Partial<SharedSettings> // only the fields that are equal across all selected messages; may be empty
   }

Algorithm to compute commonSharedSettings

- For each field in SharedSettings (e.g., canCopy, canForward, screenshotProtection, visibility): if every selected message has the same value for the field, include it in commonSharedSettings. Otherwise omit.

Edge rules

- If a message is missing `sharedSettings` (older message), infer its settings conservatively: prefer to assume restrictive defaults (deny copy/forward) OR, if migration policy earlier decided to migrate older messages to a snapshot of chat-level settings, fall back to that. Document expected behavior and migration responsibility.

## Acceptance criteria

Functional

- Users can select multiple messages in a chat and see a selection toolbar with count.
- The toolbar only enables actions commonly allowed for all selected messages (copy/forward/delete/save/share).
- Copy action copies only copyable content among selection and reports counts of excluded protected messages.
- Forward action queues/constructs forwards only for forwardable messages and shows a preview with included messages.
- No change to single-message long-press behavior.

Non-functional

- Selection mode supports up to N messages without perceptible lag (target N = 200 on recent devices). Selection computation should be O(k * s) where k = number of messages selected and s = number of SharedSettings fields (small constant).
- Memory usage minimal: compute intersection lazily and cache until selection changes.

Tests

- Unit tests for computeSelectionCapabilities with combinations of SharedSettings values and message types.
- Integration tests exercising multi-select copy and forward flows, including scenarios where some messages are protected or non-forwardable.
- UI tests to ensure toolbar states and accessibility announcements are correct.

## Edge cases & examples

1) Mixed copy permission

- Messages: A(copyable), B(not copyable), C(copyable)
- computeSelectionCapabilities -> canCopy = false (because not all messages permit copy) — UI should disable Copy and optionally allow a sub-action "Copy allowed messages" in More menu. Preferred UX: enable Copy only when all selected messages allow copying; otherwise show an explicit "Copy allowed messages" option in More menu that will perform partial copy with toast summary.

2) Attachments only on subset

- Some selected messages have images; some don't. Save attachments enabled only if all messages either have saveable attachments or are empty? UX decision: enable Save when at least one selected message has saveable attachments and running the action will save attachments from those messages. But to be conservative and reduce surprise, prefer: "Save" becomes active if at least one selected message has saveable attachments; when pressed, the action saves attachments from those messages and reports counts.

3) Ephemeral/protected messages

- Protected messages are excluded from copy/forward unless allowed. UI should clearly indicate excluded messages (e.g., with a small lock badge) and explain behavior in a toast.

4) Large selection of mixed types

- Build payloads lazily and perform streaming copy for large aggregated text content to avoid peak memory usage.

5) Permissions / ownership

- Some messages may not be deletable (e.g., not sent by current user or protected by admin). Delete button should be enabled only for what will be deleted; if none deletable, disable it.

## Implementation plan (client-side)

High-level steps

1. Add Selection state management
   - Implement `MultiSelectController` / provider that stores selected message IDs and exposes `SelectionCapabilities` and helper actions.
2. Compute capabilities
   - Implement `computeSelectionCapabilities` using `sharedSettings` snapshot per message + message metadata (type/attachments/ownership).
3. UI wiring
   - Add selection checkbox / tap-to-select affordance to message widget
   - Implement selection toolbar and action handlers
   - Update single-message long-press menu to include "Select" entry to enter multi-select mode (optional alternative: long-press still triggers single menu; user can then press a Select icon)
4. Actions
   - Implement `buildCopyPayload` and `handleCopyAction` (clipboard aggregation + toast reporting)
   - Implement `buildForwardPayload` and forward flow (reuse existing forward UI)
   - Implement `handleSaveAttachments` to save attachments asynchronously and show progress + result
   - Implement `handleDeleteSelection` respecting deletability per message
5. Tests
   - Unit tests for capability computation
   - Integration tests for multi-select flows
6. Rollout & feature flag

   # PRD: Multi-message selection for copy / forward / shared-actions

   Status: Draft

   Author: GitHub Copilot (working with repo context)

   Date: 2025-10-24

   ## Summary

   Currently the app allows long-pressing a single message to perform actions such as Copy, Forward, Delete, and apply message-shared settings (visibility, screenshot protection, per-message options). We want to allow users to select multiple messages (multi-select) and perform the same actions on the selection. The message-specific shared settings must remain authoritative per message; when multiple messages are selected and their per-message shared settings differ, the UI should only present actions/settings that are commonly available to all selected messages. Users should be able to copy or forward multiple messages in a single operation.

   ## Goals

   - Enable multi-message selection (tap-to-select + toolbar actions) in chat threads and message lists while preserving message-specific shared settings.
   - Actions supported: Copy, Forward, Delete, Save (attachments), Share, and any other message-level actions already available for single selection.
   - If selected messages have different per-message shared settings, only present the intersection (common) of allowed actions and settings to the user.
   - Keep backward compatibility: single-message long-press behavior must remain unchanged.
   - Ensure efficient performance for large selections and robust error handling for mixed-type messages (text, media, ephemeral, protected).

   ## Out of scope

   - Bulk editing of per-message shared settings (e.g., applying a different screenshot-protection level to multiple messages). This PRD only covers showing and enforcing existing per-message snapshots and presenting the common subset when multiple messages are selected.

   ## UX / Interaction

   ### User flows

   1. Enter selection

      - Long-press on a message still opens the single-message action sheet as today.
      - Add a new "Select" action in single-message action sheet to enter multi-select mode, or allow tapping a small selection checkbox icon in message UI to toggle selection mode.
      - Tapping other messages toggles their selection; a top-bar selection toolbar appears with count and action buttons.

   1. Selection toolbar

      - Displays selected count and action icons for common actions: Copy, Forward, Delete, Save, Share, More (ellipsis).
      - If a selected message contains attachments, the toolbar must enable Save only if all selected messages have saveable attachments; otherwise grey it out.
      - If a message is protected by screenshot-protection (or other restrictions), an action (e.g., Copy) is enabled only if allowed for all selected messages.
      - Pressing an action performs the operation on the selected set, following the same per-message enforcement rules applied individually (e.g., copying text only for messages that allow copying; for those that don't, they are omitted from the resulting copied content and user is informed when appropriate).

   1. Action results

      - Copy: Combine copyable parts of messages into a single clipboard payload; preserve simple boundaries (e.g., message separators and sender/timestamp optionally based on UX spec). If some messages had copy disabled, exclude them and show a subtle toast: "X messages copied; Y were protected and excluded." If none could be copied, show an error/toast.
      - Forward: Build a forwarding payload containing only the forwardable content. For messages that cannot be forwarded, exclude them or show a confirmation prompt listing excluded messages. The forward UI should display previews for included messages only.
      - Delete: Delete each message the user has permission to delete. For messages that cannot be deleted, disable the Delete button or prompt user with a detailed confirmation listing which messages will be deleted.

   ### Wireframe / toolbar states (overview)

   - No selection: normal chat UI.
   - Single selection: unchanged — retains long-press menu and single-item preview.
   - Multi-selection: top toolbar with count and action buttons. Disabled actions appear greyed out with tooltip/long-press explanation.

   ### Accessibility

   - Keyboard navigation for desktop/tablet; screen reader announcements for selection count and which actions are available/unavailable.

   ## Data contract & architecture

   ### Contracts

   - Message model already contains `sharedSettings` snapshot per `per-message-shared-settings-record` memory. Continue to rely on this field for enforcement.
   - When building the UI for a selection, compute the intersection of allowed actions derived from each message's `sharedSettings` snapshot and the message type (text/media/etc) + local permissions (e.g., user is the sender / conversation permissions).

   ### API / Client changes

   - No server change required for copy/forward/delete actions triggered from the client; messages already contain `sharedSettings` at send time. Forwarding may create new messages and must attach the current conversation's shared settings snapshot at send-time (existing behavior).

   - Add client-side helper functions:

     - `computeSelectionCapabilities(messages: Message[]): SelectionCapabilities`

       - `returns { canCopy: boolean, canForward: boolean, canDelete: boolean, canSaveAttachments: boolean, commonSharedSettings: SharedSettingsIntersection }`

     - `buildCopyPayload(messages: Message[], options): CopyPayload`

     - `buildForwardPayload(messages: Message[], options): ForwardPayload`

   - UI: `MultiSelectController` / provider to manage selection state (selected message IDs, computed capabilities).

   ### Data shapes (TypeScript interfaces)

   ```ts
   // Message (existing)
   interface Message {
     id: string;
     senderId: string;
     body?: string;
     attachments?: Attachment[];
     sharedSettings?: SharedSettings;
     // ...other fields
   }

   interface SelectionCapabilities {
     canCopy: boolean;
     canForward: boolean;
     canDelete: boolean;
     canSaveAttachments: boolean;
     commonSharedSettings: Partial<SharedSettings>; // only the fields that are equal across all selected messages; may be empty
   }
   ```

   ### Algorithm to compute commonSharedSettings

   - For each field in `SharedSettings` (e.g., `canCopy`, `canForward`, `screenshotProtection`, `visibility`): if every selected message has the same value for the field, include it in `commonSharedSettings`. Otherwise omit.

   ### Edge rules

   - If a message is missing `sharedSettings` (older message), infer its settings conservatively: prefer to assume restrictive defaults (deny copy/forward) OR, if migration policy earlier decided to migrate older messages to a snapshot of chat-level settings, fall back to that. Document expected behavior and migration responsibility.

   ## Acceptance criteria

   ### Functional

   - Users can select multiple messages in a chat and see a selection toolbar with count.
   - The toolbar only enables actions commonly allowed for all selected messages (copy/forward/delete/save/share).
   - Copy action copies only copyable content among selection and reports counts of excluded protected messages.
   - Forward action queues/constructs forwards only for forwardable messages and shows a preview with included messages.
   - No change to single-message long-press behavior.

   ### Non-functional

   - Selection mode supports up to N messages without perceptible lag (target N = 200 on recent devices). Selection computation should be O(k * s) where k = number of messages selected and s = number of SharedSettings fields (small constant).
   - Memory usage minimal: compute intersection lazily and cache until selection changes.

   ### Tests

   - Unit tests for `computeSelectionCapabilities` with combinations of `SharedSettings` values and message types.
   - Integration tests exercising multi-select copy and forward flows, including scenarios where some messages are protected or non-forwardable.
   - UI tests to ensure toolbar states and accessibility announcements are correct.

   ## Edge cases & examples

   1. Mixed copy permission

   - Messages: A(copyable), B(not copyable), C(copyable)

   - `computeSelectionCapabilities` -> `canCopy = false` (because not all messages permit copy). UI should disable Copy and optionally allow a sub-action "Copy allowed messages" in More menu. Preferred UX: enable Copy only when all selected messages allow copying; otherwise show an explicit "Copy allowed messages" option in More menu that will perform partial copy with toast summary.

   2. Attachments only on subset

   - Some selected messages have images; some don't. Save attachments enabled only if all messages either have saveable attachments or are empty? UX decision: enable Save when at least one selected message has saveable attachments and running the action will save attachments from those messages. But to be conservative and reduce surprise, prefer: "Save" becomes active if at least one selected message has saveable attachments; when pressed, the action saves attachments from those messages and reports counts.

   3. Ephemeral/protected messages

   - Protected messages are excluded from copy/forward unless allowed. UI should clearly indicate excluded messages (e.g., with a small lock badge) and explain behavior in a toast.

   4. Large selection of mixed types

   - Build payloads lazily and perform streaming copy for large aggregated text content to avoid peak memory usage.

   5. Permissions / ownership

   - Some messages may not be deletable (e.g., not sent by current user or protected by admin). Delete button should be enabled only for what will be deleted; if none deletable, disable it.

   ## Implementation plan (client-side)

   ### High-level steps

   1. Add Selection state management

      - Implement `MultiSelectController` / provider that stores selected message IDs and exposes `SelectionCapabilities` and helper actions.

   2. Compute capabilities

      - Implement `computeSelectionCapabilities` using `sharedSettings` snapshot per message + message metadata (type/attachments/ownership).

   3. UI wiring

      - Add selection checkbox / tap-to-select affordance to message widget
      - Implement selection toolbar and action handlers
      - Update single-message long-press menu to include "Select" entry to enter multi-select mode (optional alternative: long-press still triggers single menu; user can then press a Select icon)

   4. Actions

      - Implement `buildCopyPayload` and `handleCopyAction` (clipboard aggregation + toast reporting)
      - Implement `buildForwardPayload` and forward flow (reuse existing forward UI)
      - Implement `handleSaveAttachments` to save attachments asynchronously and show progress + result
      - Implement `handleDeleteSelection` respecting deletability per message

   5. Tests

      - Unit tests for capability computation
      - Integration tests for multi-select flows

   6. Rollout & feature flag

      - Gate behind a remote config / feature flag to roll out gradually

   ## Estimated effort

   - Design + UX: 1-2 days
   - Client implementation: 3-7 days (depending on UI complexity and tests)
   - QA + rollout: 1-2 days

   ## Migration notes

   - Messages missing `sharedSettings` should be handled according to existing per-message shared settings migration policy: either pre-migrate locally at app upgrade or use conservative defaults that deny restricted actions.

   ## Open questions / decisions

   - UX: Should Copy be enabled when some messages are copyable (partial copy) or only when all are copyable? (PRD currently recommends conservative default: disable Copy unless all messages allow it, but provide a "Copy allowed messages" in More menu.)
   - Save attachments: Should Save be enabled only when all messages have saveable attachments, or when any selected message has attachments? (PRD recommends enabling when >=1 message has saveable attachments and showing counts on completion.)

   ## Security & privacy

   - Respect per-message screenshot protection and other sharing restrictions strictly: where `sharedSettings` deny an action, that content must never be included in outgoing payloads or clipboard.
   - Ensure copy to clipboard respects OS protections (e.g., ephemeral clipboard policies) when messages are protected.

   ## Try it / QA checklist

   - Manual test plan (high-level):

     - Select 1 message (existing behavior still used) -> ensure single menu unchanged
     - Enter multi-select via action -> select two messages with differing settings -> verify toolbar enabled/disabled states
     - Copy selection where one message is protected -> verify partial/disabled behavior and toast messages
     - Forward selection with mixed media -> ensure forward preview contains only included messages
     - Delete selection with mixed ownership -> ensure only deletable messages are removed

   ## Files likely to change (client)

   - Message widget file(s): add selection checkbox and selection-state callbacks
   - MultiSelectController / provider: new class under `app_data/service/` or `app_data/providers/`
   - UI toolbar component for selection actions
   - Clipboard / forward helpers: add payload builders
   - Tests under `test/`

   ## Completion criteria

   - PR with code + unit/integration tests + minimal docs
   - QA signoff on manual test cases
   - Feature flag enabled for small subset of users then ramp to 100%

   ---

   Notes:

   - This PRD assumes the per-message shared settings snapshot is already present and used by the app (see project memory `per-message-shared-settings-record`). If that work is not present in your branch, attach the migration task to the implementation plan.
