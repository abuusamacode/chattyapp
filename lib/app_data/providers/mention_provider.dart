import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';

/// State for mention autocomplete
class MentionState {
  final bool isActive;
  final String query;
  final List<ContactUserModel> filteredMembers;
  final int mentionStartPosition;

  MentionState({
    required this.isActive,
    required this.query,
    required this.filteredMembers,
    required this.mentionStartPosition,
  });

  MentionState copyWith({
    bool? isActive,
    String? query,
    List<ContactUserModel>? filteredMembers,
    int? mentionStartPosition,
  }) {
    return MentionState(
      isActive: isActive ?? this.isActive,
      query: query ?? this.query,
      filteredMembers: filteredMembers ?? this.filteredMembers,
      mentionStartPosition: mentionStartPosition ?? this.mentionStartPosition,
    );
  }
}

/// Notifier for managing mention state
class MentionNotifier extends StateNotifier<MentionState> {
  MentionNotifier()
      : super(MentionState(
          isActive: false,
          query: '',
          filteredMembers: [],
          mentionStartPosition: -1,
        ));

  /// Update mention state based on text input
  void updateMentionState({
    required String text,
    required int cursorPosition,
    required List<ContactUserModel> groupMembers,
  }) {
    // Find the last @ symbol before cursor position
    int mentionStart = -1;
    for (int i = cursorPosition - 1; i >= 0; i--) {
      if (text[i] == '@') {
        mentionStart = i;
        break;
      }
      // Stop searching if we hit a space (space breaks the mention)
      if (text[i] == ' ') {
        break;
      }
    }

    if (mentionStart == -1) {
      // No active mention
      state = state.copyWith(
        isActive: false,
        query: '',
        filteredMembers: [],
        mentionStartPosition: -1,
      );
      return;
    }

    // Extract the query (text after @ until cursor)
    final query = text.substring(mentionStart + 1, cursorPosition);

    // Check if there's a space in the query (which would break the mention)
    if (query.contains(' ')) {
      state = state.copyWith(
        isActive: false,
        query: '',
        filteredMembers: [],
        mentionStartPosition: -1,
      );
      return;
    }

    // Filter members based on query
    final filtered = groupMembers.where((member) {
      final name = member.name.name.toLowerCase();
      final username = member.username.toLowerCase();
      final queryLower = query.toLowerCase();

      return name.contains(queryLower) || username.contains(queryLower);
    }).toList();

    state = state.copyWith(
      isActive: true,
      query: query,
      filteredMembers: filtered,
      mentionStartPosition: mentionStart,
    );
  }

  /// Clear mention state
  void clearMentionState() {
    state = state.copyWith(
      isActive: false,
      query: '',
      filteredMembers: [],
      mentionStartPosition: -1,
    );
  }

  /// Select a member for mention
  String getMentionReplacement(ContactUserModel member) {
    // Return the mention text to be inserted (username without @ since the @ is already in the text)
    return member.username;
  }
}

/// Provider for mention state
final mentionProvider =
    StateNotifierProvider<MentionNotifier, MentionState>((ref) {
  return MentionNotifier();
});
