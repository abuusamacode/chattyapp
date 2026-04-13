import 'package:flutter/foundation.dart';

import '../../../core/logging/app_logger.dart';

/// Validation result for analytics events
class EventValidationResult {
  final bool isValid;
  final List<String> errors;

  const EventValidationResult({
    required this.isValid,
    required this.errors,
  });

  EventValidationResult.valid() : this(isValid: true, errors: const []);
  EventValidationResult.invalid(List<String> errors)
      : this(isValid: false, errors: errors);
}

/// Parameter definition for event schema
class ParameterDefinition {
  final String name;
  final Type type;
  final bool required;
  final String? description;
  final List<Object>? allowedValues;

  const ParameterDefinition({
    required this.name,
    required this.type,
    this.required = false,
    this.description,
    this.allowedValues,
  });
}

/// Event definition for schema validation
class EventDefinition {
  final String name;
  final String domain;
  final String description;
  final List<ParameterDefinition> parameters;

  const EventDefinition({
    required this.name,
    required this.domain,
    required this.description,
    required this.parameters,
  });
}

/// Registry for analytics event schemas and validation
class EventSchemaRegistry {
  EventSchemaRegistry._internal();
  static final EventSchemaRegistry instance = EventSchemaRegistry._internal();

  final Map<String, EventDefinition> _eventDefinitions = {};
  bool _isInitialized = false;

  /// Initialize the schema registry with predefined events
  void initialize() {
    if (_isInitialized) return;

    _registerCoreEvents();
    _isInitialized = true;
    AppLogger.instance.i(
        'Event schema registry initialized with ${_eventDefinitions.length} events');
  }

  /// Register a new event definition
  void registerEvent(EventDefinition eventDefinition) {
    // Ensure every event has an explicit event_timestamp parameter (ms since epoch)
    final hasTimestamp =
        eventDefinition.parameters.any((p) => p.name == 'event_timestamp');

    final params = List<ParameterDefinition>.from(eventDefinition.parameters);
    if (!hasTimestamp) {
      params.add(ParameterDefinition(
          name: 'event_timestamp',
          type: int,
          required: true,
          description: 'Event timestamp (ms since epoch)'));
    }

    final toRegister = EventDefinition(
      name: eventDefinition.name,
      domain: eventDefinition.domain,
      description: eventDefinition.description,
      parameters: params,
    );

    _eventDefinitions[toRegister.name] = toRegister;
    AppLogger.instance.d('Registered event: ${toRegister.name}');
  }

  /// Get event definition by name
  EventDefinition? getEventDefinition(String eventName) {
    return _eventDefinitions[eventName];
  }

  /// Get all events for a domain
  List<EventDefinition> getEventsForDomain(String domain) {
    return _eventDefinitions.values
        .where((event) => event.domain == domain)
        .toList();
  }

  /// Get all registered events
  List<EventDefinition> getAllEvents() {
    return _eventDefinitions.values.toList();
  }

  /// Validate an event and its parameters
  EventValidationResult validateEvent(
      String eventName, Map<String, Object?>? parameters) {
    final definition = _eventDefinitions[eventName];
    if (definition == null) {
      // Allow unknown events but log a warning in debug mode
      if (kDebugMode) {
        AppLogger.instance.w('Unknown event: $eventName');
      }
      return EventValidationResult.valid();
    }

    final errors = <String>[];

    // Check required parameters
    for (final paramDef in definition.parameters.where((p) => p.required)) {
      if (parameters == null || !parameters.containsKey(paramDef.name)) {
        errors.add('Required parameter missing: ${paramDef.name}');
      }
    }

    // Validate parameter types and values
    if (parameters != null) {
      for (final entry in parameters.entries) {
        final paramDef =
            definition.parameters.where((p) => p.name == entry.key).firstOrNull;

        if (paramDef != null) {
          final validationError = _validateParameter(paramDef, entry.value);
          if (validationError != null) {
            errors.add(validationError);
          }
        }
      }
    }

    return errors.isEmpty
        ? EventValidationResult.valid()
        : EventValidationResult.invalid(errors);
  }

  /// Validate a single parameter
  String? _validateParameter(ParameterDefinition paramDef, Object? value) {
    if (value == null) {
      return paramDef.required
          ? 'Parameter ${paramDef.name} is required'
          : null;
    }

    // Type validation
    if (paramDef.type == String && value is! String) {
      return 'Parameter ${paramDef.name} must be a String';
    }
    if (paramDef.type == int && value is! int) {
      return 'Parameter ${paramDef.name} must be an int';
    }
    if (paramDef.type == double && value is! double && value is! int) {
      return 'Parameter ${paramDef.name} must be a number';
    }
    if (paramDef.type == bool && value is! bool) {
      return 'Parameter ${paramDef.name} must be a bool';
    }

    // Allowed values validation
    if (paramDef.allowedValues != null &&
        !paramDef.allowedValues!.contains(value)) {
      return 'Parameter ${paramDef.name} has invalid value: $value';
    }

    return null;
  }

