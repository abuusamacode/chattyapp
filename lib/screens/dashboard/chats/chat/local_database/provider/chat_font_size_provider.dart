import 'package:flutter_riverpod/flutter_riverpod.dart';

// State notifier for managing font size per chat room
class ChatFontSizeNotifier extends StateNotifier<Map<String, double>> {
  ChatFontSizeNotifier() : super({});

  void updateFontSize(String chatRoomId, double fontSize) {
    state = {...state, chatRoomId: fontSize};
  }

  double? getFontSize(String chatRoomId) {
    return state[chatRoomId];
  }

  void removeChatRoom(String chatRoomId) {
    final newState = Map<String, double>.from(state);
    newState.remove(chatRoomId);
    state = newState;
  }
}

// Provider for the font size state notifier
final chatFontSizeProvider =
    StateNotifierProvider<ChatFontSizeNotifier, Map<String, double>>((ref) {
  return ChatFontSizeNotifier();
});

// Family provider to get font size for a specific chat room
final chatFontSizePerRoomProvider =
    Provider.family<double?, String>((ref, chatRoomId) {
  final fontSizeMap = ref.watch(chatFontSizeProvider);
  return fontSizeMap[chatRoomId];
});
