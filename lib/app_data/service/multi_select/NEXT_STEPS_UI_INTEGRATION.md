# Multi-Select UI Integration Guide

## Phase 1: Wire into Message Widgets

### Step 1: Find the Message Widget Files

Look for chat/message display widgets:
- `lib/screens/dashboard/chats/chat/widgets/` (likely location)
- `lib/screens/dashboard/chats/chat/` (may contain message tiles)

Key files to locate:
- `message_tile.dart` or `message_widget.dart`
- `chat_screen.dart` or `message_list.dart`

### Step 2: Add Selection UI to Message Tile

**Goal**: Add a checkbox/selection affordance to each message, hooked to multiSelectProvider

**Implementation Pattern**:
```dart
// In your message tile/bubble widget
Consumer(
  builder: (context, ref, child) {
    final multiSelectState = ref.watch(multiSelectProvider);
    final isSelected = multiSelectState.selectedMessageIds.contains(message.messageId);

    return GestureDetector(
      onLongPress: () {
        // Enter multi-select mode on long-press
        ref.read(multiSelectProvider.notifier).enterMultiSelectMode(message: message);
      },
      child: Stack(
        children: [
          // Existing message tile content
          messageTileContent(),

          // Selection checkbox overlay (only show if in multi-select mode)
          if (multiSelectState.mode != SelectionMode.none)
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () {
                  ref.read(multiSelectProvider.notifier).toggleSelection(message: message);
                },
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Colors.blue : Colors.grey.shade400,
                    ),
                    color: isSelected ? Colors.blue : Colors.transparent,
                  ),
                  child: isSelected
                    ? Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
                ),
              ),
            ),
        ],
      ),
    );
  },
)
```

### Step 3: Add Selection Toolbar Below Chat List

**Goal**: Display toolbar when `mode != SelectionMode.none`

**Implementation Pattern**:
```dart
// In your chat_screen.dart or message_list_screen.dart
Column(
  children: [
    // Message list
    Expanded(
      child: messageList(),
    ),

    // Selection toolbar (show when in multi-select mode)
    Consumer(
      builder: (context, ref, child) {
        final multiSelectState = ref.watch(multiSelectProvider);

        if (multiSelectState.mode == SelectionMode.none) {
          return SizedBox.shrink();
        }

        return SelectionToolbar(
          state: multiSelectState,
          onCopy: () => handleCopySelection(ref),
          onForward: () => handleForwardSelection(ref),
          onDelete: () => handleDeleteSelection(ref, context),
          onSaveAttachments: () => handleSaveAttachments(ref),
          onCancel: () {
            ref.read(multiSelectProvider.notifier).clearSelection();
          },
        );
      },
    ),
  ],
)
```

### Step 4: Create SelectionToolbar Widget

Create file: `lib/screens/dashboard/chats/chat/widgets/selection_toolbar.dart`

**Implementation**:
```dart
class SelectionToolbar extends StatelessWidget {
  final MultiSelectState state;
  final VoidCallback onCopy;
  final VoidCallback onForward;
  final VoidCallback onDelete;
  final VoidCallback onSaveAttachments;
  final VoidCallback onCancel;

  const SelectionToolbar({
    required this.state,
    required this.onCopy,
    required this.onForward,
    required this.onDelete,
    required this.onSaveAttachments,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade100,
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          // Selection count
          Expanded(
            child: Text(
              '${state.selectedMessageIds.length} selected',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          // Copy button
          ToolbarButton(
            icon: Icons.copy,
            tooltip: 'Copy (${state.capabilities.totalCopyable})',
            enabled: state.capabilities.canCopy,
            onPressed: state.capabilities.canCopy ? onCopy : null,
          ),

          // Forward button
          ToolbarButton(
            icon: Icons.forward,
            tooltip: 'Forward (${state.capabilities.totalForwardable})',
            enabled: state.capabilities.canForward,
            onPressed: state.capabilities.canForward ? onForward : null,
          ),

          // Delete button
          ToolbarButton(
            icon: Icons.delete,
            tooltip: 'Delete (${state.capabilities.totalDeletable})',
            enabled: state.capabilities.canDelete,
            onPressed: state.capabilities.canDelete ? onDelete : null,
          ),

          // Save attachments button
          ToolbarButton(
            icon: Icons.save_alt,
            tooltip: 'Save (${state.capabilities.totalWithAttachments})',
            enabled: state.capabilities.canSaveAttachments,
            onPressed: state.capabilities.canSaveAttachments ? onSaveAttachments : null,
          ),

          // Cancel button
          IconButton(
            icon: Icon(Icons.close),
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

class ToolbarButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback? onPressed;

  const ToolbarButton({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        icon: Icon(icon),
        onPressed: enabled ? onPressed : null,
        color: enabled ? Colors.blue : Colors.grey.shade400,
      ),
    );
  }
}
```

