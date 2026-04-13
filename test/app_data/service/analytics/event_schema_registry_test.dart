import 'package:flutter_test/flutter_test.dart';
import 'package:chattik/app_data/service/analytics/event_schema_registry.dart';

void main() {
  group('EventSchemaRegistry - Phase 1 Parameter Updates', () {
    late EventSchemaRegistry registry;

    setUp(() {
      registry = EventSchemaRegistry.instance;
      registry.initialize();
    });

    group('Subscription Events', () {
      test('subscription_started has required user_id parameter', () {
        final definition = registry.getEventDefinition('subscription_started');
        expect(definition, isNotNull);

        final userIdParam = definition!.parameters.firstWhere(
          (p) => p.name == 'user_id',
          orElse: () => throw Exception('user_id parameter not found'),
        );
        expect(userIdParam.required, isTrue);
        expect(userIdParam.type, equals(String));
      });

      test('subscription_started has optional trial_included parameter', () {
        final definition = registry.getEventDefinition('subscription_started');
        final trialParam = definition!.parameters.firstWhere(
          (p) => p.name == 'trial_included',
          orElse: () => throw Exception('trial_included parameter not found'),
        );
        expect(trialParam.type, equals(bool));
      });

      test('subscription_renewed has timing parameters', () {
        final definition = registry.getEventDefinition('subscription_renewed');
        final params = definition!.parameters;

        final hasUserId = params.any((p) => p.name == 'user_id' && p.required);
        final hasRenewedAt = params.any((p) => p.name == 'renewed_at');
        final hasPrevExpiration =
            params.any((p) => p.name == 'previous_expiration_date');

        expect(hasUserId, isTrue);
        expect(hasRenewedAt, isTrue);
        expect(hasPrevExpiration, isTrue);
      });

      test('subscription_canceled has cancellation context', () {
        final definition = registry.getEventDefinition('subscription_canceled');
        final params = definition!.parameters;

        final hasCanceledAt = params.any((p) => p.name == 'canceled_at');
        final hasRemainingDays = params.any((p) => p.name == 'remaining_days');
        final hasRefundRequested =
            params.any((p) => p.name == 'refund_requested');

        expect(hasCanceledAt, isTrue);
        expect(hasRemainingDays, isTrue);
        expect(hasRefundRequested, isTrue);
      });
    });

    group('Auth Events', () {
      test('login_success has required user_id and timestamp', () {
        final definition = registry.getEventDefinition('login_success');
        final params = definition!.parameters;

        final userIdParam = params.firstWhere((p) => p.name == 'user_id');
        expect(userIdParam.required, isTrue);

        final hasTimestamp = params.any((p) => p.name == 'logged_in_at');
        expect(hasTimestamp, isTrue);
      });

      test('2fa_enabled has required user_id', () {
        final definition = registry.getEventDefinition('2fa_enabled');
        final userIdParam = definition!.parameters.firstWhere(
          (p) => p.name == 'user_id',
        );
        expect(userIdParam.required, isTrue);
      });

      test('account_lockout has timing parameters', () {
        final definition = registry.getEventDefinition('account_lockout');
        final params = definition!.parameters;

        final hasLockedAt = params.any((p) => p.name == 'locked_at');
        final hasExpiresAt = params.any((p) => p.name == 'lockout_expires_at');

        expect(hasLockedAt, isTrue);
        expect(hasExpiresAt, isTrue);
      });
    });

    group('Payment Events', () {
      test('payment_success has revenue_category with allowed values', () {
        final definition = registry.getEventDefinition('payment_success');
        final revenueCategoryParam = definition!.parameters.firstWhere(
          (p) => p.name == 'revenue_category',
          orElse: () => throw Exception('revenue_category parameter not found'),
        );

        expect(revenueCategoryParam.allowedValues, isNotNull);
        expect(revenueCategoryParam.allowedValues, contains('subscription'));
        expect(revenueCategoryParam.allowedValues, contains('points'));
        expect(revenueCategoryParam.allowedValues, contains('contest'));
        expect(revenueCategoryParam.allowedValues, contains('gift'));
      });

      test('refund_issued has refund_type with allowed values', () {
        final definition = registry.getEventDefinition('refund_issued');
        final refundTypeParam = definition!.parameters.firstWhere(
          (p) => p.name == 'refund_type',
          orElse: () => throw Exception('refund_type parameter not found'),
        );

        expect(refundTypeParam.allowedValues, isNotNull);
        expect(refundTypeParam.allowedValues, contains('subscription'));
        expect(refundTypeParam.allowedValues, contains('points'));
      });

      test('all payment events have user_id', () {
        final paymentEvents = [
          'payment_initiated',
          'payment_success',
          'payment_failed',
          'refund_issued',
        ];

        for (final eventName in paymentEvents) {
          final definition = registry.getEventDefinition(eventName);
          final hasUserId = definition!.parameters.any(
            (p) => p.name == 'user_id' && p.required,
          );
          expect(hasUserId, isTrue,
              reason: '$eventName should have required user_id');
        }
      });
    });

    group('Call and Messaging Events', () {
      test('call_started has user_id and timestamp', () {
        final definition = registry.getEventDefinition('call_started');
        final params = definition!.parameters;

        final hasUserId = params.any((p) => p.name == 'user_id' && p.required);
        final hasStartedAt = params.any((p) => p.name == 'started_at');

        expect(hasUserId, isTrue);
        expect(hasStartedAt, isTrue);
      });

      test('message_sent has is_group_message parameter', () {
        final definition = registry.getEventDefinition('message_sent');
        final isGroupParam = definition!.parameters.firstWhere(
          (p) => p.name == 'is_group_message',
          orElse: () => throw Exception('is_group_message parameter not found'),
        );
        expect(isGroupParam.type, equals(bool));
      });
    });

    group('Session Events', () {
      test('session_ended has required duration_seconds', () {
        final definition = registry.getEventDefinition('session_ended');
        final durationParam = definition!.parameters.firstWhere(
          (p) => p.name == 'duration_seconds',
        );
        expect(durationParam.required, isTrue);
      });
    });

    group('Tutorial Events', () {
      test('tutorial_completed has required completion_time_seconds', () {
        final definition = registry.getEventDefinition('tutorial_completed');
        final completionTimeParam = definition!.parameters.firstWhere(
          (p) => p.name == 'completion_time_seconds',
        );
        expect(completionTimeParam.required, isTrue);
      });
    });

    group('Group Events', () {
      test('group_created has region and country parameters', () {
        final definition = registry.getEventDefinition('group_created');
        final params = definition!.parameters;

        final hasRegion = params.any((p) => p.name == 'region');
        final hasCountry = params.any((p) => p.name == 'country');

        expect(hasRegion, isTrue);
        expect(hasCountry, isTrue);
      });
    });

    group('Notification Events', () {
      test('notification_sent has platform with allowed values', () {
        final definition = registry.getEventDefinition('notification_sent');
        final platformParam = definition!.parameters.firstWhere(
          (p) => p.name == 'platform',
          orElse: () => throw Exception('platform parameter not found'),
        );

        expect(platformParam.allowedValues, isNotNull);
        expect(platformParam.allowedValues, contains('ios'));
        expect(platformParam.allowedValues, contains('android'));
        expect(platformParam.allowedValues, contains('web'));
      });

      test('notification_opened has required user_id', () {
        final definition = registry.getEventDefinition('notification_opened');
        final userIdParam = definition!.parameters.firstWhere(
          (p) => p.name == 'user_id',
        );
        expect(userIdParam.required, isTrue);
      });
    });

    group('Support and Bug Events', () {
      test('support_ticket_created has severity parameter', () {
        final definition =
            registry.getEventDefinition('support_ticket_created');
        final hasSeverity =
            definition!.parameters.any((p) => p.name == 'severity');
        expect(hasSeverity, isTrue);
      });

      test('bug_report_submitted has platform and app_version', () {
        final definition = registry.getEventDefinition('bug_report_submitted');
        final params = definition!.parameters;

        final hasPlatform = params.any((p) => p.name == 'platform');
        final hasAppVersion = params.any((p) => p.name == 'app_version');

        expect(hasPlatform, isTrue);
        expect(hasAppVersion, isTrue);
      });
    });

    group('Financial Events', () {
      test('withdrawal_payout has payout_type with allowed values', () {
        final definition = registry.getEventDefinition('withdrawal_payout');
        final payoutTypeParam = definition!.parameters.firstWhere(
          (p) => p.name == 'payout_type',
          orElse: () => throw Exception('payout_type parameter not found'),
        );

        expect(payoutTypeParam.allowedValues, isNotNull);
        expect(payoutTypeParam.allowedValues, contains('contest_winnings'));
        expect(payoutTypeParam.allowedValues, contains('points_withdrawal'));
        expect(payoutTypeParam.allowedValues, contains('referral_bonus'));
      });
    });

    group('Event Validation', () {
      test('validates event with all required parameters', () {
        final result = registry.validateEvent('subscription_started', {
          'user_id': 'user123',
          'plan_id': 'premium_monthly',
          'duration_months': 1,
          'amount': 9.99,
          'currency': 'USD',
        });

        expect(result.isValid, isTrue);
        expect(result.errors, isEmpty);
      });

      test('fails validation when required parameter is missing', () {
        final result = registry.validateEvent('subscription_started', {
          'plan_id': 'premium_monthly',
          'duration_months': 1,
          'amount': 9.99,
          'currency': 'USD',
          // Missing user_id
        });

        expect(result.isValid, isFalse);
        expect(result.errors.any((e) => e.contains('user_id')), isTrue);
      });

      test('validates allowed values for enum parameters', () {
        final result = registry.validateEvent('payment_success', {
          'user_id': 'user123',
          'amount': 9.99,
          'currency': 'USD',
          'payment_method': 'stripe',
          'transaction_id': 'txn123',
          'revenue_category': 'invalid_category', // Invalid value
        });

        expect(result.isValid, isFalse);
        expect(
            result.errors.any((e) => e.contains('revenue_category')), isTrue);
      });

      test('accepts valid allowed values', () {
        final result = registry.validateEvent('payment_success', {
          'user_id': 'user123',
          'amount': 9.99,
          'currency': 'USD',
          'payment_method': 'stripe',
          'transaction_id': 'txn123',
          'revenue_category': 'subscription', // Valid value
        });

        expect(result.isValid, isTrue);
      });
    });

    group('Backward Compatibility', () {
      test('allows events without new optional parameters', () {
        // Old event emission without new optional parameters should still validate
        final result = registry.validateEvent('subscription_started', {
          'user_id': 'user123',
          'plan_id': 'premium_monthly',
          'duration_months': 1,
          'amount': 9.99,
          'currency': 'USD',
          // Not including trial_included or signup_timestamp
        });

        expect(result.isValid, isTrue);
      });

      test('validates with new parameters included', () {
        final result = registry.validateEvent('subscription_started', {
          'user_id': 'user123',
          'plan_id': 'premium_monthly',
          'duration_months': 1,
          'amount': 9.99,
          'currency': 'USD',
          'trial_included': true,
          'signup_timestamp': 1696896000000,
        });

        expect(result.isValid, isTrue);
      });
    });
  });
}
