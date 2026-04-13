import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_status_timestamps.dart';
import 'package:chattik/app_data/model/chat_room_custom_variable.dart';

class GroupMessageModel implements BaseMessage {
  final String? _chatRoomId;
  final String _message;
  final MessageType _type;
  final String _senderId;
  final String? _receiverId;
  final String _messageId;
  final List<MessageReaction>? reactions; // Made nullable and not required
  final String _status; // Keep for backward compatibility
  final Map<String, String>
      memberStatuses; // Status per member (memberId -> status)
  final int? _giftPoints;
  final List<String> _deletedBy;
  final DateTime _timestamp;
  final MediaModel? _media;
  final GroupMessageStatusTimestamps? _statusTimestamps; // New field
  final bool? _isPinned; // Add isPinned field
  final bool? _isStarred; // Add isStarred field

  // Reply-related fields
  final String? _repliedToMessageId;
  final String? _repliedMessageText;
  final String? _repliedToSenderId;
  final MessageType? _repliedToMessageType;
  final bool? _isReply;

  // Per-message shared settings snapshot
  final SharedChatSettingsModel? _sharedSettings;
  final int? _sharedSettingsVersion;

  GroupMessageModel({
    String? chatRoomId,
    required String message,
    required MessageType type,
    required String senderId,
    String? receiverId,
    required String messageId,
    required int? giftPoints,
    this.reactions, // Made optional
    required MediaModel? media,
    required String status,
    required this.memberStatuses,
    required List<String> deletedBy,
    required DateTime timestamp,
    GroupMessageStatusTimestamps? statusTimestamps, // Added parameter
    bool? isPinned, // Add isPinned parameter
    bool? isStarred, // Add isStarred parameter
    // Reply-related parameters
    String? repliedToMessageId,
    String? repliedMessageText,
    String? repliedToSenderId,
    MessageType? repliedToMessageType,
    bool? isReply,
    // Per-message shared settings snapshot
    SharedChatSettingsModel? sharedSettings,
    int? sharedSettingsVersion,
  })  : _chatRoomId = chatRoomId,
        _message = message,
        _type = type,
        _senderId = senderId,
        _receiverId = receiverId,
        _messageId = messageId,
        _giftPoints = giftPoints,
        _media = media,
        _status = status,
        _deletedBy = deletedBy,
        _timestamp = timestamp,
        _statusTimestamps = statusTimestamps,
        _isPinned = isPinned, // Add isPinned initialization
        _isStarred = isStarred, // Add isStarred initialization
        // Reply-related initializations
        _repliedToMessageId = repliedToMessageId,
        _repliedMessageText = repliedMessageText,
        _repliedToSenderId = repliedToSenderId,
        _repliedToMessageType = repliedToMessageType,
        _isReply = isReply,
        // Per-message shared settings snapshot initialization
        _sharedSettings = sharedSettings,
        _sharedSettingsVersion = sharedSettingsVersion;

