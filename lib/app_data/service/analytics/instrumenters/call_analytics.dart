import 'domain_analytics.dart';

/// Analytics instrumenter for call events
class CallAnalytics extends DomainAnalytics {
  CallAnalytics() : super(domain: 'call');

  /// Log call started
  Future<void> logCallStarted({
    required String callType, // 'voice', 'video', 'group'
    required String roomId,
    int? participantCount,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('call_started', parameters: {
      'call_type': callType,
      'room_id': roomId,
      if (participantCount != null) 'participant_count': participantCount,
      ...?additionalParams,
    });
  }

  /// Log call ended
  Future<void> logCallEnded({
    required String callType,
    required String roomId,
    required int durationSeconds,
    String? endReason,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('call_ended', parameters: {
      'call_type': callType,
      'room_id': roomId,
      'duration_seconds': durationSeconds,
      if (endReason != null) 'end_reason': endReason,
      ...?additionalParams,
    });
  }

  /// Log call connection issues
  Future<void> logCallConnectionIssue({
    required String roomId,
    required String issueType,
    String? description,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent(
      'call_connection_issue',
      parameters: {
        'room_id': roomId,
        'issue_type': issueType,
        if (description != null) 'description': description,
        ...?additionalParams,
      },
    );
  }

  /// Log call quality metrics
  Future<void> logCallQuality({
    required String roomId,
    required String qualityRating, // 'excellent', 'good', 'fair', 'poor'
    int? avgBitrate,
    int? packetLoss,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent(
      'call_quality',
      parameters: {
        'room_id': roomId,
        'quality_rating': qualityRating,
        if (avgBitrate != null) 'avg_bitrate': avgBitrate,
        if (packetLoss != null) 'packet_loss': packetLoss,
        ...?additionalParams,
      },
    );
  }

  /// Log call invitation sent
  Future<void> logCallInvitationSent({
    required String callType,
    required String roomId,
    required int inviteeCount,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent(
      'call_invitation_sent',
      parameters: {
        'call_type': callType,
        'room_id': roomId,
        'invitee_count': inviteeCount,
        ...?additionalParams,
      },
    );
  }

  /// Log call invitation response
  Future<void> logCallInvitationResponse({
    required String roomId,
    required String response, // 'accepted', 'declined', 'missed'
    int? responseTimeSeconds,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent(
      'call_invitation_response',
      parameters: {
        'room_id': roomId,
        'response': response,
        if (responseTimeSeconds != null)
          'response_time_seconds': responseTimeSeconds,
        ...?additionalParams,
      },
    );
  }

  /// Log call screen views
  Future<void> logCallScreenView(String screenName,
      {Map<String, Object?>? parameters}) async {
    await logScreenView(
      screenName,
      screenClass: 'CallScreen',
      parameters: parameters,
    );
  }
}
