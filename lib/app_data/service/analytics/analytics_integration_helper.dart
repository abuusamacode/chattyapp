import '../../../app_data/service/analytics/instrumenters/auth_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/subscription_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/payment_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/call_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/messaging_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/contest_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/referral_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/points_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/session_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/notification_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/group_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/support_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/tutorial_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/finance_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/app_lifecycle_analytics.dart';
import '../../../app_data/service/analytics/instrumenters/engagement_analytics.dart';
// ...existing code...

/// Analytics integration helper for key user flows
/// This demonstrates how to integrate analytics into existing services
/// All events automatically include location data for enhanced insights
class AnalyticsIntegrationHelper {
  // Singleton instances of domain analytics
  static final AuthAnalytics _authAnalytics = AuthAnalytics();
  static final SubscriptionAnalytics _subscriptionAnalytics =
      SubscriptionAnalytics();
  static final PaymentAnalytics _paymentAnalytics = PaymentAnalytics();
  static final CallAnalytics _callAnalytics = CallAnalytics();
  static final MessagingAnalytics _messagingAnalytics = MessagingAnalytics();
  static final ContestAnalytics _contestAnalytics = ContestAnalytics();
  static final ReferralAnalytics _referralAnalytics = ReferralAnalytics();
  static final PointsAnalytics _pointsAnalytics = PointsAnalytics();
  static final SessionAnalytics _sessionAnalytics = SessionAnalytics();
  static final NotificationAnalytics _notificationAnalytics =
      NotificationAnalytics();
  static final GroupAnalytics _groupAnalytics = GroupAnalytics();
  static final SupportAnalytics _supportAnalytics = SupportAnalytics();
  static final TutorialAnalytics _tutorialAnalytics = TutorialAnalytics();
  static final FinanceAnalytics _financeAnalytics = FinanceAnalytics();
  static final AppLifecycleAnalytics _appLifecycleAnalytics =
      AppLifecycleAnalytics();
  static final EngagementAnalytics _engagementAnalytics = EngagementAnalytics();

  /// Authentication Events
  static Future<void> trackLoginSuccess({
    required String method,
    String? userType,
    int? attemptNumber,
    String? sessionId,
  }) async {
    await _authAnalytics.logLoginSuccess(
      method: method,
      userType: userType,
      attemptNumber: attemptNumber,
      sessionId: sessionId,
    );
  }

  static Future<void> trackLoginFailed({
    required String method,
    required String errorCode,
    String? errorMessage,
    int? attemptNumber,
    String? sessionId,
  }) async {
    await _authAnalytics.logLoginFailed(
      method: method,
      errorCode: errorCode,
      errorMessage: errorMessage,
      attemptNumber: attemptNumber,
      sessionId: sessionId,
    );
  }

  static Future<void> trackSignup({
    required String method,
    String? userType,
  }) async {
    await _authAnalytics.logSignup(
      method: method,
      userType: userType,
    );
  }

  static Future<void> trackLogout({int? sessionDurationSeconds}) async {
    await _authAnalytics.logLogout(
      sessionDurationSeconds: sessionDurationSeconds,
    );
  }

  /// Subscription Events
  static Future<void> trackSubscriptionStarted({
    required String planId,
    required int durationMonths,
    required double amount,
    required String currency,
  }) async {
    await _subscriptionAnalytics.logSubscriptionStarted(
      planId: planId,
      durationMonths: durationMonths,
      amount: amount,
      currency: currency,
    );
  }

  static Future<void> trackSubscriptionCanceled({
    required String planId,
    String? reason,
    String? cancellationMethod,
  }) async {
    await _subscriptionAnalytics.logSubscriptionCanceled(
      planId: planId,
      reason: reason,
      cancellationMethod: cancellationMethod,
    );
  }

  static Future<void> trackSubscriptionRenewed({
    required String planId,
    required int durationMonths,
    required double amount,
    required String currency,
  }) async {
    await _subscriptionAnalytics.logSubscriptionRenewed(
      planId: planId,
      durationMonths: durationMonths,
      amount: amount,
      currency: currency,
    );
  }

  /// Payment Events
  static Future<void> trackPaymentSuccess({
    required double amount,
    required String currency,
    required String paymentMethod,
    required String transactionId,
  }) async {
    await _paymentAnalytics.logPaymentSuccess(
      amount: amount,
      currency: currency,
      paymentMethod: paymentMethod,
      transactionId: transactionId,
    );
  }

