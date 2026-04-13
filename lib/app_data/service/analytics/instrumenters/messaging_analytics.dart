import 'domain_analytics.dart';

/// Analytics instrumenter for messaging events
class MessagingAnalytics extends DomainAnalytics {
  MessagingAnalytics() : super(domain: 'messaging');

  /// Log message sent
  Future<void> logMessageSent({
    required String roomId,
    required String messageType, // 'text', 'image', 'video', 'audio', 'file'
    int? messageLength,
    bool? hasEncryption,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('message_sent', parameters: {
      'room_id': roomId,
      'message_type': messageType,
      if (messageLength != null) 'message_length': messageLength,
      if (hasEncryption != null) 'has_encryption': hasEncryption,
      ...?additionalParams,
    });
  }

  /// Log message received
  Future<void> logMessageReceived({
    required String roomId,
    required String messageType,
    int? deliveryTimeMs,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('message_received', parameters: {
      'room_id': roomId,
      'message_type': messageType,
      if (deliveryTimeMs != null) 'delivery_time_ms': deliveryTimeMs,
      ...?additionalParams,
    });
  }

  /// Log message delivered to recipient
  Future<void> logMessageDelivered({
    required String messageId,
    required String roomId,
    required String messageType,
    required int deliveredAt,
    int? deliveryDurationMs,
    bool? isGroupMessage,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('message_delivered', parameters: {
      'message_id': messageId,
      'room_id': roomId,
      'message_type': messageType,
      'delivered_at': deliveredAt,
      if (deliveryDurationMs != null)
        'delivery_duration_ms': deliveryDurationMs,
      if (isGroupMessage != null) 'is_group_message': isGroupMessage,
      ...?additionalParams,
    });
  }

  /// Log message read by recipient
  Future<void> logMessageRead({
    required String messageId,
    required String roomId,
    required String messageType,
    required int readAt,
    int? timeToReadMs,
    bool? isGroupMessage,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('message_read', parameters: {
      'message_id': messageId,
      'room_id': roomId,
      'message_type': messageType,
      'read_at': readAt,
      if (timeToReadMs != null) 'time_to_read_ms': timeToReadMs,
      if (isGroupMessage != null) 'is_group_message': isGroupMessage,
      ...?additionalParams,
    });
  }

  /// Log message send failure
  Future<void> logMessageFailed({
    required String messageId,
    required String roomId,
    required String messageType,
    required String errorCode,
    required int failedAt,
    String? errorMessage,
    int? retryCount,
    bool? isGroupMessage,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('message_failed', parameters: {
      'message_id': messageId,
      'room_id': roomId,
      'message_type': messageType,
      'error_code': errorCode,
      'failed_at': failedAt,
      if (errorMessage != null) 'error_message': errorMessage,
      if (retryCount != null) 'retry_count': retryCount,
      if (isGroupMessage != null) 'is_group_message': isGroupMessage,
      ...?additionalParams,
    });
  }

  /// Log message delivery failure (deprecated - use logMessageFailed)
  @Deprecated('Use logMessageFailed instead')
  Future<void> logMessageDeliveryFailed({
    required String roomId,
    required String messageType,
    required String errorCode,
    String? errorMessage,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('message_delivery_failed',
        parameters: {
          'room_id': roomId,
          'message_type': messageType,
          'error_code': errorCode,
          if (errorMessage != null) 'error_message': errorMessage,
          ...?additionalParams,
        },
        bypassValidation: true); // Custom event
  }

  /// Log file attachment
  Future<void> logFileAttachment({
    required String roomId,
    required String fileType,
    required int fileSizeBytes,
    bool? isEncrypted,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('file_attachment',
        parameters: {
          'room_id': roomId,
          'file_type': fileType,
          'file_size_bytes': fileSizeBytes,
          if (isEncrypted != null) 'is_encrypted': isEncrypted,
          ...?additionalParams,
        },
        bypassValidation: true); // Custom event
  }

  /// Log chat room creation
  Future<void> logChatRoomCreated({
    required String roomType, // 'private', 'group'
    int? participantCount,
    bool? hasEncryption,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('chat_room_created',
        parameters: {
          'room_type': roomType,
          if (participantCount != null) 'participant_count': participantCount,
          if (hasEncryption != null) 'has_encryption': hasEncryption,
          ...?additionalParams,
        },
        bypassValidation: true); // Custom event
  }

  /// Log messaging screen views
  Future<void> logMessagingScreenView(String screenName,
      {Map<String, Object?>? parameters}) async {
    await logScreenView(
      screenName,
      screenClass: 'MessagingScreen',
      parameters: parameters,
    );
  }
}
