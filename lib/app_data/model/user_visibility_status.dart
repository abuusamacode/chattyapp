import 'package:flutter/material.dart';

/// Enumeration for different visibility status types
enum VisibilityStatus {
  systemGenerated,
  doNotDisturb,
  invisible,
  online,
  offline,
  away;

  String get displayName {
    switch (this) {
      case VisibilityStatus.systemGenerated:
        return 'System Generated';
      case VisibilityStatus.doNotDisturb:
        return 'Do Not Disturb';
      case VisibilityStatus.invisible:
        return 'Invisible';
      case VisibilityStatus.online:
        return 'Online';
      case VisibilityStatus.offline:
        return 'Offline';
      case VisibilityStatus.away:
        return 'Away';
    }
  }

  Color get statusColor {
    switch (this) {
      case VisibilityStatus.systemGenerated:
        return const Color(0xFF388E3C); // Green
      case VisibilityStatus.doNotDisturb:
        return const Color(0xFFD32F2F); // Red
      case VisibilityStatus.invisible:
        return const Color(0xFF757575); // Grey
      case VisibilityStatus.online:
        return const Color(0xFF388E3C); // Green
      case VisibilityStatus.offline:
        return const Color(0xFF757575); // Grey
      case VisibilityStatus.away:
        return const Color(0xFFFF9800); // Orange
    }
  }

  static VisibilityStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'system_generated':
      case 'systemgenerated':
        return VisibilityStatus.systemGenerated;
      case 'do_not_disturb':
      case 'donotdisturb':
        return VisibilityStatus.doNotDisturb;
      case 'invisible':
        return VisibilityStatus.invisible;
      case 'online':
        return VisibilityStatus.online;
      case 'offline':
        return VisibilityStatus.offline;
      case 'away':
        return VisibilityStatus.away;
      default:
        return VisibilityStatus.systemGenerated;
    }
  }

  @override
  String toString() {
    switch (this) {
      case VisibilityStatus.systemGenerated:
        return 'system_generated';
      case VisibilityStatus.doNotDisturb:
        return 'do_not_disturb';
      case VisibilityStatus.invisible:
        return 'invisible';
      case VisibilityStatus.online:
        return 'online';
      case VisibilityStatus.offline:
        return 'offline';
      case VisibilityStatus.away:
        return 'away';
    }
  }
}

/// Model for user visibility settings
class UserVisibilityModel {
  final VisibilityStatus currentStatus;
  final Map<String, VisibilityStatus> contactListVisibility;
  final List<String> selectedContactLists;
  final DateTime lastUpdated;
  final bool isAutoStatus; // For system generated status

  const UserVisibilityModel({
    required this.currentStatus,
    required this.contactListVisibility,
    required this.selectedContactLists,
    required this.lastUpdated,
    this.isAutoStatus = false,
  });

  factory UserVisibilityModel.initial() {
    return UserVisibilityModel(
      currentStatus: VisibilityStatus.systemGenerated,
      contactListVisibility: {},
      selectedContactLists: ['My Contacts'],
      lastUpdated: DateTime.now(),
      isAutoStatus: true,
    );
  }

  factory UserVisibilityModel.fromJson(Map<String, dynamic> json) {
    return UserVisibilityModel(
      currentStatus: VisibilityStatus.fromString(
          json['currentStatus'] ?? 'system_generated'),
      contactListVisibility: Map<String, VisibilityStatus>.from(
        (json['contactListVisibility'] as Map<String, dynamic>? ?? {}).map(
          (key, value) => MapEntry(key, VisibilityStatus.fromString(value)),
        ),
      ),
      selectedContactLists:
          List<String>.from(json['selectedContactLists'] ?? ['My Contacts']),
      lastUpdated:
          DateTime.fromMillisecondsSinceEpoch(json['lastUpdated'] ?? 0),
      isAutoStatus: json['isAutoStatus'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentStatus': currentStatus.toString(),
      'contactListVisibility': contactListVisibility.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
      'selectedContactLists': selectedContactLists,
      'lastUpdated': lastUpdated.millisecondsSinceEpoch,
      'isAutoStatus': isAutoStatus,
    };
  }

  UserVisibilityModel copyWith({
    VisibilityStatus? currentStatus,
    Map<String, VisibilityStatus>? contactListVisibility,
    List<String>? selectedContactLists,
    DateTime? lastUpdated,
    bool? isAutoStatus,
  }) {
    return UserVisibilityModel(
      currentStatus: currentStatus ?? this.currentStatus,
      contactListVisibility:
          contactListVisibility ?? this.contactListVisibility,
      selectedContactLists: selectedContactLists ?? this.selectedContactLists,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isAutoStatus: isAutoStatus ?? this.isAutoStatus,
    );
  }

  /// Get the visibility status for a specific contact list
  VisibilityStatus getStatusForContactList(String contactList) {
    return contactListVisibility[contactList] ?? VisibilityStatus.invisible;
  }

  /// Check if the user is visible to a specific contact list
  bool isVisibleToContactList(String contactList) {
    final status = getStatusForContactList(contactList);
    return status != VisibilityStatus.invisible;
  }
}

/// Contact list model for visibility management
class ContactListModel {
  final String id;
  final String name;
  final List<String> contactIds;
  final DateTime createdAt;
  final bool isDefault;

  const ContactListModel({
    required this.id,
    required this.name,
    required this.contactIds,
    required this.createdAt,
    this.isDefault = false,
  });

  factory ContactListModel.fromJson(Map<String, dynamic> json) {
    return ContactListModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      contactIds: List<String>.from(json['contactIds'] ?? []),
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] ?? 0),
      isDefault: json['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'contactIds': contactIds,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'isDefault': isDefault,
    };
  }

  ContactListModel copyWith({
    String? id,
    String? name,
    List<String>? contactIds,
    DateTime? createdAt,
    bool? isDefault,
  }) {
    return ContactListModel(
      id: id ?? this.id,
      name: name ?? this.name,
      contactIds: contactIds ?? this.contactIds,
      createdAt: createdAt ?? this.createdAt,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
