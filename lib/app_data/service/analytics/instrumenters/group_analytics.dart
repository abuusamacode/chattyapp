import 'domain_analytics.dart';

class GroupAnalytics extends DomainAnalytics {
  GroupAnalytics() : super(domain: 'group');

  Future<void> logGroupCreated({
    required String groupId,
    required String creatorId,
    int? initialSize,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('group_created', parameters: {
      'group_id': groupId,
      'creator_id': creatorId,
      if (initialSize != null) 'initial_size': initialSize,
      ...?additionalParams,
    });
  }

  Future<void> logGroupMessageSent({
    required String groupId,
    required String messageType,
    int? messageCount,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('group_message_sent', parameters: {
      'group_id': groupId,
      'message_type': messageType,
      if (messageCount != null) 'message_count': messageCount,
      ...?additionalParams,
    });
  }

  Future<void> logGroupMemberAdded({
    required String groupId,
    required String memberId,
    required String addedBy,
    String? memberRole,
    int? memberCount,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('group_member_added', parameters: {
      'group_id': groupId,
      'member_id': memberId,
      'added_by': addedBy,
      'added_at': DateTime.now().millisecondsSinceEpoch,
      if (memberRole != null) 'member_role': memberRole,
      if (memberCount != null) 'member_count': memberCount,
      ...?additionalParams,
    });
  }

  Future<void> logGroupMemberRemoved({
    required String groupId,
    required String memberId,
    required String removedBy,
    String? removalReason,
    int? memberCount,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('group_member_removed', parameters: {
      'group_id': groupId,
      'member_id': memberId,
      'removed_by': removedBy,
      'removed_at': DateTime.now().millisecondsSinceEpoch,
      if (removalReason != null) 'removal_reason': removalReason,
      if (memberCount != null) 'member_count': memberCount,
      ...?additionalParams,
    });
  }
}