  static GroupMessageModel fromJson({
    required Map<String, dynamic> json,
    required String chatRoomId,
  }) {
    final encryptedMessage = json['message'] as String? ?? "";
    final String decryptedMessage = encryptedMessage.isEmpty
        ? ""
        : StringEncryptionService.decryptData(
            identifier: chatRoomId,
            encryptedData: encryptedMessage,
          );

    // Parse reactions - handle Firebase's Map<Object?, Object?> type
    final List<MessageReaction>? reactions = json['reactions'] != null
        ? () {
            final reactionsData = json['reactions'];
            final List<MessageReaction> reactionsList = [];

            Map<String, dynamic> reactionsMap;
            if (reactionsData is Map<String, dynamic>) {
              reactionsMap = reactionsData;
            } else if (reactionsData is Map) {
              reactionsMap = Map<String, dynamic>.from(reactionsData);
            } else {
              print(
                  'Unexpected reactions data type: ${reactionsData.runtimeType}');
              return null;
            }

            for (final entry in reactionsMap.entries) {
              try {
                final reactionData = Map<String, dynamic>.from(entry.value);
                reactionsList
                    .add(MessageReaction.fromJson(entry.key, reactionData));
              } catch (e) {
                print('Error parsing reaction for user ${entry.key}: $e');
                continue;
              }
            }
            return reactionsList;
          }()
        : null;

    // Parse member statuses - handle Firebase's Map<Object?, Object?> type
    final Map<String, String> memberStatuses = {};
    if (json['memberStatuses'] != null) {
      final statusData = json['memberStatuses'];

      // Handle different map types from Firebase
      Map<String, dynamic> statusMap;
      if (statusData is Map<String, dynamic>) {
        statusMap = statusData;
      } else if (statusData is Map) {
        // Convert Map<Object?, Object?> to Map<String, dynamic>
        statusMap = Map<String, dynamic>.from(statusData);
      } else {
        print('Unexpected memberStatuses data type: ${statusData.runtimeType}');
        statusMap = {};
      }

      for (final entry in statusMap.entries) {
        try {
          memberStatuses[entry.key.toString()] = entry.value.toString();
        } catch (e) {
          print('Error parsing member status for ${entry.key}: $e');
        }
      }
    }

    // Parse status timestamps
    GroupMessageStatusTimestamps? statusTimestamps;
    if (json['statusTimestamps'] != null) {
      try {
        statusTimestamps = GroupMessageStatusTimestamps.fromJson(
          Map<String, dynamic>.from(json['statusTimestamps']),
        );
      } catch (e) {
        // Error already handled in fromJson, no need to spam logs
        // Uncomment for debugging: print('Error parsing status timestamps: $e');
      }
    }

    return GroupMessageModel(
      chatRoomId: chatRoomId,
      message: decryptedMessage,
      media: json['media'] != null
          ? MediaModel.fromJson(
              (json['media'] as Map).map(
                (key, value) => MapEntry(key.toString(), value),
              ),
            )
          : null,
      reactions: reactions,
      giftPoints: json['giftPoints'] != null
          ? int.tryParse(json['giftPoints'].toString())
          : null,
      type: MessageTypeExtension.fromString(json['type'] as String? ?? 'text'),
      senderId: json['senderId'] as String? ?? '',
      receiverId: json['receiverId'] as String?,
      messageId: json['messageId'] as String? ?? '',
      status: json['status'] as String? ?? 'sent',
      memberStatuses: memberStatuses,
      deletedBy:
          json['deletedBy'] != null ? List<String>.from(json['deletedBy']) : [],
      timestamp:
          DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int? ?? 0),
      statusTimestamps: statusTimestamps,
      isPinned: json['isPinned'] as bool? ?? false, // Add isPinned parsing
      isStarred: json['isStarred'] as bool? ?? false, // Add isStarred parsing
      // Reply-related parsing
      repliedToMessageId: json['repliedToMessageId'] as String?,
      repliedMessageText: json['repliedMessageText'] as String?,
      repliedToSenderId: json['repliedToSenderId'] as String?,
      repliedToMessageType: MessageTypeExtension.fromString(
          json['repliedToMessageType'] as String? ?? 'text'),
      isReply: json['isReply'] as bool? ?? false,
      // Per-message shared settings snapshot parsing
      sharedSettings: json['sharedSettings'] != null
          ? SharedChatSettingsModel.fromJson(
              Map<String, dynamic>.from(json['sharedSettings']))
          : null,
      sharedSettingsVersion: json['sharedSettingsVersion'] as int?,
    );
  }

  /// BaseMessage interface implementation
  @override
  String? get chatRoomId => _chatRoomId;

  @override
  String get message => _message;

  @override
  MessageType get type => _type;

  @override
  String get senderId => _senderId;

  @override
  String? get receiverId => _receiverId;

  @override
  String get messageId => _messageId;

  @override
  String? get reaction => reactions != null && reactions!.isNotEmpty
      ? reactions!.first.emoji
      : null;

  @override
  String get status => getOverallStatus();

  @override
  int? get giftPoints => _giftPoints;

  @override
  List<String> get deletedBy => _deletedBy;

  @override
  DateTime get timestamp => _timestamp;

  @override
  MediaModel? get media => _media;

  @override
  bool get isPinned => _isPinned ?? false; // Add isPinned implementation

  @override
  bool get isStarred => _isStarred ?? false; // Add isStarred implementation

  // Reply-related properties implementation
  @override
  String? get repliedToMessageId => _repliedToMessageId;

  @override
  String? get repliedMessageText => _repliedMessageText;

  @override
  String? get repliedToSenderId => _repliedToSenderId;

  @override
  MessageType? get repliedToMessageType => _repliedToMessageType;

  @override
  bool get isReply => _isReply == true;

  /// Per-message shared settings snapshot implementation
  @override
  SharedChatSettingsModel? get sharedSettings => _sharedSettings;

  @override
  int? get sharedSettingsVersion => _sharedSettingsVersion;

  // Implement status timestamp methods for group messages
  @override
  bool get hasIndividualStatusTimestamps => false;

  @override
  bool get hasGroupStatusTimestamps => true;

  @override
  MessageStatusTimestamps? get individualStatusTimestamps => null;

  @override
  GroupMessageStatusTimestamps? get groupStatusTimestamps => _statusTimestamps;

  /// Get status timestamps for the group message
  GroupMessageStatusTimestamps? get statusTimestamps => _statusTimestamps;

  /// Get status for a specific member
  String getStatusForMember(String memberId) {
    return memberStatuses[memberId] ?? 'sent';
  }

  /// Get status timestamps for a specific member
  MessageStatusTimestamps? getStatusTimestampsForMember(String memberId) {
    return _statusTimestamps?.memberTimestamps[memberId];
  }

  /// Get all reactions for a specific emoji
  List<MessageReaction> getReactionsForEmoji(String emoji) {
    return reactions?.where((r) => r.emoji == emoji).toList() ?? [];
  }

  /// Get unique emojis with their counts
  Map<String, int> getReactionCounts() {
    final Map<String, int> counts = {};
    if (reactions != null) {
      for (final reaction in reactions!) {
        counts[reaction.emoji] = (counts[reaction.emoji] ?? 0) + 1;
      }
    }
    return counts;
  }

  /// Check if a specific member has reacted with a specific emoji
  bool hasUserReacted(String memberId, String emoji) {
    return reactions?.any((r) => r.userId == memberId && r.emoji == emoji) ??
        false;
  }

  /// Get overall message status (most restrictive status)
  String getOverallStatus() {
    if (memberStatuses.isEmpty) return _status;

    // Priority: failed > sent > delivered > seen
    if (memberStatuses.values.contains('failed')) return 'failed';
    if (memberStatuses.values.contains('sent')) return 'sent';
    if (memberStatuses.values.contains('delivered')) return 'delivered';
    if (memberStatuses.values.every((s) => s == 'seen')) return 'seen';
    return 'delivered';
  }

  /// Get delivery and read statistics for the message
  Map<String, int> getDeliveryStats() {
    final stats = {
      'total': memberStatuses.length,
      'delivered': 0,
      'seen': 0,
      'pending': 0,
      'failed': 0,
    };

    for (final status in memberStatuses.values) {
      switch (status) {
        case 'delivered':
          stats['delivered'] = (stats['delivered'] ?? 0) + 1;
          break;
        case 'seen':
          stats['seen'] = (stats['seen'] ?? 0) + 1;
          break;
        case 'failed':
          stats['failed'] = (stats['failed'] ?? 0) + 1;
          break;
        default:
          stats['pending'] = (stats['pending'] ?? 0) + 1;
          break;
      }
    }

    return stats;
  }
}

/// Represents a reaction on a group message
class MessageReaction {
  final String userId;
  final String emoji;
  final DateTime timestamp;

  MessageReaction({
    required this.userId,
    required this.emoji,
    required this.timestamp,
  });

  static MessageReaction fromJson(String userId, Map<String, dynamic> json) {
    return MessageReaction(
      userId: userId,
      emoji: json['emoji'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'emoji': emoji,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }
}