  static Future<void> trackPaymentFailed({
    required double amount,
    required String currency,
    required String paymentMethod,
    required String errorCode,
    String? errorMessage,
  }) async {
    await _paymentAnalytics.logPaymentFailed(
      amount: amount,
      currency: currency,
      paymentMethod: paymentMethod,
      errorCode: errorCode,
      errorMessage: errorMessage,
    );
  }

  static Future<void> trackPaymentMethodAdded({
    required String paymentMethodType,
    bool? isPrimary,
    String? accountProvider,
  }) async {
    await _paymentAnalytics.logPaymentMethodAdded(
      paymentMethodType: paymentMethodType,
      isPrimary: isPrimary,
      accountProvider: accountProvider,
    );
  }

  static Future<void> trackPaymentMethodUpdated({
    required String paymentMethodType,
    bool? isPrimary,
    String? accountProvider,
  }) async {
    await _paymentAnalytics.logPaymentMethodUpdated(
      paymentMethodType: paymentMethodType,
      isPrimary: isPrimary,
      accountProvider: accountProvider,
    );
  }

  static Future<void> trackPaymentMethodDeleted({
    required String paymentMethodType,
    bool? wasPrimary,
  }) async {
    await _paymentAnalytics.logPaymentMethodDeleted(
      paymentMethodType: paymentMethodType,
      wasPrimary: wasPrimary,
    );
  }

  /// Call Events
  static Future<void> trackCallStarted({
    required String callType,
    required String roomId,
    int? participantCount,
  }) async {
    await _callAnalytics.logCallStarted(
      callType: callType,
      roomId: roomId,
      participantCount: participantCount,
    );
  }

  static Future<void> trackCallEnded({
    required String callType,
    required String roomId,
    required int durationSeconds,
    String? endReason,
  }) async {
    await _callAnalytics.logCallEnded(
      callType: callType,
      roomId: roomId,
      durationSeconds: durationSeconds,
      endReason: endReason,
    );
  }

  /// Messaging Events
  static Future<void> trackMessageSent({
    required String roomId,
    required String messageType,
    int? messageLength,
    bool? hasEncryption,
  }) async {
    await _messagingAnalytics.logMessageSent(
      roomId: roomId,
      messageType: messageType,
      messageLength: messageLength,
      hasEncryption: hasEncryption,
    );
  }

  static Future<void> trackMessageDelivered({
    required String messageId,
    required String roomId,
    required String messageType,
    int? deliveryDurationMs,
    bool? isGroupMessage,
  }) async {
    await _messagingAnalytics.logMessageDelivered(
      messageId: messageId,
      roomId: roomId,
      messageType: messageType,
      deliveredAt: DateTime.now().millisecondsSinceEpoch,
      deliveryDurationMs: deliveryDurationMs,
      isGroupMessage: isGroupMessage,
    );
  }

  static Future<void> trackMessageRead({
    required String messageId,
    required String roomId,
    required String messageType,
    int? timeToReadMs,
    bool? isGroupMessage,
  }) async {
    await _messagingAnalytics.logMessageRead(
      messageId: messageId,
      roomId: roomId,
      messageType: messageType,
      readAt: DateTime.now().millisecondsSinceEpoch,
      timeToReadMs: timeToReadMs,
      isGroupMessage: isGroupMessage,
    );
  }

  static Future<void> trackMessageFailed({
    required String messageId,
    required String roomId,
    required String messageType,
    required String errorCode,
    String? errorMessage,
    int? retryCount,
    bool? isGroupMessage,
  }) async {
    await _messagingAnalytics.logMessageFailed(
      messageId: messageId,
      roomId: roomId,
      messageType: messageType,
      errorCode: errorCode,
      failedAt: DateTime.now().millisecondsSinceEpoch,
      errorMessage: errorMessage,
      retryCount: retryCount,
      isGroupMessage: isGroupMessage,
    );
  }

  static Future<void> trackChatRoomCreated({
    required String roomType,
    int? participantCount,
    bool? hasEncryption,
  }) async {
    await _messagingAnalytics.logChatRoomCreated(
      roomType: roomType,
      participantCount: participantCount,
      hasEncryption: hasEncryption,
    );
  }

  /// Contest Events
  static Future<void> trackContestProfileCreated({
    required String userId,
    String? country,
  }) async {
    await _contestAnalytics.logContestProfileCreated(
      userId: userId,
      country: country,
    );
  }