## Phase 2: Action Handlers

Implement these methods in your chat screen:

```dart
void handleCopySelection(WidgetRef ref) {
  final multiSelectState = ref.read(multiSelectProvider);
  final selectedIds = multiSelectState.selectedMessageIds;

  if (selectedIds.isEmpty) return;

  // Get full message models (you'll need to look these up from your message list)
  final messages = lookupMessagesByIds(selectedIds);

  final payload = MultiSelectNotifier.buildCopyPayload(
    messages,
    includeTimestamps: true,
    includeSenderInfo: true,
  );

  Clipboard.setData(ClipboardData(text: payload['payload']));

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        'Copied ${payload['included']} messages'
        '${payload['excluded'] > 0 ? ' (${payload['excluded']} excluded)' : ''}',
      ),
    ),
  );

  ref.read(multiSelectProvider.notifier).clearSelection();
}

void handleForwardSelection(WidgetRef ref, BuildContext context) {
  final multiSelectState = ref.read(multiSelectProvider);
  final selectedIds = multiSelectState.selectedMessageIds;

  if (selectedIds.isEmpty) return;

  final messages = lookupMessagesByIds(selectedIds);
  final forwardable = MultiSelectNotifier.buildForwardPayload(messages);

  if (forwardable.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('No forwardable messages selected')),
    );
    return;
  }

  // Navigate to forward screen with selected messages
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ForwardScreen(messages: forwardable),
    ),
  );

  ref.read(multiSelectProvider.notifier).clearSelection();
}

void handleDeleteSelection(WidgetRef ref, BuildContext context) async {
  final multiSelectState = ref.read(multiSelectProvider);
  final selectedIds = multiSelectState.selectedMessageIds;

  if (selectedIds.isEmpty) return;

  final messages = lookupMessagesByIds(selectedIds);
  final currentUserId = getCurrentUserId(); // Get from auth provider

  final deletable = MultiSelectNotifier.buildDeletePayload(
    messages,
    currentUserId: currentUserId,
  );

  if (deletable.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('You can only delete your own messages')),
    );
    return;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text('Delete messages?'),
      content: Text('Delete ${deletable.length} message(s)? This cannot be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('Delete'),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  // Delete from Firestore/database
  for (final msg in deletable) {
    // Call your delete service
    await deleteMessage(msg.messageId);
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Deleted ${deletable.length} message(s)')),
  );

  ref.read(multiSelectProvider.notifier).clearSelection();
}

void handleSaveAttachments(WidgetRef ref, BuildContext context) async {
  final multiSelectState = ref.read(multiSelectProvider);
  final selectedIds = multiSelectState.selectedMessageIds;

  if (selectedIds.isEmpty) return;

  final messages = lookupMessagesByIds(selectedIds);
  final attachmentInfo = MultiSelectNotifier.getAttachmentInfo(messages);
  final attachments = attachmentInfo['attachments'] as List;

  if (attachments.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('No saveable attachments')),
    );
    return;
  }

  int saved = 0;
  for (final attachment in attachments) {
    try {
      // Use GallerySaver or similar plugin
      await GallerySaver.saveImage(
        attachment['url'],
        albumName: 'Chattick',
      );
      saved++;
    } catch (e) {
      print('Error saving attachment: $e');
    }
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Saved $saved attachment(s)')),
  );

  ref.read(multiSelectProvider.notifier).clearSelection();
}
```

## Phase 3: Performance Optimization

For large message lists (1000+), consider:

1. **Virtual rendering**: Only render visible messages
2. **Lazy selection**: Only compute capabilities when needed
3. **Memoization**: Cache capability computations via `ref.cache()` in Riverpod
4. **Batch UI updates**: Use `setState` sparingly

## Testing Checklist

- [ ] Long-press enters multi-select mode
- [ ] Tap toggles selection checkbox
- [ ] Toolbar appears when mode != none
- [ ] Action buttons enable/disable based on capabilities
- [ ] Copy includes correct count
- [ ] Forward excludes notifications
- [ ] Delete respects ownership
- [ ] Save attachments filters by permission
- [ ] Close clears selection

---

**Next**: See action handler implementation above for detailed code snippets.
