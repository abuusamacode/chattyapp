import 'package:cloud_firestore/cloud_firestore.dart';

enum ChatFilterType {
  all,
  unread,
  groups,
  archived, // Add archived filter type
  broadcast,
  custom
}

class ChatFilterModel {
  final String id;
  final String name;
  final ChatFilterType type;
  final List<String> includedChatIds; // For custom filters
  final List<String> includedContactIds; // For contact-based filters
  final List<String> includedGroupIds; // For group-based filters
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isDefault; // For built-in filters like "All", "Unread"
  final int orderIndex; // For custom ordering

  ChatFilterModel({
    required this.id,
    required this.name,
    required this.type,
    this.includedChatIds = const [],
    this.includedContactIds = const [],
    this.includedGroupIds = const [],
    required this.createdAt,
    this.updatedAt,
    this.isDefault = false,
    this.orderIndex = 0,
  });

  factory ChatFilterModel.fromJson(Map<String, dynamic> json) {
    return ChatFilterModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: ChatFilterType.values.firstWhere(
        (e) => e.toString() == 'ChatFilterType.${json['type']}',
        orElse: () => ChatFilterType.custom,
      ),
      includedChatIds: List<String>.from(json['includedChatIds'] ?? []),
      includedContactIds: List<String>.from(json['includedContactIds'] ?? []),
      includedGroupIds: List<String>.from(json['includedGroupIds'] ?? []),
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      updatedAt: json['updatedAt'] != null
          ? (json['updatedAt'] as Timestamp).toDate()
          : null,
      isDefault: json['isDefault'] ?? false,
      orderIndex: json['orderIndex'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.toString().split('.').last,
      'includedChatIds': includedChatIds,
      'includedContactIds': includedContactIds,
      'includedGroupIds': includedGroupIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'isDefault': isDefault,
      'orderIndex': orderIndex,
    };
  }

  ChatFilterModel copyWith({
    String? id,
    String? name,
    ChatFilterType? type,
    List<String>? includedChatIds,
    List<String>? includedContactIds,
    List<String>? includedGroupIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDefault,
    int? orderIndex,
  }) {
    return ChatFilterModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      includedChatIds: includedChatIds ?? this.includedChatIds,
      includedContactIds: includedContactIds ?? this.includedContactIds,
      includedGroupIds: includedGroupIds ?? this.includedGroupIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDefault: isDefault ?? this.isDefault,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }

  // Helper methods for filtering logic
  bool shouldIncludeChat({
    required String chatRoomId,
    required String? contactId,
    required String? groupId,
    required bool hasUnreadMessages,
    required bool isGroup,
  }) {
    switch (type) {
      case ChatFilterType.all:
        return true;
      case ChatFilterType.unread:
        return hasUnreadMessages;
      case ChatFilterType.groups:
        return isGroup;
      case ChatFilterType.archived:
        // Implementation for archived chats
        return false; // Placeholder
      case ChatFilterType.broadcast:
        // Implementation for broadcast lists
        return false; // Placeholder
      case ChatFilterType.custom:
        if (includedChatIds.contains(chatRoomId)) return true;
        if (contactId != null && includedContactIds.contains(contactId)) {
          return true;
        }
        if (groupId != null && includedGroupIds.contains(groupId)) return true;
        return false;
    }
  }
}

// Default filters that should be created for every user
List<ChatFilterModel> getDefaultFilters() {
  return [
    ChatFilterModel(
      id: 'filter_all',
      name: 'All',
      type: ChatFilterType.all,
      createdAt: DateTime.now(),
      isDefault: true,
      orderIndex: 0,
    ),
    ChatFilterModel(
      id: 'filter_unread',
      name: 'Unread',
      type: ChatFilterType.unread,
      createdAt: DateTime.now(),
      isDefault: true,
      orderIndex: 1,
    ),
    ChatFilterModel(
      id: 'filter_groups',
      name: 'Groups',
      type: ChatFilterType.groups,
      createdAt: DateTime.now(),
      isDefault: true,
      orderIndex: 2,
    ),
    ChatFilterModel(
      id: 'archive_filter',
      name: 'Archived',
      type: ChatFilterType.archived,
      createdAt: DateTime.now(),
      isDefault: true,
      orderIndex: 3,
    ),
  ];
}