  static Future<void> trackContestParticipation({
    required String contestId,
    required String userId,
    String? country,
    Object? joinedAt,
  }) async {
    await _contestAnalytics.logContestParticipation(
      contestId: contestId,
      userId: userId,
      country: country,
      joinedAt: joinedAt,
    );
  }

  static Future<void> trackContestGiftSent({
    required String contestId,
    required String userId,
    required String giftType,
    required int amount,
  }) async {
    await _contestAnalytics.logContestGiftSent(
      contestId: contestId,
      userId: userId,
      giftType: giftType,
      amount: amount,
    );
  }

  static Future<void> trackContestPerformance({
    required String contestId,
    required String userId,
    required int rank,
    required int score,
    required bool isWinner,
  }) async {
    await _contestAnalytics.logContestPerformance(
      contestId: contestId,
      userId: userId,
      rank: rank,
      score: score,
      isWinner: isWinner,
    );
  }

  /// Referral & Points Events
  static Future<void> trackReferralInvited({
    required String referrerId,
    String? referralCode,
    String? channel,
  }) async {
    await _referralAnalytics.logReferralInvited(
      referrerId: referrerId,
      referralCode: referralCode,
      channel: channel,
    );
  }

  static Future<void> trackReferralJoined({
    required String referrerId,
    String? referredUserId,
    double? bonusAmount,
  }) async {
    await _referralAnalytics.logReferralJoined(
      referrerId: referrerId,
      referredUserId: referredUserId,
      bonusAmount: bonusAmount,
    );
  }

  static Future<void> trackPointsPurchased({
    required String userId,
    required double amount,
    String? currency,
    int? points,
  }) async {
    await _pointsAnalytics.logPointsPurchased(
      userId: userId,
      amount: amount,
      currency: currency,
      points: points,
    );
  }

  static Future<void> trackPointsWithdrawn({
    required String userId,
    required double amount,
    String? status,
  }) async {
    await _pointsAnalytics.logPointsWithdrawn(
      userId: userId,
      amount: amount,
      status: status,
    );
  }

  static Future<void> trackPointsTransaction({
    required String userId,
    required String transactionType,
    required double amount,
  }) async {
    await _pointsAnalytics.logPointsTransaction(
      userId: userId,
      transactionType: transactionType,
      amount: amount,
    );
  }

  /// App Lifecycle Events
  static Future<void> trackAppOpened({
    required String userId,
    required String sessionId,
    String? previousState,
  }) async {
    await _appLifecycleAnalytics.logAppOpened(
      userId: userId,
      sessionId: sessionId,
      previousState: previousState,
    );
    // Also track session started
    await trackSessionStarted(userId: userId);
  }

  static Future<void> trackAppBackgrounded({
    required String userId,
    String? sessionId,
    int? sessionDurationSeconds,
  }) async {
    await _appLifecycleAnalytics.logAppBackgrounded(
      userId: userId,
      sessionId: sessionId,
      sessionDurationSeconds: sessionDurationSeconds,
    );
    // Also track session ended if we have duration
    if (sessionDurationSeconds != null) {
      await trackSessionEnded(
        userId: userId,
        durationSeconds: sessionDurationSeconds,
      );
    }
  }

  static Future<void> trackAppClosed({
    required String userId,
    String? sessionId,
  }) async {
    await _appLifecycleAnalytics.logAppClosed(
      userId: userId,
      sessionId: sessionId,
    );
  }

  /// Session Events
  static Future<void> trackSessionStarted({required String userId}) async {
    await _sessionAnalytics.logSessionStarted(userId: userId);
  }

  static Future<void> trackSessionEnded({
    required String userId,
    required int durationSeconds,
  }) async {
    await _sessionAnalytics.logSessionEnded(
      userId: userId,
      durationSeconds: durationSeconds,
    );
  }

  /// Notification Events
  static Future<void> trackNotificationSent({
    required String notificationType,
    required int targetCount,
    String? plan,
  }) async {
    await _notificationAnalytics.logNotificationSent(
      notificationType: notificationType,
      targetCount: targetCount,
      plan: plan,
    );
  }

  static Future<void> trackNotificationOpened({
    required String notificationId,
    String? userId,
  }) async {
    await _notificationAnalytics.logNotificationOpened(
      notificationId: notificationId,
      userId: userId,
    );
  }

  /// Group Events
  static Future<void> trackGroupCreated({
    required String groupId,
    required String creatorId,
    int? initialSize,
  }) async {
    await _groupAnalytics.logGroupCreated(
      groupId: groupId,
      creatorId: creatorId,
      initialSize: initialSize,
    );
  }

