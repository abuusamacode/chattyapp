import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';

/// Data class to hold reply information
class ReplyState {
  final BaseMessage? repliedMessage;
  final String? repliedToUserName;
  final bool isGroup;

  const ReplyState({
    this.repliedMessage,
    this.repliedToUserName,
    this.isGroup = false,
  });

  bool get isReplying => repliedMessage != null;

  ReplyState copyWith({
    BaseMessage? repliedMessage,
    String? repliedToUserName,
    bool? isGroup,
  }) {
    return ReplyState(
      repliedMessage: repliedMessage,
      repliedToUserName: repliedToUserName ?? this.repliedToUserName,
      isGroup: isGroup ?? this.isGroup,
    );
  }

  ReplyState clear() {
    return const ReplyState();
  }
}

/// Provider to manage reply state
class ReplyStateNotifier extends StateNotifier<ReplyState> {
  ReplyStateNotifier() : super(const ReplyState());

  void setReply({
    required BaseMessage message,
    required String userName,
    bool isGroup = false,
  }) {
    state = ReplyState(
      repliedMessage: message,
      repliedToUserName: userName,
      isGroup: isGroup,
    );
  }

  void clearReply() {
    state = const ReplyState();
  }
}

/// Provider instance for managing reply state
final replyStateProvider =
    StateNotifierProvider<ReplyStateNotifier, ReplyState>(
  (ref) => ReplyStateNotifier(),
);