  /// Register core events for all domains
  void _registerCoreEvents() {
    // Auth domain events
    _registerAuthEvents();
    // Payment domain events
    _registerPaymentEvents();
    // Subscription domain events
    _registerSubscriptionEvents();
    // Call domain events
    _registerCallEvents();
    // Messaging domain events
    _registerMessagingEvents();
    // Tutorial domain events
    _registerTutorialEvents();
    // Support domain events
    _registerSupportEvents();
    // Bug domain events
    _registerBugEvents();
    // Feature suggestion domain events
    _registerFeatureSuggestionEvents();
    // Gifts domain events
    _registerGiftEvents();
    // Contest domain events
    _registerContestEvents();
    // Referral & Points domain events
    _registerReferralEvents();
    _registerPointsEvents();
    // Session and auth-related metrics
    _registerSessionEvents();
    // App lifecycle events
    _registerAppLifecycleEvents();
    // User engagement tracking (Phase 5)
    _registerEngagementEvents();
    // Notification events
    _registerNotificationEvents();
    // Group usage events
    _registerGroupEvents();
    // Revenue and finance events
    _registerRevenueEvents();
  }

  void _registerContestEvents() {
    registerEvent(EventDefinition(
      name: 'contest_profile_created',
      domain: 'contest',
      description: 'User created contest profile',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'country', type: String),
        ParameterDefinition(name: 'created_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'contest_participation',
      domain: 'contest',
      description: 'User joined a contest',
      parameters: [
        ParameterDefinition(name: 'contest_id', type: String, required: true),
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'country', type: String),
        ParameterDefinition(name: 'joined_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'contest_winners_selected',
      domain: 'contest',
      description: 'Winners selected for a contest',
      parameters: [
        ParameterDefinition(name: 'contest_id', type: String, required: true),
        ParameterDefinition(name: 'winner_count', type: int),
        ParameterDefinition(name: 'region', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'contest_reward_distributed',
      domain: 'contest',
      description: 'Reward distributed to a contest winner',
      parameters: [
        ParameterDefinition(name: 'contest_id', type: String, required: true),
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'amount', type: double, required: true),
        ParameterDefinition(name: 'currency', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'contest_gift_sent',
      domain: 'contest',
      description: 'Gift sent within a contest',
      parameters: [
        ParameterDefinition(name: 'contest_id', type: String, required: true),
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'gift_type', type: String, required: true),
        ParameterDefinition(name: 'amount', type: double),
      ],
    ));
  }

  void _registerReferralEvents() {
    registerEvent(EventDefinition(
      name: 'referral_invited',
      domain: 'referral',
      description: 'A referral invite was created',
      parameters: [
        ParameterDefinition(name: 'referrer_id', type: String, required: true),
        ParameterDefinition(name: 'referral_code', type: String),
        ParameterDefinition(name: 'channel', type: String),
        ParameterDefinition(name: 'invited_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'referral_joined',
      domain: 'referral',
      description: 'A referred user joined',
      parameters: [
        ParameterDefinition(name: 'referrer_id', type: String, required: true),
        ParameterDefinition(name: 'referred_user_id', type: String),
        ParameterDefinition(name: 'bonus_amount', type: double),
        ParameterDefinition(name: 'bonus_currency', type: String),
        ParameterDefinition(name: 'joined_at', type: int),
      ],
    ));
  }

  void _registerPointsEvents() {
    registerEvent(EventDefinition(
      name: 'points_purchased',
      domain: 'points',
      description: 'User purchased points',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'amount', type: double, required: true),
        ParameterDefinition(name: 'currency', type: String),
        ParameterDefinition(name: 'points', type: int),
        ParameterDefinition(name: 'purchased_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'points_withdrawn',
      domain: 'points',
      description: 'User withdrew points for cash',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'amount', type: double, required: true),
        ParameterDefinition(name: 'status', type: String),
        ParameterDefinition(name: 'withdrawn_at', type: int),
        ParameterDefinition(name: 'withdrawal_method', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'points_transaction',
      domain: 'points',
      description: 'Generic points transaction',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(
            name: 'transaction_type', type: String, required: true),
        ParameterDefinition(name: 'amount', type: double, required: true),
        ParameterDefinition(name: 'transaction_at', type: int),
      ],
    ));
  }

  void _registerSessionEvents() {
    registerEvent(EventDefinition(
      name: 'session_started',
      domain: 'session',
      description: 'User session started',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'started_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'session_ended',
      domain: 'session',
      description: 'User session ended',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(
            name: 'duration_seconds', type: int, required: true),
        ParameterDefinition(name: 'ended_at', type: int),
      ],
    ));
  }

  void _registerAppLifecycleEvents() {
    registerEvent(EventDefinition(
      name: 'app_opened',
      domain: 'app_lifecycle',
      description: 'App brought to foreground or launched',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'opened_at', type: int, required: true),
        ParameterDefinition(name: 'session_id', type: String, required: true),
        ParameterDefinition(
            name: 'previous_state',
            type: String), // 'background', 'closed', 'fresh_install'
      ],
    ));

    registerEvent(EventDefinition(
      name: 'app_backgrounded',
      domain: 'app_lifecycle',
      description: 'App moved to background',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'backgrounded_at', type: int, required: true),
        ParameterDefinition(name: 'session_id', type: String),
        ParameterDefinition(name: 'session_duration_seconds', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'app_closed',
      domain: 'app_lifecycle',
      description: 'App terminated by system or user',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'closed_at', type: int, required: true),
        ParameterDefinition(name: 'session_id', type: String),
      ],
    ));
  }

  void _registerEngagementEvents() {
    // Screen view duration tracking
    registerEvent(EventDefinition(
      name: 'screen_view_started',
      domain: 'engagement',
      description: 'User entered a screen',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'screen_name', type: String, required: true),
        ParameterDefinition(name: 'screen_class', type: String),
        ParameterDefinition(name: 'session_id', type: String),
        ParameterDefinition(name: 'started_at', type: int, required: true),
        ParameterDefinition(name: 'previous_screen', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'screen_view_ended',
      domain: 'engagement',
      description: 'User exited a screen',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'screen_name', type: String, required: true),
        ParameterDefinition(name: 'screen_class', type: String),
        ParameterDefinition(name: 'session_id', type: String),
        ParameterDefinition(name: 'ended_at', type: int, required: true),
        ParameterDefinition(
            name: 'duration_seconds', type: int, required: true),
        ParameterDefinition(name: 'next_screen', type: String),
        ParameterDefinition(name: 'interaction_count', type: int),
      ],
    ));

    // Feature interaction tracking
    registerEvent(EventDefinition(
      name: 'feature_interaction',
      domain: 'engagement',
      description: 'User interacted with a feature',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'feature_name', type: String, required: true),
        ParameterDefinition(
            name: 'interaction_type',
            type: String,
            required: true,
            allowedValues: [
              'tap',
              'swipe',
              'long_press',
              'drag',
              'scroll',
              'input',
              'toggle',
              'search'
            ]),
        ParameterDefinition(name: 'screen_name', type: String),
        ParameterDefinition(name: 'session_id', type: String),
        ParameterDefinition(name: 'interacted_at', type: int, required: true),
        ParameterDefinition(name: 'feature_context', type: String),
        ParameterDefinition(name: 'interaction_value', type: String),
      ],
    ));

    // Session quality metrics
    registerEvent(EventDefinition(
      name: 'session_quality',
      domain: 'engagement',
      description: 'Quality metrics for a completed session',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'session_id', type: String, required: true),
        ParameterDefinition(
            name: 'duration_seconds', type: int, required: true),
        ParameterDefinition(
            name: 'screen_views_count', type: int, required: true),
        ParameterDefinition(
            name: 'interactions_count', type: int, required: true),
        ParameterDefinition(name: 'unique_screens_count', type: int),
        ParameterDefinition(name: 'error_count', type: int),
        ParameterDefinition(name: 'crash_occurred', type: bool),
        ParameterDefinition(
            name: 'quality_score', type: double), // Calculated score 0-100
        ParameterDefinition(name: 'recorded_at', type: int, required: true),
      ],
    ));

    // Daily active user ping
    registerEvent(EventDefinition(
      name: 'dau_ping',
      domain: 'engagement',
      description: 'Daily active user tracking (one per user per day)',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'date', type: String, required: true),
        ParameterDefinition(name: 'ping_timestamp', type: int, required: true),
        ParameterDefinition(name: 'session_count', type: int),
        ParameterDefinition(name: 'first_session_today', type: bool),
        ParameterDefinition(name: 'user_type', type: String),
        ParameterDefinition(name: 'platform', type: String),
      ],
    ));
  }

  void _registerNotificationEvents() {
    registerEvent(EventDefinition(
      name: 'notification_sent',
      domain: 'notification',
      description: 'Notification was sent',
      parameters: [
        ParameterDefinition(
            name: 'notification_type', type: String, required: true),
        ParameterDefinition(name: 'target_count', type: int),
        ParameterDefinition(name: 'plan', type: String),
        ParameterDefinition(name: 'sent_at', type: int),
        ParameterDefinition(
            name: 'platform',
            type: String,
            allowedValues: ['ios', 'android', 'web']),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'notification_opened',
      domain: 'notification',
      description: 'User opened notification',
      parameters: [
        ParameterDefinition(
            name: 'notification_id', type: String, required: true),
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'opened_at', type: int),
      ],
    ));

    // Server-side events for notification delivery tracking
    registerEvent(EventDefinition(
      name: 'notification_delivered',
      domain: 'notification',
      description:
          'Notification was successfully delivered (server-side canonical)',
      parameters: [
        ParameterDefinition(
            name: 'notification_id', type: String, required: true),
        ParameterDefinition(
            name: 'platform',
            type: String,
            required: true,
            allowedValues: ['ios', 'android', 'web']),
        ParameterDefinition(name: 'delivered_at', type: int, required: true),
        ParameterDefinition(name: 'user_id', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'notification_failed',
      domain: 'notification',
      description: 'Notification delivery failed (server-side canonical)',
      parameters: [
        ParameterDefinition(
            name: 'notification_id', type: String, required: true),
        ParameterDefinition(
            name: 'platform',
            type: String,
            required: true,
            allowedValues: ['ios', 'android', 'web']),
        ParameterDefinition(
            name: 'failure_reason', type: String, required: true),
        ParameterDefinition(name: 'failed_at', type: int, required: true),
        ParameterDefinition(name: 'user_id', type: String),
      ],
    ));
  }

  void _registerGroupEvents() {
    registerEvent(EventDefinition(
      name: 'group_created',
      domain: 'group',
      description: 'Group was created',
      parameters: [
        ParameterDefinition(name: 'group_id', type: String, required: true),
        ParameterDefinition(name: 'creator_id', type: String, required: true),
        ParameterDefinition(name: 'initial_size', type: int),
        ParameterDefinition(name: 'created_at', type: int),
        ParameterDefinition(name: 'group_name', type: String),
        ParameterDefinition(name: 'group_type', type: String),
        ParameterDefinition(name: 'region', type: String),
        ParameterDefinition(name: 'country', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'group_message_sent',
      domain: 'group',
      description: 'Message sent in group',
      parameters: [
        ParameterDefinition(name: 'group_id', type: String, required: true),
        ParameterDefinition(name: 'message_type', type: String, required: true),
        ParameterDefinition(name: 'message_count', type: int),
      ],
    ));

    // Group membership tracking events
    registerEvent(EventDefinition(
      name: 'group_member_added',
      domain: 'group',
      description: 'Member was added to a group',
      parameters: [
        ParameterDefinition(name: 'group_id', type: String, required: true),
        ParameterDefinition(name: 'member_id', type: String, required: true),
        ParameterDefinition(name: 'added_by', type: String, required: true),
        ParameterDefinition(name: 'added_at', type: int, required: true),
        ParameterDefinition(name: 'member_count', type: int),
        ParameterDefinition(
            name: 'member_role',
            type: String,
            allowedValues: ['admin', 'moderator', 'member']),
        ParameterDefinition(name: 'region', type: String),
        ParameterDefinition(name: 'country', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'group_member_removed',
      domain: 'group',
      description: 'Member was removed from a group',
      parameters: [
        ParameterDefinition(name: 'group_id', type: String, required: true),
        ParameterDefinition(name: 'member_id', type: String, required: true),
        ParameterDefinition(name: 'removed_by', type: String, required: true),
        ParameterDefinition(name: 'removed_at', type: int, required: true),
        ParameterDefinition(name: 'member_count', type: int),
        ParameterDefinition(
            name: 'removal_reason',
            type: String,
            allowedValues: ['kicked', 'left', 'banned', 'admin_action']),
        ParameterDefinition(name: 'region', type: String),
        ParameterDefinition(name: 'country', type: String),
      ],
    ));
  }

  void _registerRevenueEvents() {
    registerEvent(EventDefinition(
      name: 'revenue_recorded',
      domain: 'finance',
      description: 'Revenue recorded for the platform',
      parameters: [
        ParameterDefinition(name: 'amount', type: double, required: true),
        ParameterDefinition(name: 'currency', type: String, required: true),
        ParameterDefinition(name: 'source', type: String),
        ParameterDefinition(name: 'plan_id', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'profit_reported',
      domain: 'finance',
      description: 'Periodic profit metric reported',
      parameters: [
        ParameterDefinition(name: 'period', type: String, required: true),
        ParameterDefinition(name: 'net_profit', type: double),
        ParameterDefinition(name: 'operating_costs', type: double),
      ],
    ));

    // Operating cost breakdown items (to support Operating Costs Breakdown & analysis)
    registerEvent(EventDefinition(
      name: 'operating_cost_recorded',
      domain: 'finance',
      description: 'A single operating cost item was recorded',
      parameters: [
        ParameterDefinition(name: 'category', type: String, required: true),
        ParameterDefinition(name: 'amount', type: double, required: true),
        ParameterDefinition(name: 'currency', type: String),
        ParameterDefinition(name: 'period', type: String),
      ],
    ));

    // Payouts / withdrawals (covers Contest Finance withdrawal payouts & similar)
    registerEvent(EventDefinition(
      name: 'withdrawal_payout',
      domain: 'finance',
      description: 'A payout/withdrawal was issued to a user',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'amount', type: double, required: true),
        ParameterDefinition(name: 'currency', type: String, required: true),
        ParameterDefinition(name: 'payout_method', type: String),
        ParameterDefinition(name: 'status', type: String),
        ParameterDefinition(name: 'payout_type', type: String, allowedValues: [
          'contest_winnings',
          'points_withdrawal',
          'referral_bonus'
        ]),
        ParameterDefinition(name: 'contest_id', type: String),
        ParameterDefinition(name: 'payout_at', type: int),
      ],
    ));
  }

  void _registerAuthEvents() {
    registerEvent(EventDefinition(
      name: 'login_success',
      domain: 'auth',
      description: 'User successfully logged in',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'method', type: String, required: true),
        ParameterDefinition(name: 'user_type', type: String),
        ParameterDefinition(name: 'logged_in_at', type: int),
        ParameterDefinition(name: 'attempt_number', type: int),
        ParameterDefinition(name: 'session_id', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'login_failed',
      domain: 'auth',
      description: 'User login attempt failed',
      parameters: [
        ParameterDefinition(name: 'method', type: String, required: true),
        ParameterDefinition(name: 'error_code', type: String, required: true),
        ParameterDefinition(name: 'error_message', type: String),
        ParameterDefinition(name: 'failed_at', type: int),
        ParameterDefinition(name: 'attempt_number', type: int),
        ParameterDefinition(name: 'session_id', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'signup',
      domain: 'auth',
      description: 'User signed up for an account',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'method', type: String, required: true),
        ParameterDefinition(name: 'user_type', type: String),
        ParameterDefinition(name: 'signed_up_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'logout',
      domain: 'auth',
      description: 'User logged out',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'session_duration', type: int),
        ParameterDefinition(name: 'logged_out_at', type: int),
      ],
    ));

    // 2FA and security related events
    registerEvent(EventDefinition(
      name: '2fa_enabled',
      domain: 'auth',
      description: 'User enabled two-factor authentication',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'method', type: String),
        ParameterDefinition(name: 'enabled_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: '2fa_disabled',
      domain: 'auth',
      description: 'User disabled two-factor authentication',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'method', type: String),
        ParameterDefinition(name: 'disabled_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'account_lockout',
      domain: 'auth',
      description:
          'Account locked due to suspicious activity or failed attempts',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'lockout_duration_seconds', type: int),
        ParameterDefinition(name: 'reason', type: String),
        ParameterDefinition(name: 'locked_at', type: int),
        ParameterDefinition(name: 'lockout_expires_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'password_reset_requested',
      domain: 'auth',
      description: 'User requested password reset',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'request_method', type: String),
        ParameterDefinition(name: 'requested_at', type: int),
      ],
    ));

    // Server-side security lifecycle events
    registerEvent(EventDefinition(
      name: 'account_lockout_released',
      domain: 'auth',
      description: 'Account lockout was released (server-side canonical)',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'released_at', type: int, required: true),
        ParameterDefinition(
            name: 'release_method',
            type: String,
            required: true,
            allowedValues: ['automatic', 'manual_admin', 'manual_user']),
        ParameterDefinition(name: 'lockout_duration', type: int),
        ParameterDefinition(name: 'released_by', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'password_reset_completed',
      domain: 'auth',
      description:
          'Password reset was successfully completed (server-side canonical)',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'completed_at', type: int, required: true),
        ParameterDefinition(
            name: 'reset_method',
            type: String,
            required: true,
            allowedValues: ['email', 'sms', 'admin']),
        ParameterDefinition(name: 'previous_password_age', type: int),
      ],
    ));
  }

  void _registerPaymentEvents() {
    registerEvent(EventDefinition(
      name: 'payment_initiated',
      domain: 'payment',
      description: 'Payment process started',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'amount', type: double, required: true),
        ParameterDefinition(name: 'currency', type: String, required: true),
        ParameterDefinition(
            name: 'payment_method', type: String, required: true),
        ParameterDefinition(name: 'transaction_id', type: String),
        ParameterDefinition(name: 'initiated_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'payment_success',
      domain: 'payment',
      description: 'Payment completed successfully',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'amount', type: double, required: true),
        ParameterDefinition(name: 'currency', type: String, required: true),
        ParameterDefinition(
            name: 'payment_method', type: String, required: true),
        ParameterDefinition(
            name: 'transaction_id', type: String, required: true),
        ParameterDefinition(
            name: 'revenue_category',
            type: String,
            allowedValues: [
              'subscription',
              'points',
              'contest',
              'gift',
              'other'
            ]),
        ParameterDefinition(name: 'completed_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'payment_failed',
      domain: 'payment',
      description: 'Payment failed',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'amount', type: double, required: true),
        ParameterDefinition(name: 'currency', type: String, required: true),
        ParameterDefinition(
            name: 'payment_method', type: String, required: true),
        ParameterDefinition(name: 'error_code', type: String, required: true),
        ParameterDefinition(name: 'error_message', type: String),
        ParameterDefinition(name: 'failed_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'refund_issued',
      domain: 'payment',
      description: 'Refund was issued',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'amount', type: double, required: true),
        ParameterDefinition(name: 'currency', type: String, required: true),
        ParameterDefinition(
            name: 'transaction_id', type: String, required: true),
        ParameterDefinition(name: 'reason', type: String),
        ParameterDefinition(
            name: 'refund_type',
            type: String,
            allowedValues: ['subscription', 'points', 'contest', 'gift']),
        ParameterDefinition(name: 'issued_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'payment_method_added',
      domain: 'payment',
      description: 'A new payment method was added by the user',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(
            name: 'payment_method_type', type: String, required: true),
        ParameterDefinition(name: 'is_primary', type: bool),
        ParameterDefinition(name: 'account_provider', type: String),
        ParameterDefinition(name: 'added_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'payment_method_updated',
      domain: 'payment',
      description: 'A payment method was updated',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(
            name: 'payment_method_type', type: String, required: true),
        ParameterDefinition(name: 'is_primary', type: bool),
        ParameterDefinition(name: 'account_provider', type: String),
        ParameterDefinition(name: 'updated_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'payment_method_deleted',
      domain: 'payment',
      description: 'A payment method was deleted',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(
            name: 'payment_method_type', type: String, required: true),
        ParameterDefinition(name: 'was_primary', type: bool),
        ParameterDefinition(name: 'deleted_at', type: int),
      ],
    ));
  }

  void _registerSubscriptionEvents() {
    registerEvent(EventDefinition(
      name: 'subscription_started',
      domain: 'subscription',
      description: 'New subscription started',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'plan_id', type: String, required: true),
        ParameterDefinition(name: 'duration_months', type: int, required: true),
        ParameterDefinition(name: 'amount', type: double, required: true),
        ParameterDefinition(name: 'currency', type: String, required: true),
        ParameterDefinition(name: 'trial_included', type: bool),
        ParameterDefinition(name: 'signup_timestamp', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'subscription_renewed',
      domain: 'subscription',
      description: 'Subscription renewed',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'plan_id', type: String, required: true),
        ParameterDefinition(name: 'duration_months', type: int, required: true),
        ParameterDefinition(name: 'amount', type: double, required: true),
        ParameterDefinition(name: 'currency', type: String, required: true),
        ParameterDefinition(name: 'previous_expiration_date', type: int),
        ParameterDefinition(name: 'renewed_at', type: int),
        ParameterDefinition(name: 'auto_renewal', type: bool),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'subscription_canceled',
      domain: 'subscription',
      description: 'Subscription was canceled',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'plan_id', type: String, required: true),
        ParameterDefinition(name: 'reason', type: String),
        ParameterDefinition(name: 'cancellation_method', type: String),
        ParameterDefinition(name: 'canceled_at', type: int),
        ParameterDefinition(name: 'remaining_days', type: int),
        ParameterDefinition(name: 'refund_requested', type: bool),
      ],
    ));

    // Natural expiration (not explicitly canceled by user)
    registerEvent(EventDefinition(
      name: 'subscription_expired',
      domain: 'subscription',
      description: 'Subscription expired (natural expiration)',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'plan_id', type: String, required: true),
        ParameterDefinition(name: 'expired_at', type: int),
        ParameterDefinition(name: 'duration_months', type: int),
        ParameterDefinition(name: 'renewal_attempted', type: bool),
        ParameterDefinition(name: 'failure_reason', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'subscription_upgraded',
      domain: 'subscription',
      description: 'User upgraded their subscription plan',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'from_plan_id', type: String, required: true),
        ParameterDefinition(name: 'to_plan_id', type: String, required: true),
        ParameterDefinition(name: 'price_difference', type: double),
        ParameterDefinition(name: 'currency', type: String),
        ParameterDefinition(name: 'upgraded_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'subscription_downgraded',
      domain: 'subscription',
      description: 'User downgraded their subscription plan',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'from_plan_id', type: String, required: true),
        ParameterDefinition(name: 'to_plan_id', type: String, required: true),
        ParameterDefinition(name: 'price_difference', type: double),
        ParameterDefinition(name: 'currency', type: String),
        ParameterDefinition(name: 'downgraded_at', type: int),
      ],
    ));
  }

  void _registerCallEvents() {
    registerEvent(EventDefinition(
      name: 'call_started',
      domain: 'call',
      description: 'Call was initiated',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(
            name: 'call_type',
            type: String,
            required: true,
            allowedValues: ['voice', 'video', 'group']),
        ParameterDefinition(name: 'room_id', type: String, required: true),
        ParameterDefinition(name: 'participant_count', type: int),
        ParameterDefinition(name: 'started_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'call_ended',
      domain: 'call',
      description: 'Call ended',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(
            name: 'call_type',
            type: String,
            required: true,
            allowedValues: ['voice', 'video', 'group']),
        ParameterDefinition(name: 'room_id', type: String, required: true),
        ParameterDefinition(
            name: 'duration_seconds', type: int, required: true),
        ParameterDefinition(name: 'end_reason', type: String),
        ParameterDefinition(name: 'ended_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'call_connection_issue',
      domain: 'call',
      description: 'Call connection issue occurred',
      parameters: [
        ParameterDefinition(name: 'room_id', type: String, required: true),
        ParameterDefinition(name: 'issue_type', type: String, required: true),
        ParameterDefinition(name: 'description', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'call_quality',
      domain: 'call',
      description: 'Call quality metrics were reported',
      parameters: [
        ParameterDefinition(name: 'room_id', type: String, required: true),
        ParameterDefinition(
            name: 'quality_rating', type: String, required: true),
        ParameterDefinition(name: 'avg_bitrate', type: int),
        ParameterDefinition(name: 'packet_loss', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'call_invitation_sent',
      domain: 'call',
      description: 'Call invitation was sent',
      parameters: [
        ParameterDefinition(name: 'call_type', type: String, required: true),
        ParameterDefinition(name: 'room_id', type: String, required: true),
        ParameterDefinition(name: 'invitee_count', type: int, required: true),
      ],
    ));
  }

  void _registerMessagingEvents() {
    registerEvent(EventDefinition(
      name: 'message_sent',
      domain: 'messaging',
      description: 'Message was sent',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'room_id', type: String, required: true),
        ParameterDefinition(
            name: 'message_type',
            type: String,
            required: true,
            allowedValues: ['text', 'image', 'video', 'audio', 'file']),
        ParameterDefinition(name: 'message_length', type: int),
        ParameterDefinition(name: 'has_encryption', type: bool),
        ParameterDefinition(name: 'is_group_message', type: bool),
        ParameterDefinition(name: 'sent_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'message_received',
      domain: 'messaging',
      description: 'Message was received',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'room_id', type: String, required: true),
        ParameterDefinition(
            name: 'message_type',
            type: String,
            required: true,
            allowedValues: ['text', 'image', 'video', 'audio', 'file']),
        ParameterDefinition(name: 'delivery_time_ms', type: int),
        ParameterDefinition(name: 'received_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'message_delivered',
      domain: 'messaging',
      description: 'Message was delivered to recipient',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'message_id', type: String, required: true),
        ParameterDefinition(name: 'room_id', type: String, required: true),
        ParameterDefinition(
            name: 'message_type',
            type: String,
            required: true,
            allowedValues: ['text', 'image', 'video', 'audio', 'file']),
        ParameterDefinition(name: 'delivered_at', type: int, required: true),
        ParameterDefinition(name: 'delivery_duration_ms', type: int),
        ParameterDefinition(name: 'is_group_message', type: bool),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'message_read',
      domain: 'messaging',
      description: 'Message was read by recipient',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'message_id', type: String, required: true),
        ParameterDefinition(name: 'room_id', type: String, required: true),
        ParameterDefinition(
            name: 'message_type',
            type: String,
            required: true,
            allowedValues: ['text', 'image', 'video', 'audio', 'file']),
        ParameterDefinition(name: 'read_at', type: int, required: true),
        ParameterDefinition(name: 'time_to_read_ms', type: int),
        ParameterDefinition(name: 'is_group_message', type: bool),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'message_failed',
      domain: 'messaging',
      description: 'Message failed to send',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'message_id', type: String, required: true),
        ParameterDefinition(name: 'room_id', type: String, required: true),
        ParameterDefinition(
            name: 'message_type',
            type: String,
            required: true,
            allowedValues: ['text', 'image', 'video', 'audio', 'file']),
        ParameterDefinition(name: 'error_code', type: String, required: true),
        ParameterDefinition(name: 'error_message', type: String),
        ParameterDefinition(name: 'failed_at', type: int, required: true),
        ParameterDefinition(name: 'retry_count', type: int),
        ParameterDefinition(name: 'is_group_message', type: bool),
      ],
    ));
  }

  void _registerTutorialEvents() {
    registerEvent(EventDefinition(
      name: 'tutorial_opened',
      domain: 'tutorial',
      description: 'Tutorial was opened',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'tutorial_id', type: String, required: true),
        ParameterDefinition(name: 'tutorial_name', type: String),
        ParameterDefinition(name: 'tutorial_category', type: String),
        ParameterDefinition(name: 'opened_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'tutorial_completed',
      domain: 'tutorial',
      description: 'Tutorial was completed',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'tutorial_id', type: String, required: true),
        ParameterDefinition(name: 'step_count', type: int, required: true),
        ParameterDefinition(
            name: 'completion_time_seconds', type: int, required: true),
        ParameterDefinition(name: 'completed_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'tutorial_step_viewed',
      domain: 'tutorial',
      description: 'User viewed a specific tutorial step',
      parameters: [
        ParameterDefinition(name: 'tutorial_id', type: String, required: true),
        ParameterDefinition(name: 'step_number', type: int, required: true),
        ParameterDefinition(name: 'step_name', type: String),
        ParameterDefinition(name: 'viewed_at', type: int, required: true),
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'previous_step', type: int),
        ParameterDefinition(name: 'total_steps', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'tutorial_abandoned',
      domain: 'tutorial',
      description: 'User abandoned tutorial before completion',
      parameters: [
        ParameterDefinition(name: 'tutorial_id', type: String, required: true),
        ParameterDefinition(name: 'last_step', type: int, required: true),
        ParameterDefinition(name: 'abandoned_at', type: int, required: true),
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'time_spent_seconds', type: int),
        ParameterDefinition(name: 'total_steps', type: int),
        ParameterDefinition(name: 'completion_percentage', type: double),
      ],
    ));
  }

  void _registerSupportEvents() {
    registerEvent(EventDefinition(
      name: 'support_ticket_created',
      domain: 'support',
      description: 'Support ticket was created',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'ticket_id', type: String, required: true),
        ParameterDefinition(name: 'category', type: String, required: true),
        ParameterDefinition(name: 'priority', type: String),
        ParameterDefinition(name: 'severity', type: String),
        ParameterDefinition(name: 'created_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'support_ticket_resolved',
      domain: 'support',
      description: 'Support ticket was resolved',
      parameters: [
        ParameterDefinition(name: 'ticket_id', type: String, required: true),
        ParameterDefinition(
            name: 'response_time_hours', type: int, required: true),
        ParameterDefinition(name: 'satisfaction_rating', type: int),
        ParameterDefinition(name: 'resolved_at', type: int),
        ParameterDefinition(name: 'resolver_id', type: String),
      ],
    ));
  }

  void _registerBugEvents() {
    registerEvent(EventDefinition(
      name: 'bug_report_submitted',
      domain: 'bug',
      description: 'Bug report was submitted',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'bug_id', type: String, required: true),
        ParameterDefinition(
            name: 'severity',
            type: String,
            required: true,
            allowedValues: ['low', 'medium', 'high', 'critical']),
        ParameterDefinition(name: 'category', type: String),
        ParameterDefinition(name: 'platform', type: String),
        ParameterDefinition(name: 'app_version', type: String),
        ParameterDefinition(name: 'submitted_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'bug_resolved',
      domain: 'bug',
      description: 'Bug was resolved',
      parameters: [
        ParameterDefinition(name: 'bug_id', type: String, required: true),
        ParameterDefinition(
            name: 'resolution_time_days', type: int, required: true),
        ParameterDefinition(name: 'fix_version', type: String),
        ParameterDefinition(name: 'resolved_at', type: int),
        ParameterDefinition(name: 'resolver_id', type: String),
      ],
    ));
  }

  void _registerFeatureSuggestionEvents() {
    registerEvent(EventDefinition(
      name: 'feature_suggestion_submitted',
      domain: 'feature_suggestion',
      description: 'Feature suggestion was submitted',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'feature_id', type: String, required: true),
        ParameterDefinition(name: 'category', type: String, required: true),
        ParameterDefinition(name: 'priority_score', type: int),
        ParameterDefinition(name: 'title', type: String),
        ParameterDefinition(name: 'submitted_at', type: int),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'feature_voted',
      domain: 'feature_suggestion',
      description: 'User voted on a feature suggestion',
      parameters: [
        ParameterDefinition(name: 'user_id', type: String, required: true),
        ParameterDefinition(name: 'feature_id', type: String, required: true),
        ParameterDefinition(
            name: 'vote_type',
            type: String,
            required: true,
            allowedValues: ['upvote', 'downvote']),
        ParameterDefinition(name: 'current_vote_count', type: int),
        ParameterDefinition(name: 'voted_at', type: int),
      ],
    ));
  }

  void _registerGiftEvents() {
    registerEvent(EventDefinition(
      name: 'gift_sent',
      domain: 'gifts',
      description: 'Gift was sent to another user',
      parameters: [
        ParameterDefinition(name: 'gift_type', type: String, required: true),
        ParameterDefinition(name: 'gift_value', type: double, required: true),
        ParameterDefinition(name: 'currency', type: String, required: true),
        ParameterDefinition(name: 'occasion', type: String),
      ],
    ));

    registerEvent(EventDefinition(
      name: 'gift_received',
      domain: 'gifts',
      description: 'Gift was received by user',
      parameters: [
        ParameterDefinition(name: 'gift_type', type: String, required: true),
        ParameterDefinition(name: 'gift_value', type: double, required: true),
        ParameterDefinition(name: 'currency', type: String, required: true),
        ParameterDefinition(name: 'sender_relationship', type: String),
      ],
    ));
  }
}