  static Future<void> trackGroupMessageSent({
    required String groupId,
    required String messageType,
    int? messageCount,
  }) async {
    await _groupAnalytics.logGroupMessageSent(
      groupId: groupId,
      messageType: messageType,
      messageCount: messageCount,
    );
  }

  static Future<void> trackGroupMemberAdded({
    required String groupId,
    required String memberId,
    required String addedBy,
    String? memberRole,
    int? memberCount,
  }) async {
    await _groupAnalytics.logGroupMemberAdded(
      groupId: groupId,
      memberId: memberId,
      addedBy: addedBy,
      memberRole: memberRole,
      memberCount: memberCount,
    );
  }

  static Future<void> trackGroupMemberRemoved({
    required String groupId,
    required String memberId,
    required String removedBy,
    String? removalReason,
    int? memberCount,
  }) async {
    await _groupAnalytics.logGroupMemberRemoved(
      groupId: groupId,
      memberId: memberId,
      removedBy: removedBy,
      removalReason: removalReason,
      memberCount: memberCount,
    );
  }

  /// Support Events
  static Future<void> trackSupportTicketCreated({
    required String ticketId,
    required String category,
    String? priority,
  }) async {
    await _supportAnalytics.logSupportTicketCreated(
      ticketId: ticketId,
      category: category,
      priority: priority,
    );
  }

  static Future<void> trackSupportTicketResolved({
    required String ticketId,
    required int responseTimeHours,
    int? satisfactionRating,
  }) async {
    await _supportAnalytics.logSupportTicketResolved(
      ticketId: ticketId,
      responseTimeHours: responseTimeHours,
      satisfactionRating: satisfactionRating,
    );
  }

  /// Tutorial Events
  static Future<void> trackTutorialOpened({
    required String tutorialId,
    String? tutorialName,
  }) async {
    await _tutorialAnalytics.logTutorialOpened(
      tutorialId: tutorialId,
      tutorialName: tutorialName,
    );
  }

  static Future<void> trackTutorialCompleted({
    required String tutorialId,
    required int stepCount,
    int? completionTimeSeconds,
  }) async {
    await _tutorialAnalytics.logTutorialCompleted(
      tutorialId: tutorialId,
      stepCount: stepCount,
      completionTimeSeconds: completionTimeSeconds,
    );
  }

  static Future<void> trackTutorialStepViewed({
    required String tutorialId,
    required int stepNumber,
    required String userId,
    String? stepName,
    int? previousStep,
    int? totalSteps,
  }) async {
    await _tutorialAnalytics.logTutorialStepViewed(
      tutorialId: tutorialId,
      stepNumber: stepNumber,
      userId: userId,
      stepName: stepName,
      previousStep: previousStep,
      totalSteps: totalSteps,
    );
  }

  static Future<void> trackTutorialAbandoned({
    required String tutorialId,
    required int lastStep,
    required String userId,
    int? timeSpentSeconds,
    int? totalSteps,
    double? completionPercentage,
  }) async {
    await _tutorialAnalytics.logTutorialAbandoned(
      tutorialId: tutorialId,
      lastStep: lastStep,
      userId: userId,
      timeSpentSeconds: timeSpentSeconds,
      totalSteps: totalSteps,
      completionPercentage: completionPercentage,
    );
  }

  /// Finance Events
  static Future<void> trackRevenueRecorded({
    required double amount,
    required String currency,
    String? source,
    String? planId,
  }) async {
    await _financeAnalytics.logRevenueRecorded(
      amount: amount,
      currency: currency,
      source: source,
      planId: planId,
    );
  }

  static Future<void> trackProfitReported({
    required String period,
    double? netProfit,
    double? operatingCosts,
  }) async {
    await _financeAnalytics.logProfitReported(
      period: period,
      netProfit: netProfit,
      operatingCosts: operatingCosts,
    );
  }

  /// Screen View Events
  static Future<void> trackScreenView(
    String screenName, {
    String? screenClass,
    Map<String, Object?>? parameters,
  }) async {
    if (screenClass?.contains('Auth') == true) {
      await _authAnalytics.logAuthScreenView(screenName,
          parameters: parameters);
    } else if (screenClass?.contains('Payment') == true) {
      await _paymentAnalytics.logPaymentScreenView(screenName,
          parameters: parameters);
    } else if (screenClass?.contains('Subscription') == true) {
      await _subscriptionAnalytics.logSubscriptionScreenView(screenName,
          parameters: parameters);
    } else if (screenClass?.contains('Call') == true) {
      await _callAnalytics.logCallScreenView(screenName,
          parameters: parameters);
    } else if (screenClass?.contains('Messaging') == true) {
      await _messagingAnalytics.logMessagingScreenView(screenName,
          parameters: parameters);
    }
  }

