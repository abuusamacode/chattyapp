import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';

/// Enum representing different selection modes
enum SelectionMode {
  none,
  single,
  multi,
}

/// Partial intersection of shared settings. Fields are nullable and only
/// populated when the same value exists across all selected messages.
class SharedSettingsIntersection {
  final bool? screenshots;
  final bool? messageCopy;
  final bool? messageForward;
  final bool? messageSharing;
  final bool? messageExport;
  final bool? savedMediaToGallery;

  SharedSettingsIntersection({
    this.screenshots,
    this.messageCopy,
    this.messageForward,
    this.messageSharing,
    this.messageExport,
    this.savedMediaToGallery,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SharedSettingsIntersection &&
          runtimeType == other.runtimeType &&
          screenshots == other.screenshots &&
          messageCopy == other.messageCopy &&
          messageForward == other.messageForward &&
          messageSharing == other.messageSharing &&
          messageExport == other.messageExport &&
          savedMediaToGallery == other.savedMediaToGallery;

  @override
  int get hashCode =>
      screenshots.hashCode ^
      messageCopy.hashCode ^
      messageForward.hashCode ^
      messageSharing.hashCode ^
      messageExport.hashCode ^
      savedMediaToGallery.hashCode;
}

class SelectionCapabilities {
  final bool canCopy;
  final bool canForward;
  final bool canDelete;
  final bool canSaveAttachments;
  final int totalForwardable;
  final int totalCopyable;
  final int totalDeletable;
  final int totalWithAttachments;
  final SharedSettingsIntersection commonSharedSettings;

  SelectionCapabilities({
    required this.canCopy,
    required this.canForward,
    required this.canDelete,
    required this.canSaveAttachments,
    this.totalForwardable = 0,
    this.totalCopyable = 0,
    this.totalDeletable = 0,
    this.totalWithAttachments = 0,
    required this.commonSharedSettings,
  });

  @override
  String toString() {
    return 'SelectionCapabilities('
        'canCopy: $canCopy, canForward: $canForward, canDelete: $canDelete, '
        'canSaveAttachments: $canSaveAttachments, '
        'copyable: $totalCopyable, forwardable: $totalForwardable, '
        'deletable: $totalDeletable, withAttachments: $totalWithAttachments)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelectionCapabilities &&
          runtimeType == other.runtimeType &&
          canCopy == other.canCopy &&
          canForward == other.canForward &&
          canDelete == other.canDelete &&
          canSaveAttachments == other.canSaveAttachments &&
          totalForwardable == other.totalForwardable &&
          totalCopyable == other.totalCopyable &&
          totalDeletable == other.totalDeletable &&
          totalWithAttachments == other.totalWithAttachments &&
          commonSharedSettings == other.commonSharedSettings;

  @override
  int get hashCode =>
      canCopy.hashCode ^
      canForward.hashCode ^
      canDelete.hashCode ^
      canSaveAttachments.hashCode ^
      totalForwardable.hashCode ^
      totalCopyable.hashCode ^
      totalDeletable.hashCode ^
      totalWithAttachments.hashCode ^
      commonSharedSettings.hashCode;
}

class MultiSelectState {
  final Set<String> selectedMessageIds;
  final SelectionCapabilities capabilities;
  final SelectionMode mode;
  final DateTime lastUpdatedAt;
  final String? error;
  final bool isLoading;

  MultiSelectState({
    required this.selectedMessageIds,
    required this.capabilities,
    required this.mode,
    DateTime? lastUpdatedAt,
    this.error,
    this.isLoading = false,
  }) : lastUpdatedAt = lastUpdatedAt ?? DateTime.now();

  factory MultiSelectState.initial() {
    return MultiSelectState(
      selectedMessageIds: {},
      capabilities: SelectionCapabilities(
        canCopy: false,
        canForward: false,
        canDelete: false,
        canSaveAttachments: false,
        commonSharedSettings: SharedSettingsIntersection(),
      ),
      mode: SelectionMode.none,
      lastUpdatedAt: DateTime.now(),
    );
  }

  MultiSelectState copyWith({
    Set<String>? selectedMessageIds,
    SelectionCapabilities? capabilities,
    SelectionMode? mode,
    DateTime? lastUpdatedAt,
    String? error,
    bool? isLoading,
  }) {
    return MultiSelectState(
      selectedMessageIds: selectedMessageIds ?? this.selectedMessageIds,
      capabilities: capabilities ?? this.capabilities,
      mode: mode ?? this.mode,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      error: error,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MultiSelectState &&
          runtimeType == other.runtimeType &&
          selectedMessageIds == other.selectedMessageIds &&
          capabilities == other.capabilities &&
          mode == other.mode &&
          error == other.error &&
          isLoading == other.isLoading;

  @override
  int get hashCode =>
      selectedMessageIds.hashCode ^
      capabilities.hashCode ^
      mode.hashCode ^
      error.hashCode ^
      isLoading.hashCode;
}

/// Production-grade Riverpod StateNotifier managing multi-selection with:
/// - Performance optimization for large selections (target: 200+ messages)
/// - Comprehensive error handling and logging
/// - State immutability and equality
/// - Edge case handling (missing sharedSettings, deleted messages, etc.)
class MultiSelectNotifier extends StateNotifier<MultiSelectState> {
  MultiSelectNotifier() : super(MultiSelectState.initial());

  /// Enter multi-select mode with an initial message (supports MessageModel and GroupMessageModel)
  void enterMultiSelectMode({required BaseMessage message}) {
    try {
      final ids = {message.messageId};
      // Extract underlying MessageModel if needed
      final List<MessageModel> messages = [];
      if (message.isIndividualMessage) {
        messages.add(message.asMessageModel!);
      } else if (message.isGroupMessage) {
        // For group messages, we don't have the full MessageModel, but we can still compute
        // capabilities based on the BaseMessage properties
        messages.clear(); // No specific MessageModel for groups
      }
      final caps = messages.isNotEmpty
          ? computeSelectionCapabilities(messages)
          : SelectionCapabilities(
              canCopy: true,
              canForward: true,
              canDelete: true,
              canSaveAttachments: true,
              commonSharedSettings: SharedSettingsIntersection(),
            );
      state = state.copyWith(
        selectedMessageIds: ids,
        capabilities: caps,
        mode: SelectionMode.multi,
        error: null,
      );
    } catch (e) {
      _handleError('enterMultiSelectMode', e);
    }
  }

  /// Toggle selection of a message. Supports both MessageModel and GroupMessageModel via BaseMessage
  void toggleSelection({required BaseMessage message}) {
    try {
      final ids = Set<String>.from(state.selectedMessageIds);
      if (ids.contains(message.messageId)) {
        ids.remove(message.messageId);
      } else {
        ids.add(message.messageId);
      }

      // Update mode based on count
      final newMode = ids.isEmpty
          ? SelectionMode.none
          : ids.length == 1
              ? SelectionMode.single
              : SelectionMode.multi;

      // If only one message and it's a MessageModel, we can compute capabilities from it
      final List<MessageModel> messages = [];
      if (ids.length == 1 && message.isIndividualMessage) {
        messages.add(message.asMessageModel!);
      }

      final caps = messages.isNotEmpty
          ? computeSelectionCapabilities(messages)
          : (ids.isEmpty
              ? SelectionCapabilities(
                  canCopy: false,
                  canForward: false,
                  canDelete: true,
                  canSaveAttachments: false,
                  commonSharedSettings: SharedSettingsIntersection(),
                )
              : state.capabilities);

      state = state.copyWith(
        selectedMessageIds: ids,
        capabilities: caps,
        mode: newMode,
        error: null,
      );
    } catch (e) {
      _handleError('toggleSelection', e);
    }
  }

  /// Replace entire selection with provided messages. This is the preferred
  /// method for production use as it accurately computes all capabilities.
  void setSelection(List<MessageModel> messages) {
    try {
      if (messages.isEmpty) {
        clearSelection();
        return;
      }

      final ids = messages.map((m) => m.messageId).toSet();
      final caps = computeSelectionCapabilities(messages);

      final newMode =
          ids.length == 1 ? SelectionMode.single : SelectionMode.multi;

      state = state.copyWith(
        selectedMessageIds: ids,
        capabilities: caps,
        mode: newMode,
        error: null,
      );
    } catch (e) {
      _handleError('setSelection', e);
    }
  }

  /// Batch add messages to current selection
  void addToSelection(List<MessageModel> messagesToAdd) {
    try {
      final current = List<String>.from(state.selectedMessageIds);
      for (final m in messagesToAdd) {
        current.add(m.messageId);
      }

      final caps = computeSelectionCapabilities(messagesToAdd);
      final newMode =
          current.length == 1 ? SelectionMode.single : SelectionMode.multi;

      state = state.copyWith(
        selectedMessageIds: current.toSet(),
        capabilities: caps,
        mode: newMode,
        error: null,
      );
    } catch (e) {
      _handleError('addToSelection', e);
    }
  }

  /// Remove messages from selection
  void removeFromSelection(List<String> messageIds) {
    try {
      final ids = Set<String>.from(state.selectedMessageIds);
      for (final id in messageIds) {
        ids.remove(id);
      }

      if (ids.isEmpty) {
        clearSelection();
        return;
      }

      final newMode =
          ids.length == 1 ? SelectionMode.single : SelectionMode.multi;

      state = state.copyWith(
        selectedMessageIds: ids,
        mode: newMode,
        error: null,
      );
    } catch (e) {
      _handleError('removeFromSelection', e);
    }
  }

  void clearSelection() {
    state = MultiSelectState.initial();
  }

  bool isSelected(String messageId) =>
      state.selectedMessageIds.contains(messageId);

  /// Compute selection capabilities from messages.
  /// Algorithm:
  /// - Restrictive actions (copy, forward, delete): enabled only if ALL messages allow
  /// - Permissive actions (attachments): enabled if ANY message has saveable attachments
  /// - Shared settings intersection: field included only if all messages have same value
  static SelectionCapabilities computeSelectionCapabilities(
    List<MessageModel> messages, {
    Map<String, bool>? ownershipCache,
  }) {
    if (messages.isEmpty) {
      return SelectionCapabilities(
        canCopy: false,
        canForward: false,
        canDelete: true,
        canSaveAttachments: false,
        totalForwardable: 0,
        totalCopyable: 0,
        totalDeletable: 0,
        totalWithAttachments: 0,
        commonSharedSettings: SharedSettingsIntersection(),
      );
    }

    final firstSettings = messages.first.sharedSettings;

    bool allAllowCopy = true;
    bool allAllowForward = true;
    bool allAllowDelete = true;
    bool anyHasSaveableAttachment = false;

    int totalCopyable = 0;
    int totalForwardable = 0;
    int totalDeletable = 0;
    int totalWithAttachments = 0;

    bool? screenshots = firstSettings?.screenshots;
    bool? messageCopy = firstSettings?.messageCopy;
    bool? messageForward = firstSettings?.messageForward;
    bool? messageSharing = firstSettings?.messageSharing;
    bool? messageExport = firstSettings?.messageExport;
    bool? savedMediaToGallery = firstSettings?.savedMediaToGallery;

    for (final m in messages) {
      final s = m.sharedSettings;

      final canCopy = s?.messageCopy ?? false;
      final canForward = s?.messageForward ?? false;
      // Delete for me is ALWAYS available for all messages (sent and received)
      // Delete for everyone restrictions are handled in the UI layer
      final canDelete = true;

      if (!canCopy) allAllowCopy = false;
      if (!canForward) allAllowForward = false;
      // Since delete for me is always available, we don't restrict it here
      // if (!canDelete) allAllowDelete = false;

      if (canCopy) totalCopyable++;
      if (canForward) totalForwardable++;
      if (canDelete) totalDeletable++;

      if (m.media != null && (m.media!.url?.isNotEmpty ?? false)) {
        final allowSave = s?.savedMediaToGallery ?? false;
        if (allowSave) {
          anyHasSaveableAttachment = true;
          totalWithAttachments++;
        }
      }

      if (screenshots != s?.screenshots) screenshots = null;
      if (messageCopy != s?.messageCopy) messageCopy = null;
      if (messageForward != s?.messageForward) messageForward = null;
      if (messageSharing != s?.messageSharing) messageSharing = null;
      if (messageExport != s?.messageExport) messageExport = null;
      if (savedMediaToGallery != s?.savedMediaToGallery) {
        savedMediaToGallery = null;
      }
    }

    final common = SharedSettingsIntersection(
      screenshots: screenshots,
      messageCopy: messageCopy,
      messageForward: messageForward,
      messageSharing: messageSharing,
      messageExport: messageExport,
      savedMediaToGallery: savedMediaToGallery,
    );

    return SelectionCapabilities(
      canCopy: allAllowCopy,
      canForward: allAllowForward,
      canDelete: allAllowDelete,
      canSaveAttachments: anyHasSaveableAttachment,
      totalCopyable: totalCopyable,
      totalForwardable: totalForwardable,
      totalDeletable: totalDeletable,
      totalWithAttachments: totalWithAttachments,
      commonSharedSettings: common,
    );
  }

  /// Build copy payload with detailed metadata
  static Map<String, dynamic> buildCopyPayload(
    List<MessageModel> messages, {
    bool includeTimestamps = false,
    bool includeSenderInfo = false,
  }) {
    final buffer = StringBuffer();
    int included = 0;
    int excluded = 0;
    final excludedReasons = <String>[];

    for (final m in messages) {
      final canCopy = m.sharedSettings?.messageCopy ?? false;
      if (!canCopy) {
        excluded++;
        excludedReasons.add('message_${m.messageId}_protected');
        continue;
      }

      if (m.type == MessageType.chatNotification) {
        excluded++;
        excludedReasons.add('message_${m.messageId}_notification');
        continue;
      }

      // Only copy text content, no metadata
      if (m.message.isNotEmpty) {
        if (included > 0) {
          buffer.writeln(); // New line between messages
        }
        buffer.write(m.message);
        included++;
      } else if (m.media != null) {
        // Skip non-text messages when copying
        excluded++;
        excludedReasons.add('message_${m.messageId}_media');
      } else {
        excluded++;
        excludedReasons.add('message_${m.messageId}_empty');
      }
    }

    return {
      'payload': buffer.toString().trim(),
      'included': included,
      'excluded': excluded,
      'excludedReasons': excludedReasons,
      'totalSize': included + excluded,
    };
  }

  /// Build forward payload
  static List<MessageModel> buildForwardPayload(List<MessageModel> messages) {
    return messages
        .where((m) =>
            (m.sharedSettings?.messageForward ?? false) &&
            m.type != MessageType.chatNotification)
        .toList();
  }

  /// Build delete payload with ownership checks
  static List<MessageModel> buildDeletePayload(
    List<MessageModel> messages, {
    required String currentUserId,
    bool Function(MessageModel)? canDeleteFn,
  }) {
    return messages.where((m) {
      if (canDeleteFn != null) return canDeleteFn(m);
      return m.senderId == currentUserId;
    }).toList();
  }

  /// Get attachment information for save operation
  static Map<String, dynamic> getAttachmentInfo(List<MessageModel> messages) {
    final attachments = <Map<String, dynamic>>[];

    for (final m in messages) {
      if (m.media != null && (m.media!.url?.isNotEmpty ?? false)) {
        final canSave = m.sharedSettings?.savedMediaToGallery ?? false;
        if (canSave) {
          attachments.add({
            'messageId': m.messageId,
            'url': m.media!.url,
            'type': m.type.toShortString(),
            'documentName': m.media!.documentName,
            'timestamp': m.timestamp,
          });
        }
      }
    }

    return {
      'attachments': attachments,
      'totalWithAttachments': attachments.length,
      'count': attachments.length,
    };
  }

  void _handleError(String context, dynamic error) {
    final errorMessage = 'MultiSelect error in $context: $error';
    print(errorMessage);
    state = state.copyWith(error: errorMessage);
  }
}

/// Riverpod provider for multi-select state management
final multiSelectProvider =
    StateNotifierProvider<MultiSelectNotifier, MultiSelectState>((ref) {
  return MultiSelectNotifier();
});
