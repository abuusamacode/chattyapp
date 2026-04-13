import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_status_timestamps.dart';

/// Base interface for chat messages that can be used by both MessageModel and GroupMessageModel
abstract class BaseMessage {
  // Chat context
  String? get chatRoomId;
  String get message;
  MessageType get type;
  String get senderId;
  String? get receiverId;
  String get messageId;
  String? get reaction; // For backward compatibility, may return first reaction
  String get status;
  int? get giftPoints;
  List<String> get deletedBy;
  DateTime get timestamp;
  MediaModel? get media;
  bool get isPinned; // Add isPinned property
  bool get isStarred; // Add isStarred property
  SharedChatSettingsModel?
      get sharedSettings; // Per-message shared settings snapshot
  int? get sharedSettingsVersion; // Version of the shared settings snapshot

  // Reply-related properties
  String? get repliedToMessageId;
  String? get repliedMessageText;
  String? get repliedToSenderId;
  MessageType? get repliedToMessageType;
  bool get isReply;

  // Add polymorphic methods for status timestamps
  bool get hasIndividualStatusTimestamps;
  bool get hasGroupStatusTimestamps;
  MessageStatusTimestamps? get individualStatusTimestamps;
  GroupMessageStatusTimestamps? get groupStatusTimestamps;
}

/// Extension on MessageModel to implement BaseMessage
extension MessageModelBase on MessageModel {
  BaseMessage get asBaseMessage => _MessageModelAdapter(this);
}

/// Helper extension to extract underlying MessageModel from BaseMessage
extension BaseMessageExtraction on BaseMessage {
  /// Get underlying MessageModel if this is a MessageModel adapter, otherwise null
  MessageModel? get asMessageModel {
    if (this is _MessageModelAdapter) {
      return (this as _MessageModelAdapter)._message;
    }
    return null;
  }

  /// Check if this is an individual message (MessageModel wrapped in adapter)
  bool get isIndividualMessage => this is _MessageModelAdapter;

  /// Check if this is a group message (GroupMessageModel directly)
  /// Uses runtimeType name comparison to avoid circular dependency
  bool get isGroupMessage => runtimeType.toString() == 'GroupMessageModel';
}

class _MessageModelAdapter implements BaseMessage {
  final MessageModel _message;

  _MessageModelAdapter(this._message);

  @override
  String? get chatRoomId => _message.chatRoomId;

  @override
  String get message => _message.message;

  @override
  MessageType get type => _message.type;

  @override
  String get senderId => _message.senderId;

  @override
  String? get receiverId => _message.receiverId;

  @override
  String get messageId => _message.messageId;

  @override
  String? get reaction => _message.reaction;

  @override
  String get status => _message.status;

  @override
  int? get giftPoints => _message.giftPoints;

  @override
  List<String> get deletedBy => _message.deletedBy;

  @override
  DateTime get timestamp => _message.timestamp;

  @override
  MediaModel? get media => _message.media;

  @override
  bool get isPinned => _message.isPinned ?? false;

  @override
  bool get isStarred => _message.isStarred ?? false;

  @override
  SharedChatSettingsModel? get sharedSettings => _message.sharedSettings;

  @override
  int? get sharedSettingsVersion => _message.sharedSettingsVersion;

  // Reply-related properties
  @override
  String? get repliedToMessageId => _message.repliedToMessageId;

  @override
  String? get repliedMessageText => _message.repliedMessageText;

  @override
  String? get repliedToSenderId => _message.repliedToSenderId;

  @override
  MessageType? get repliedToMessageType => _message.repliedToMessageType;

  @override
  bool get isReply => _message.isReply == true;

  // Implement status timestamp methods for individual messages
  @override
  bool get hasIndividualStatusTimestamps => true;

  @override
  bool get hasGroupStatusTimestamps => false;

  @override
  MessageStatusTimestamps? get individualStatusTimestamps =>
      _message.statusTimestamps;

  @override
  GroupMessageStatusTimestamps? get groupStatusTimestamps => null;
}