  /// Engagement Events (Phase 5)

  /// Track screen view started
  static Future<void> trackScreenViewStarted({
    required String screenName,
    String? screenClass,
    String? sessionId,
    String? previousScreen,
  }) async {
    await _engagementAnalytics.logScreenViewStarted(
      screenName: screenName,
      startedAt: DateTime.now().millisecondsSinceEpoch,
      screenClass: screenClass,
      sessionId: sessionId,
      previousScreen: previousScreen,
    );
  }

  /// Track screen view ended with duration
  static Future<void> trackScreenViewEnded({
    required String screenName,
    required int durationSeconds,
    String? screenClass,
    String? sessionId,
    String? nextScreen,
    int? interactionCount,
  }) async {
    await _engagementAnalytics.logScreenViewEnded(
      screenName: screenName,
      endedAt: DateTime.now().millisecondsSinceEpoch,
      durationSeconds: durationSeconds,
      screenClass: screenClass,
      sessionId: sessionId,
      nextScreen: nextScreen,
      interactionCount: interactionCount,
    );
  }

  /// Track feature interaction (tap, swipe, etc.)
  static Future<void> trackFeatureInteraction({
    required String featureName,
    required String interactionType, // 'tap', 'swipe', 'long_press', etc.
    String? screenName,
    String? sessionId,
    String? featureContext,
    String? interactionValue,
  }) async {
    await _engagementAnalytics.logFeatureInteraction(
      featureName: featureName,
      interactionType: interactionType,
      interactedAt: DateTime.now().millisecondsSinceEpoch,
      screenName: screenName,
      sessionId: sessionId,
      featureContext: featureContext,
      interactionValue: interactionValue,
    );
  }

  /// Track session quality metrics at session end
  static Future<void> trackSessionQuality({
    required String sessionId,
    required int durationSeconds,
    required int screenViewsCount,
    required int interactionsCount,
    int? uniqueScreensCount,
    int? errorCount,
    bool? crashOccurred,
    double? qualityScore,
  }) async {
    await _engagementAnalytics.logSessionQuality(
      sessionId: sessionId,
      durationSeconds: durationSeconds,
      screenViewsCount: screenViewsCount,
      interactionsCount: interactionsCount,
      recordedAt: DateTime.now().millisecondsSinceEpoch,
      uniqueScreensCount: uniqueScreensCount,
      errorCount: errorCount,
      crashOccurred: crashOccurred,
      qualityScore: qualityScore,
    );
  }

  /// Track daily active user (one per day per user)
  static Future<void> trackDauPing({
    required String date, // Format: YYYY-MM-DD
    int? sessionCount,
    bool? firstSessionToday,
    String? userType,
    String? platform,
  }) async {
    await _engagementAnalytics.logDauPing(
      date: date,
      pingTimestamp: DateTime.now().millisecondsSinceEpoch,
      sessionCount: sessionCount,
      firstSessionToday: firstSessionToday,
      userType: userType,
      platform: platform,
    );
  }
}

/// Usage examples:
///
/// In AuthService:
/// ```dart
/// // After successful login
/// await AnalyticsIntegrationHelper.trackLoginSuccess(
///   method: 'email',
///   userType: 'premium',
/// );
///
/// // After failed login
/// await AnalyticsIntegrationHelper.trackLoginFailed(
///   method: 'email',
///   errorCode: 'invalid_credentials',
///   errorMessage: 'Invalid email or password',
/// );
/// ```
///
/// In PaymentService:
/// ```dart
/// // After successful payment
/// await AnalyticsIntegrationHelper.trackPaymentSuccess(
///   amount: 9.99,
///   currency: 'USD',
///   paymentMethod: 'stripe',
///   transactionId: 'txn_123456',
/// );
/// ```
///
/// In CallCoordinator:
/// ```dart
/// // When call starts
/// await AnalyticsIntegrationHelper.trackCallStarted(
///   callType: 'video',
///   roomId: 'room_123',
///   participantCount: 2,
/// );
/// ```
///
/// In Screen widgets:
/// ```dart
/// @override
/// void initState() {
///   super.initState();
///   AnalyticsIntegrationHelper.trackScreenView(
///     'LoginScreen',
///     screenClass: 'AuthScreen',
///   );
/// }
/// ```
