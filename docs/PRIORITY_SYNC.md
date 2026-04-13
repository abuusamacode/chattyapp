Priority-based Outbox Sync

Overview

This project now supports priority-based processing of Outbox items. The goal is to ensure urgent data (call events, read receipts, etc.) are pushed to Firebase immediately so users don't perceive lag.

Priority mapping

- 2 = HIGH: urgent (call events, read receipts, message sends during active call flows)
- 1 = MEDIUM: default for normal message sends and most updates
- 0 = LOW: analytics, background-only operations

Key changes

- `LocalOutboxItem` now has a `priority` int field (Isar indexed). Default is `1` (MEDIUM).
- `OutboxProcessor.processOnce()` now loads pending items repeatedly and selects the next item in-memory by priority desc, then by `createdAt` asc. This allows newly-inserted high-priority items to preempt lower-priority backlog.
- `OutboxProcessor.enqueueAndProcess(LocalOutboxItem)` is a helper to insert an outbox item and kick the processor immediately (fire-and-forget).
- Starvation mitigation: after a configurable number of consecutive HIGH items, the processor temporarily yields to allow MEDIUM/LOW items to make progress.

How to use

- When creating new outbox entries in code, set `priority` on the `LocalOutboxItem`. If you want immediate processing, prefer using `OutboxProcessor.instance.enqueueAndProcess(item)` so the processor is kicked right away.

Migration notes

- Existing outbox entries (created before this change) will default to `priority = 1` (MEDIUM).
- Run the usual codegen step to update Isar generated files after pulling these changes:

```bash
# from repository root
flutter pub run build_runner build --delete-conflicting-outputs
```

Testing

- Add unit tests that insert items with mixed priorities and verify processing order.
- Add integration checks for preemption behavior (insert LOW backlog, then a HIGH item and verify HIGH is processed quickly).

Notes

- This change keeps existing revert/validate semantics. The processor still increments attempt counts and deterministically reverts on permanent failure.
- For producers that cannot easily call `enqueueAndProcess`, the processor still sees new items because it reloads pending items between each processed item. However, calling `enqueueAndProcess` is the recommended path for urgent items.
