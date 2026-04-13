/// Model representing a user's typing status in a chat.
///
/// This model is used to track and display typing indicators in real-time
/// for both individual and group chats.
class TypingIndicatorModel {
  /// The user ID of the person who is typing
  final String oderId;

  /// The chat room ID (for 1-on-1) or group ID (for group chats)
  final String chatId;

  /// Whether the user is currently typing
  final bool isTyping;

  /// Timestamp when the typing status was last updated (milliseconds since epoch)
  final int timestamp;

  /// Display name of the typing user (primarily used in group chats)
  final String? displayName;

  const TypingIndicatorModel({
    required this.oderId,
    required this.chatId,
    required this.isTyping,
    required this.timestamp,
    this.displayName,
  });

  /// Creates a TypingIndicatorModel from a Firebase Realtime Database snapshot
  factory TypingIndicatorModel.fromJson(
    Map<dynamic, dynamic> json, {
    required String oderId,
    required String chatId,
  }) {
    return TypingIndicatorModel(
      oderId: oderId,
      chatId: chatId,
      isTyping: json['isTyping'] as bool? ?? false,
      timestamp: json['timestamp'] as int? ?? 0,
      displayName: json['displayName'] as String?,
    );
  }

  /// Converts the model to a JSON map for Firebase Realtime Database
  Map<String, dynamic> toJson() {
    return {
      'isTyping': isTyping,
      'timestamp': timestamp,
      if (displayName != null) 'displayName': displayName,
    };
  }

  /// Check if the typing status has expired (default: 5 seconds)
  bool get isExpired {
    final now = DateTime.now().millisecondsSinceEpoch;
    const expiryDuration = 5000; // 5 seconds
    return (now - timestamp) > expiryDuration;
  }

  /// Check if the typing indicator should be shown
  /// Returns true only if typing is true AND not expired
  bool get shouldShowIndicator => isTyping && !isExpired;

  @override
  String toString() {
    return 'TypingIndicatorModel(oderId: $oderId, chatId: $chatId, isTyping: $isTyping, displayName: $displayName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TypingIndicatorModel &&
        other.oderId == oderId &&
        other.chatId == chatId &&
        other.isTyping == isTyping;
  }

  @override
  int get hashCode => oderId.hashCode ^ chatId.hashCode ^ isTyping.hashCode;
}

/// Represents a user who is currently typing in a group chat
class TypingUser {
  final String oderId;
  final String displayName;
  final int timestamp;

  const TypingUser({
    required this.oderId,
    required this.displayName,
    required this.timestamp,
  });

  factory TypingUser.fromJson(
    Map<dynamic, dynamic> json, {
    required String oderId,
  }) {
    return TypingUser(
      oderId: oderId,
      displayName: json['displayName'] as String? ?? 'Someone',
      timestamp: json['timestamp'] as int? ?? 0,
    );
  }

  /// Check if the typing status has expired (default: 5 seconds)
  bool get isExpired {
    final now = DateTime.now().millisecondsSinceEpoch;
    const expiryDuration = 5000; // 5 seconds
    return (now - timestamp) > expiryDuration;
  }
}
