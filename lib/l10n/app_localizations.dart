import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('ur')
  ];

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @experiencingNetworkIssuesSomeFeaturesMayBeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Experiencing network issues. Some features may be unavailable.'**
  String get experiencingNetworkIssuesSomeFeaturesMayBeUnavailable;

  /// No description provided for @storageManagement.
  ///
  /// In en, this message translates to:
  /// **'Storage Management'**
  String get storageManagement;

  /// No description provided for @cleanUpTemporaryFilesAndCache.
  ///
  /// In en, this message translates to:
  /// **'Clean up temporary files and cache'**
  String get cleanUpTemporaryFilesAndCache;

  /// No description provided for @lastRun.
  ///
  /// In en, this message translates to:
  /// **'Last Run:'**
  String get lastRun;

  /// No description provided for @lastCleanup.
  ///
  /// In en, this message translates to:
  /// **'Last Cleanup'**
  String get lastCleanup;

  /// No description provided for @orphanedFiles.
  ///
  /// In en, this message translates to:
  /// **'Orphaned Files'**
  String get orphanedFiles;

  /// No description provided for @filesNotReferencedInDatabase.
  ///
  /// In en, this message translates to:
  /// **'Files not referenced in database'**
  String get filesNotReferencedInDatabase;

  /// No description provided for @networkCacheAndExpiredFiles.
  ///
  /// In en, this message translates to:
  /// **'Network cache and expired files'**
  String get networkCacheAndExpiredFiles;

  /// No description provided for @expiredCache.
  ///
  /// In en, this message translates to:
  /// **'Expired Cache'**
  String get expiredCache;

  /// No description provided for @thumbnailsOlderThan30Days.
  ///
  /// In en, this message translates to:
  /// **'Thumbnails older than 30 days'**
  String get thumbnailsOlderThan30Days;

  /// No description provided for @oldThumbnails.
  ///
  /// In en, this message translates to:
  /// **'Old Thumbnails'**
  String get oldThumbnails;

  /// No description provided for @filesOlderThan24Hours.
  ///
  /// In en, this message translates to:
  /// **'Files older than 24 hours'**
  String get filesOlderThan24Hours;

  /// No description provided for @temporaryFiles.
  ///
  /// In en, this message translates to:
  /// **'Temporary Files'**
  String get temporaryFiles;

  /// No description provided for @cleanupCategories.
  ///
  /// In en, this message translates to:
  /// **'Cleanup Categories'**
  String get cleanupCategories;

  /// No description provided for @backgroundTasksMayBeDisabledInDeviceSettingsPleaseEnableBackgroundAppRefreshForAutomaticCleanup.
  ///
  /// In en, this message translates to:
  /// **'Background tasks may be disabled in device settings. Please enable background app refresh for automatic cleanup.'**
  String
      get backgroundTasksMayBeDisabledInDeviceSettingsPleaseEnableBackgroundAppRefreshForAutomaticCleanup;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @backgroundCleanup.
  ///
  /// In en, this message translates to:
  /// **'Background Cleanup'**
  String get backgroundCleanup;

  /// No description provided for @automaticDailyCleanupRunsInTheBackgroundToKeepYourStorageOptimized.
  ///
  /// In en, this message translates to:
  /// **'Automatic daily cleanup runs in the background to keep your storage optimized.'**
  String get automaticDailyCleanupRunsInTheBackgroundToKeepYourStorageOptimized;

  /// No description provided for @automaticCleanup.
  ///
  /// In en, this message translates to:
  /// **'Automatic Cleanup'**
  String get automaticCleanup;

  /// No description provided for @nothingToClean.
  ///
  /// In en, this message translates to:
  /// **'Nothing to Clean'**
  String get nothingToClean;

  /// No description provided for @cleanNow.
  ///
  /// In en, this message translates to:
  /// **'Clean Now '**
  String get cleanNow;

  /// No description provided for @manuallyCleanUpTemporaryFilesOldThumbnailsExpiredCacheAndOrphanedFiles.
  ///
  /// In en, this message translates to:
  /// **'Manually clean up temporary files, old thumbnails, expired cache, and orphaned files.'**
  String
      get manuallyCleanUpTemporaryFilesOldThumbnailsExpiredCacheAndOrphanedFiles;

  /// No description provided for @manualCleanup.
  ///
  /// In en, this message translates to:
  /// **'Manual Cleanup'**
  String get manualCleanup;

  /// No description provided for @loadingStorageInformation.
  ///
  /// In en, this message translates to:
  /// **'Loading storage information...'**
  String get loadingStorageInformation;

  /// No description provided for @totalCleanable.
  ///
  /// In en, this message translates to:
  /// **'Total Cleanable:'**
  String get totalCleanable;

  /// No description provided for @cacheFiles.
  ///
  /// In en, this message translates to:
  /// **'Cache Files'**
  String get cacheFiles;

  /// No description provided for @storageOverview.
  ///
  /// In en, this message translates to:
  /// **'Storage Overview'**
  String get storageOverview;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get day;

  /// No description provided for @ago.
  ///
  /// In en, this message translates to:
  /// **'ago'**
  String get ago;

  /// No description provided for @hour.
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get hour;

  /// No description provided for @minute.
  ///
  /// In en, this message translates to:
  /// **' minute'**
  String get minute;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @returnedFromStripe.
  ///
  /// In en, this message translates to:
  /// **'Returned from Stripe'**
  String get returnedFromStripe;

  /// No description provided for @cleanupFailed.
  ///
  /// In en, this message translates to:
  /// **'Cleanup failed'**
  String get cleanupFailed;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'/month'**
  String get month;

  /// No description provided for @startingAt.
  ///
  /// In en, this message translates to:
  /// **'Starting at '**
  String get startingAt;

  /// No description provided for @upgradeAt.
  ///
  /// In en, this message translates to:
  /// **'Upgrade at '**
  String get upgradeAt;

  /// No description provided for @downgradeAt.
  ///
  /// In en, this message translates to:
  /// **'Downgrade at '**
  String get downgradeAt;

  /// No description provided for @currentlyActive.
  ///
  /// In en, this message translates to:
  /// **'Currently active'**
  String get currentlyActive;

  /// No description provided for @tierFreemium.
  ///
  /// In en, this message translates to:
  /// **'Freemium'**
  String get tierFreemium;

  /// No description provided for @tierStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get tierStandard;

  /// No description provided for @tierPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get tierPremium;

  /// No description provided for @monthlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthlyLabel;

  /// No description provided for @yearlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearlyLabel;

  /// No description provided for @monthlyPeriod.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthlyPeriod;

  /// No description provided for @annualPeriod.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get annualPeriod;

  /// No description provided for @noProductsAvailableFor.
  ///
  /// In en, this message translates to:
  /// **'No products available for {title}'**
  String noProductsAvailableFor(Object title);

  /// No description provided for @stayFlexibleWithAOneMonthCommitment.
  ///
  /// In en, this message translates to:
  /// **'Stay Flexible with a one-month commitment'**
  String get stayFlexibleWithAOneMonthCommitment;

  /// No description provided for @daysFreeTrialThen.
  ///
  /// In en, this message translates to:
  /// **'7 days free trial then'**
  String get daysFreeTrialThen;

  /// No description provided for @monthlyYouCanCancelAnytime.
  ///
  /// In en, this message translates to:
  /// **' monthly. You can cancel anytime'**
  String get monthlyYouCanCancelAnytime;

  /// No description provided for @paymentsWillProcessesAfterThisStep.
  ///
  /// In en, this message translates to:
  /// **'Payments will processes after this step.'**
  String get paymentsWillProcessesAfterThisStep;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @subscriptionPlan.
  ///
  /// In en, this message translates to:
  /// **'Subscription Plan'**
  String get subscriptionPlan;

  /// No description provided for @unableToLoadPlansPleaseTryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'Unable to load plans. Please try again later.'**
  String get unableToLoadPlansPleaseTryAgainLater;

  /// No description provided for @paymentComplete.
  ///
  /// In en, this message translates to:
  /// **'Payment Complete'**
  String get paymentComplete;

  /// No description provided for @setupProfile.
  ///
  /// In en, this message translates to:
  /// **'Setup Profile'**
  String get setupProfile;

  /// No description provided for @goToHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get goToHome;

  /// No description provided for @failedToSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Failed to subscribe'**
  String get failedToSubscribe;

  /// No description provided for @noSubscriptionTiersAvailable.
  ///
  /// In en, this message translates to:
  /// **'No subscription tiers available.'**
  String get noSubscriptionTiersAvailable;

  /// No description provided for @comparePlan.
  ///
  /// In en, this message translates to:
  /// **'Compare plan'**
  String get comparePlan;

  /// No description provided for @loginOrSignupToSubscribeToAnyPlan.
  ///
  /// In en, this message translates to:
  /// **'Login or Signup to subscribe to any plan'**
  String get loginOrSignupToSubscribeToAnyPlan;

  /// No description provided for @noActiveSubscriptionFoundToRestore.
  ///
  /// In en, this message translates to:
  /// **'No active subscription found to restore.'**
  String get noActiveSubscriptionFoundToRestore;

  /// No description provided for @restoredPurchases.
  ///
  /// In en, this message translates to:
  /// **'Restored purchases'**
  String get restoredPurchases;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed'**
  String get restoreFailed;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @chooseBillingPeriod.
  ///
  /// In en, this message translates to:
  /// **'Choose billing period'**
  String get chooseBillingPeriod;

  /// No description provided for @purchaseFailedPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed. Please try again.'**
  String get purchaseFailedPleaseTryAgain;

  /// No description provided for @yearlyPricingPlansSave20.
  ///
  /// In en, this message translates to:
  /// **'Yearly Pricing Plans - Save 20% 🎉'**
  String get yearlyPricingPlansSave20;

  /// No description provided for @monthlyPricingPlansBestValueWithStandard.
  ///
  /// In en, this message translates to:
  /// **'Monthly Pricing Plans - Best Value with Standard🔥'**
  String get monthlyPricingPlansBestValueWithStandard;

  /// No description provided for @unlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get unlimited;

  /// No description provided for @receiveOnly.
  ///
  /// In en, this message translates to:
  /// **'Receive only'**
  String get receiveOnly;

  /// No description provided for @sendReceiveHighValue.
  ///
  /// In en, this message translates to:
  /// **'Send & receive (high value)'**
  String get sendReceiveHighValue;

  /// No description provided for @sendReceiveMediumValue.
  ///
  /// In en, this message translates to:
  /// **'Send & receive (medium value)'**
  String get sendReceiveMediumValue;

  /// No description provided for @fullCustomization.
  ///
  /// In en, this message translates to:
  /// **'Full customization'**
  String get fullCustomization;

  /// No description provided for @limitedOptions.
  ///
  /// In en, this message translates to:
  /// **'Limited options'**
  String get limitedOptions;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// No description provided for @prioritySupport.
  ///
  /// In en, this message translates to:
  /// **'Priority support'**
  String get prioritySupport;

  /// No description provided for @limitedPrioritySupport.
  ///
  /// In en, this message translates to:
  /// **'Limited priority support'**
  String get limitedPrioritySupport;

  /// No description provided for @standardSupport.
  ///
  /// In en, this message translates to:
  /// **'Standard support'**
  String get standardSupport;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @allContests.
  ///
  /// In en, this message translates to:
  /// **'All contests'**
  String get allContests;

  /// No description provided for @dailyWeekly.
  ///
  /// In en, this message translates to:
  /// **'Daily & weekly'**
  String get dailyWeekly;

  /// No description provided for @dailyLowPrizes.
  ///
  /// In en, this message translates to:
  /// **'Daily (low prizes)'**
  String get dailyLowPrizes;

  /// No description provided for @noSubscriptionDataAvailableConnectToTheInternetToSync.
  ///
  /// In en, this message translates to:
  /// **'No subscription data available. Connect to the internet to sync.'**
  String get noSubscriptionDataAvailableConnectToTheInternetToSync;

  /// No description provided for @included.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get included;

  /// No description provided for @endToEndEncryption.
  ///
  /// In en, this message translates to:
  /// **'End-to-End Encryption'**
  String get endToEndEncryption;

  /// No description provided for @noAdsDataSharing.
  ///
  /// In en, this message translates to:
  /// **'No Ads & Data Sharing'**
  String get noAdsDataSharing;

  /// No description provided for @themesStickers.
  ///
  /// In en, this message translates to:
  /// **'Themes & Stickers'**
  String get themesStickers;

  /// No description provided for @groupChats.
  ///
  /// In en, this message translates to:
  /// **'Group Chats'**
  String get groupChats;

  /// No description provided for @voiceVideoCalls.
  ///
  /// In en, this message translates to:
  /// **'Voice & Video Calls'**
  String get voiceVideoCalls;

  /// No description provided for @cloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Cloud Backup'**
  String get cloudBackup;

  /// No description provided for @exclusiveRewards.
  ///
  /// In en, this message translates to:
  /// **'Exclusive Rewards'**
  String get exclusiveRewards;

  /// No description provided for @features.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get features;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @yearlyPrice.
  ///
  /// In en, this message translates to:
  /// **'Yearly Price'**
  String get yearlyPrice;

  /// No description provided for @nA.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get nA;

  /// No description provided for @fileUploadNlimit.
  ///
  /// In en, this message translates to:
  /// **'File Upload\\nLimit'**
  String get fileUploadNlimit;

  /// No description provided for @messagesNmonth.
  ///
  /// In en, this message translates to:
  /// **'Messages /\\nMonth'**
  String get messagesNmonth;

  /// No description provided for @callMinutesNmonth.
  ///
  /// In en, this message translates to:
  /// **'Call Minutes /\\nMonth'**
  String get callMinutesNmonth;

  /// No description provided for @videoMinutesNmonth.
  ///
  /// In en, this message translates to:
  /// **'Video Minutes /\\nMonth'**
  String get videoMinutesNmonth;

  /// No description provided for @downloadQuota.
  ///
  /// In en, this message translates to:
  /// **'Download Quota'**
  String get downloadQuota;

  /// No description provided for @storageNquota.
  ///
  /// In en, this message translates to:
  /// **'Storage\\nQuota'**
  String get storageNquota;

  /// No description provided for @devicesAllowed.
  ///
  /// In en, this message translates to:
  /// **'Devices Allowed'**
  String get devicesAllowed;

  /// No description provided for @monthlyReferrals.
  ///
  /// In en, this message translates to:
  /// **'Monthly Referrals'**
  String get monthlyReferrals;

  /// No description provided for @contestAccess.
  ///
  /// In en, this message translates to:
  /// **'Contest Access'**
  String get contestAccess;

  /// No description provided for @monthlyEarningsCap.
  ///
  /// In en, this message translates to:
  /// **'Monthly Earnings Cap'**
  String get monthlyEarningsCap;

  /// No description provided for @withdrawalPolicy.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal Policy'**
  String get withdrawalPolicy;

  /// No description provided for @giftAccess.
  ///
  /// In en, this message translates to:
  /// **'Gift Access'**
  String get giftAccess;

  /// No description provided for @customization.
  ///
  /// In en, this message translates to:
  /// **'Customization'**
  String get customization;

  /// No description provided for @supportLevel.
  ///
  /// In en, this message translates to:
  /// **'Support Level'**
  String get supportLevel;

  /// No description provided for @earlyAccess.
  ///
  /// In en, this message translates to:
  /// **'Early Access'**
  String get earlyAccess;

  /// No description provided for @get.
  ///
  /// In en, this message translates to:
  /// **'Get'**
  String get get;

  /// No description provided for @buyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get buyNow;

  /// No description provided for @buyPoints.
  ///
  /// In en, this message translates to:
  /// **'Buy Points'**
  String get buyPoints;

  /// No description provided for @unableToLoadPointsPleaseTryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'Unable to load points. Please try again later.'**
  String get unableToLoadPointsPleaseTryAgainLater;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @noPointsPackagesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No points packages available'**
  String get noPointsPackagesAvailable;

  /// No description provided for @purchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchase;

  /// No description provided for @tfor.
  ///
  /// In en, this message translates to:
  /// **'for'**
  String get tfor;

  /// No description provided for @chatsThatTickYourPrivacyAndSecurityConcerns.
  ///
  /// In en, this message translates to:
  /// **'Chats that tick your privacy and security concerns'**
  String get chatsThatTickYourPrivacyAndSecurityConcerns;

  /// No description provided for @purchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get purchased;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllAsRead;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @youAreAllSet.
  ///
  /// In en, this message translates to:
  /// **'You are all set'**
  String get youAreAllSet;

  /// No description provided for @errorLoadingNotifications.
  ///
  /// In en, this message translates to:
  /// **'Error loading notifications'**
  String get errorLoadingNotifications;

  /// No description provided for @colorScheme.
  ///
  /// In en, this message translates to:
  /// **'Color Scheme'**
  String get colorScheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get darkTheme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light theme'**
  String get lightTheme;

  /// No description provided for @followSystemTheme.
  ///
  /// In en, this message translates to:
  /// **'Follow system theme'**
  String get followSystemTheme;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get themeMode;

  /// No description provided for @themes.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get themes;

  /// No description provided for @createNewList.
  ///
  /// In en, this message translates to:
  /// **'+ Create New List'**
  String get createNewList;

  /// No description provided for @contacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contacts;

  /// No description provided for @createContactList.
  ///
  /// In en, this message translates to:
  /// **'Create Contact List'**
  String get createContactList;

  /// No description provided for @listName.
  ///
  /// In en, this message translates to:
  /// **'List Name'**
  String get listName;

  /// No description provided for @enterListName.
  ///
  /// In en, this message translates to:
  /// **'Enter list name'**
  String get enterListName;

  /// No description provided for @youCanAddContactsToThisListLaterFromYourContactsPage.
  ///
  /// In en, this message translates to:
  /// **'You can add contacts to this list later from your contacts page.'**
  String get youCanAddContactsToThisListLaterFromYourContactsPage;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @pleaseEnterAListName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a list name'**
  String get pleaseEnterAListName;

  /// No description provided for @aListWithThisNameAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A list with this name already exists'**
  String get aListWithThisNameAlreadyExists;

  /// No description provided for @contactList.
  ///
  /// In en, this message translates to:
  /// **'Contact list'**
  String get contactList;

  /// No description provided for @createdSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'created successfully'**
  String get createdSuccessfully;

  /// No description provided for @failedToCreateContactList.
  ///
  /// In en, this message translates to:
  /// **'Failed to create contact list'**
  String get failedToCreateContactList;

  /// No description provided for @chooseWhichContactListsCanSeeYourStatusOthersWillSeeYouAsInvisible.
  ///
  /// In en, this message translates to:
  /// **'Choose which contact lists can see your status. Others will see you as invisible.'**
  String get chooseWhichContactListsCanSeeYourStatusOthersWillSeeYouAsInvisible;

  /// No description provided for @applyStatus.
  ///
  /// In en, this message translates to:
  /// **'Apply Status'**
  String get applyStatus;

  /// No description provided for @statusUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Status updated successfully'**
  String get statusUpdatedSuccessfully;

  /// No description provided for @failedToUpdateStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed to update status'**
  String get failedToUpdateStatus;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'minutes ago'**
  String get minutesAgo;

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'hours ago'**
  String get hoursAgo;

  /// No description provided for @visibilityStatus.
  ///
  /// In en, this message translates to:
  /// **'Visibility Status'**
  String get visibilityStatus;

  /// No description provided for @currentStatus.
  ///
  /// In en, this message translates to:
  /// **'Current Status'**
  String get currentStatus;

  /// No description provided for @visibleTo.
  ///
  /// In en, this message translates to:
  /// **'Visible to'**
  String get visibleTo;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdated;

  /// No description provided for @selectStatus.
  ///
  /// In en, this message translates to:
  /// **'Select Status'**
  String get selectStatus;

  /// No description provided for @automaticallyUpdatesBasedOnYourActivity.
  ///
  /// In en, this message translates to:
  /// **'Automatically updates based on your activity'**
  String get automaticallyUpdatesBasedOnYourActivity;

  /// No description provided for @othersWillSeeYouAsBusy.
  ///
  /// In en, this message translates to:
  /// **'Others will see you as busy'**
  String get othersWillSeeYouAsBusy;

  /// No description provided for @othersWillSeeYouAsOffline.
  ///
  /// In en, this message translates to:
  /// **'Others will see you as offline'**
  String get othersWillSeeYouAsOffline;

  /// No description provided for @createList.
  ///
  /// In en, this message translates to:
  /// **'Create List'**
  String get createList;

  /// No description provided for @listA.
  ///
  /// In en, this message translates to:
  /// **'List A'**
  String get listA;

  /// No description provided for @myContacts.
  ///
  /// In en, this message translates to:
  /// **'My Contacts'**
  String get myContacts;

  /// No description provided for @systemGeneratedVisibility.
  ///
  /// In en, this message translates to:
  /// **'System Generated Visibility'**
  String get systemGeneratedVisibility;

  /// No description provided for @yourAutomaticVisibilityBasedOneUse.
  ///
  /// In en, this message translates to:
  /// **'Your Automatic Visibility Based one use'**
  String get yourAutomaticVisibilityBasedOneUse;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @away.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get away;

  /// No description provided for @failedToUpdateFontSize.
  ///
  /// In en, this message translates to:
  /// **'Failed to update font size'**
  String get failedToUpdateFontSize;

  /// No description provided for @fontSizeUpdatedForAllChats.
  ///
  /// In en, this message translates to:
  /// **'Font size updated for all chats'**
  String get fontSizeUpdatedForAllChats;

  /// No description provided for @fontSize.
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get fontSize;

  /// No description provided for @wallpaper.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper'**
  String get wallpaper;

  /// No description provided for @failedToUpdateWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Failed to update wallpaper'**
  String get failedToUpdateWallpaper;

  /// No description provided for @wallpaperUpdatedForAllChats.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper updated for all chats'**
  String get wallpaperUpdatedForAllChats;

  /// No description provided for @manageChats.
  ///
  /// In en, this message translates to:
  /// **'Manage Chats'**
  String get manageChats;

  /// No description provided for @friendsOfFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends of Friends'**
  String get friendsOfFriends;

  /// No description provided for @allUsers.
  ///
  /// In en, this message translates to:
  /// **'All Users'**
  String get allUsers;

  /// No description provided for @failedToUpdateSetting.
  ///
  /// In en, this message translates to:
  /// **'Failed to update setting'**
  String get failedToUpdateSetting;

  /// No description provided for @contactRequestSettingUpdated.
  ///
  /// In en, this message translates to:
  /// **'Contact request setting updated'**
  String get contactRequestSettingUpdated;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @allowContactRequestsFrom.
  ///
  /// In en, this message translates to:
  /// **'Allow Contact Requests from'**
  String get allowContactRequestsFrom;

  /// No description provided for @failedToLoadPhoneSetting.
  ///
  /// In en, this message translates to:
  /// **'Failed to load phone setting'**
  String get failedToLoadPhoneSetting;

  /// No description provided for @failedToUpdatePhoneLookupSetting.
  ///
  /// In en, this message translates to:
  /// **'Failed to update phone lookup setting'**
  String get failedToUpdatePhoneLookupSetting;

  /// No description provided for @phoneLookupSettingUpdated.
  ///
  /// In en, this message translates to:
  /// **'Phone lookup setting updated'**
  String get phoneLookupSettingUpdated;

  /// No description provided for @withPhone.
  ///
  /// In en, this message translates to:
  /// **'With Phone'**
  String get withPhone;

  /// No description provided for @failedToLoadEmailSetting.
  ///
  /// In en, this message translates to:
  /// **'Failed to load email setting'**
  String get failedToLoadEmailSetting;

  /// No description provided for @failedToUpdateEmailLookupSetting.
  ///
  /// In en, this message translates to:
  /// **'Failed to update email lookup setting'**
  String get failedToUpdateEmailLookupSetting;

  /// No description provided for @emailLookupSettingUpdated.
  ///
  /// In en, this message translates to:
  /// **'Email lookup setting updated'**
  String get emailLookupSettingUpdated;

  /// No description provided for @withEmail.
  ///
  /// In en, this message translates to:
  /// **'With Email'**
  String get withEmail;

  /// No description provided for @peopleCanFindYouWith.
  ///
  /// In en, this message translates to:
  /// **'People can find you with'**
  String get peopleCanFindYouWith;

  /// No description provided for @contactLookupSettings.
  ///
  /// In en, this message translates to:
  /// **'Contact Lookup Settings'**
  String get contactLookupSettings;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get processing;

  /// No description provided for @logoutAllSessions.
  ///
  /// In en, this message translates to:
  /// **'Logout All Sessions'**
  String get logoutAllSessions;

  /// No description provided for @thisActionCannotBeUndoneMakeSureYouHaveAccessToYourLoginCredentialsBeforeProceeding.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone. Make sure you have access to your login credentials before proceeding.'**
  String
      get thisActionCannotBeUndoneMakeSureYouHaveAccessToYourLoginCredentialsBeforeProceeding;

  /// No description provided for @importantNotice.
  ///
  /// In en, this message translates to:
  /// **'Important Notice'**
  String get importantNotice;

  /// No description provided for @theLogoutTakesEffectImmediatelyAcrossAllYourDevices.
  ///
  /// In en, this message translates to:
  /// **'The logout takes effect immediately across all your devices.'**
  String get theLogoutTakesEffectImmediatelyAcrossAllYourDevices;

  /// No description provided for @immediateEffect.
  ///
  /// In en, this message translates to:
  /// **'Immediate Effect'**
  String get immediateEffect;

  /// No description provided for @reAuthenticationRequired.
  ///
  /// In en, this message translates to:
  /// **'Re-authentication Required'**
  String get reAuthenticationRequired;

  /// No description provided for @youWillNeedToLogInAgainOnAnyDeviceYouWantToUse.
  ///
  /// In en, this message translates to:
  /// **'You will need to log in again on any device you want to use.'**
  String get youWillNeedToLogInAgainOnAnyDeviceYouWantToUse;

  /// No description provided for @allActiveAuthenticationTokensWillBeInvalidatedAndCannotBeUsedAgain.
  ///
  /// In en, this message translates to:
  /// **'All active authentication tokens will be invalidated and cannot be used again.'**
  String get allActiveAuthenticationTokensWillBeInvalidatedAndCannotBeUsedAgain;

  /// No description provided for @sessionSecurity.
  ///
  /// In en, this message translates to:
  /// **'Session Security'**
  String get sessionSecurity;

  /// No description provided for @youWillBeSignedOutFromAllDevicesIncludingPhonesTabletsAndComputers.
  ///
  /// In en, this message translates to:
  /// **'You will be signed out from all devices including phones, tablets, and computers.'**
  String get youWillBeSignedOutFromAllDevicesIncludingPhonesTabletsAndComputers;

  /// No description provided for @allDevicesLoggedOut.
  ///
  /// In en, this message translates to:
  /// **'All Devices Logged Out'**
  String get allDevicesLoggedOut;

  /// No description provided for @whatHappensWhenYouLogoutAllSessions.
  ///
  /// In en, this message translates to:
  /// **'What Happens When You Logout All Sessions'**
  String get whatHappensWhenYouLogoutAllSessions;

  /// No description provided for @localSessionWillBeTerminatedWithEnhancedSecurityMeasures.
  ///
  /// In en, this message translates to:
  /// **'Local session will be terminated with enhanced security measures.'**
  String get localSessionWillBeTerminatedWithEnhancedSecurityMeasures;

  /// No description provided for @allSessionsWillBeTerminatedAcrossAllDevicesUsingFirebaseSOfficialSessionManagement.
  ///
  /// In en, this message translates to:
  /// **'All sessions will be terminated across all devices using Firebase\'s official session management.'**
  String
      get allSessionsWillBeTerminatedAcrossAllDevicesUsingFirebaseSOfficialSessionManagement;

  /// No description provided for @enhancedLocalSecurity.
  ///
  /// In en, this message translates to:
  /// **'Enhanced Local Security'**
  String get enhancedLocalSecurity;

  /// No description provided for @maximumSecurityAvailable.
  ///
  /// In en, this message translates to:
  /// **'Maximum Security Available'**
  String get maximumSecurityAvailable;

  /// No description provided for @thisActionWillLogYouOutFromAllDevicesWhereYouReCurrentlySignedInIncludingThisOneAllActiveSessionsWillBeTerminatedImmediately.
  ///
  /// In en, this message translates to:
  /// **'This action will log you out from all devices where you\'re currently signed in, including this one. All active sessions will be terminated immediately.'**
  String
      get thisActionWillLogYouOutFromAllDevicesWhereYouReCurrentlySignedInIncludingThisOneAllActiveSessionsWillBeTerminatedImmediately;

  /// No description provided for @terminateAllActiveSessions.
  ///
  /// In en, this message translates to:
  /// **'Terminate all active sessions'**
  String get terminateAllActiveSessions;

  /// No description provided for @logoutFromAllDevices.
  ///
  /// In en, this message translates to:
  /// **'Logout from All Devices'**
  String get logoutFromAllDevices;

  /// No description provided for @logoutOfAllSessions.
  ///
  /// In en, this message translates to:
  /// **'Logout of All Sessions'**
  String get logoutOfAllSessions;

  /// No description provided for @successfullyLoggedOutWithEnhancedLocalSecurityMeasures.
  ///
  /// In en, this message translates to:
  /// **'Successfully logged out with enhanced local security measures'**
  String get successfullyLoggedOutWithEnhancedLocalSecurityMeasures;

  /// No description provided for @usingEnhancedLocalSecurityMeasuresCloudFunctionNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Using enhanced local security measures (Cloud Function not available)'**
  String get usingEnhancedLocalSecurityMeasuresCloudFunctionNotAvailable;

  /// No description provided for @successfullyLoggedOutFromAllSessionsAcrossAllDevices.
  ///
  /// In en, this message translates to:
  /// **'Successfully logged out from all sessions across all devices'**
  String get successfullyLoggedOutFromAllSessionsAcrossAllDevices;

  /// No description provided for @logoutAll.
  ///
  /// In en, this message translates to:
  /// **'Logout All'**
  String get logoutAll;

  /// No description provided for @thisActionCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone'**
  String get thisActionCannotBeUndone;

  /// No description provided for @thisWillTerminateAllActiveSessionsAcrossAllYourDevicesIncludingThisOneYouWillNeedToLogInAgainOnAllDevices.
  ///
  /// In en, this message translates to:
  /// **'This will terminate all active sessions across all your devices, including this one. You will need to log in again on all devices.'**
  String
      get thisWillTerminateAllActiveSessionsAcrossAllYourDevicesIncludingThisOneYouWillNeedToLogInAgainOnAllDevices;

  /// No description provided for @areYouSureYouWantToLogOutFromAllDevices.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out from all devices?'**
  String get areYouSureYouWantToLogOutFromAllDevices;

  /// No description provided for @logoutFromAllSessions.
  ///
  /// In en, this message translates to:
  /// **'Logout from All Sessions'**
  String get logoutFromAllSessions;

  /// No description provided for @youRecentlyLoggedOutFromAllSessions.
  ///
  /// In en, this message translates to:
  /// **'You recently logged out from all sessions'**
  String get youRecentlyLoggedOutFromAllSessions;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @verifyPassword.
  ///
  /// In en, this message translates to:
  /// **'Verify Password'**
  String get verifyPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @pleaseConfirmYourNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your new password'**
  String get pleaseConfirmYourNewPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @enterYourNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your new password'**
  String get enterYourNewPassword;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @youCanRequestANewCode.
  ///
  /// In en, this message translates to:
  /// **'You can request a new code'**
  String get youCanRequestANewCode;

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Code sent to'**
  String get codeSentTo;

  /// No description provided for @enterTheVerificationCodeSentToYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code sent to your phone'**
  String get enterTheVerificationCodeSentToYourPhone;

  /// No description provided for @twoFactorAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Two-Factor Authentication'**
  String get twoFactorAuthentication;

  /// No description provided for @currentPasswordIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Current password is required'**
  String get currentPasswordIsRequired;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @pleaseEnterYourCurrentPasswordToContinue.
  ///
  /// In en, this message translates to:
  /// **'Please enter your current password to continue'**
  String get pleaseEnterYourCurrentPasswordToContinue;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @yourPasswordHasBeenChangedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Your password has been changed successfully!'**
  String get yourPasswordHasBeenChangedSuccessfully;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @unexpectedMfaRequirementPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Unexpected MFA requirement. Please try again.'**
  String get unexpectedMfaRequirementPleaseTryAgain;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait '**
  String get pleaseWait;

  /// No description provided for @beforeRequestingANewCode.
  ///
  /// In en, this message translates to:
  /// **'before requesting a new code'**
  String get beforeRequestingANewCode;

  /// No description provided for @mfaVerificationSuccessful.
  ///
  /// In en, this message translates to:
  /// **'MFA verification successful'**
  String get mfaVerificationSuccessful;

  /// No description provided for @pleaseRequestANewCode.
  ///
  /// In en, this message translates to:
  /// **'Please request a new code'**
  String get pleaseRequestANewCode;

  /// No description provided for @verificationCodeSentToYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent to your phone'**
  String get verificationCodeSentToYourPhone;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @wohooYourMoneyIsOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Wohoo! your money is on the way'**
  String get wohooYourMoneyIsOnTheWay;

  /// No description provided for @withdrawRequested.
  ///
  /// In en, this message translates to:
  /// **'withdraw requested!'**
  String get withdrawRequested;

  /// No description provided for @insufficientWithdrawablePoints.
  ///
  /// In en, this message translates to:
  /// **'Insufficient withdrawable points'**
  String get insufficientWithdrawablePoints;

  /// No description provided for @maximumWithdrawalAmountIs.
  ///
  /// In en, this message translates to:
  /// **'Maximum withdrawal amount is'**
  String get maximumWithdrawalAmountIs;

  /// No description provided for @perTransaction.
  ///
  /// In en, this message translates to:
  /// **'per transaction'**
  String get perTransaction;

  /// No description provided for @youNeedAtLeast.
  ///
  /// In en, this message translates to:
  /// **'You need at least'**
  String get youNeedAtLeast;

  /// No description provided for @pointsToWithdraw.
  ///
  /// In en, this message translates to:
  /// **'points to withdraw'**
  String get pointsToWithdraw;

  /// No description provided for @minimumWithdrawThresholdIs.
  ///
  /// In en, this message translates to:
  /// **'Minimum withdraw threshold is'**
  String get minimumWithdrawThresholdIs;

  /// No description provided for @pleaseEnterValidPointsToWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid points to withdraw'**
  String get pleaseEnterValidPointsToWithdraw;

  /// No description provided for @withdrawNow.
  ///
  /// In en, this message translates to:
  /// **'Withdraw Now'**
  String get withdrawNow;

  /// No description provided for @remainingEarned.
  ///
  /// In en, this message translates to:
  /// **'Remaining (Earned):'**
  String get remainingEarned;

  /// No description provided for @pointsToMoneyRate.
  ///
  /// In en, this message translates to:
  /// **'Points to Money Rate:'**
  String get pointsToMoneyRate;

  /// No description provided for @youWillReceive.
  ///
  /// In en, this message translates to:
  /// **'You will Receive'**
  String get youWillReceive;

  /// No description provided for @withdrawPoints.
  ///
  /// In en, this message translates to:
  /// **'Withdraw Points:'**
  String get withdrawPoints;

  /// No description provided for @maxFrequency.
  ///
  /// In en, this message translates to:
  /// **'Max frequency:'**
  String get maxFrequency;

  /// No description provided for @maxPerWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Max per withdrawal:'**
  String get maxPerWithdrawal;

  /// No description provided for @minThreshold.
  ///
  /// In en, this message translates to:
  /// **'Min threshold:'**
  String get minThreshold;

  /// No description provided for @yourWithdrawalPolicy.
  ///
  /// In en, this message translates to:
  /// **'Your Withdrawal Policy:'**
  String get yourWithdrawalPolicy;

  /// No description provided for @availableEarned.
  ///
  /// In en, this message translates to:
  /// **'Available (Earned):'**
  String get availableEarned;

  /// No description provided for @stripeHostsYourPayoutDetailsUseTheButtonAboveToUpdateBankAccountAddressOrIdentityDocuments.
  ///
  /// In en, this message translates to:
  /// **'Stripe hosts your payout details. Use the button above to update bank account, address, or identity documents.'**
  String
      get stripeHostsYourPayoutDetailsUseTheButtonAboveToUpdateBankAccountAddressOrIdentityDocuments;

  /// No description provided for @changePayoutDetails.
  ///
  /// In en, this message translates to:
  /// **'Change payout details'**
  String get changePayoutDetails;

  /// No description provided for @setUpWithStripe.
  ///
  /// In en, this message translates to:
  /// **'Set up with Stripe'**
  String get setUpWithStripe;

  /// No description provided for @requirementsDue.
  ///
  /// In en, this message translates to:
  /// **'Requirements due'**
  String get requirementsDue;

  /// No description provided for @incomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get incomplete;

  /// No description provided for @detailsSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Details submitted'**
  String get detailsSubmitted;

  /// No description provided for @payoutsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Payouts enabled'**
  String get payoutsEnabled;

  /// No description provided for @stripeConnectAccount.
  ///
  /// In en, this message translates to:
  /// **'Stripe Connect account'**
  String get stripeConnectAccount;

  /// No description provided for @withdrawTo.
  ///
  /// In en, this message translates to:
  /// **'Withdraw to'**
  String get withdrawTo;

  /// No description provided for @noWithdrawalsYet.
  ///
  /// In en, this message translates to:
  /// **'No withdrawals yet.'**
  String get noWithdrawalsYet;

  /// No description provided for @noRewardHistoryFound.
  ///
  /// In en, this message translates to:
  /// **'No reward history found.'**
  String get noRewardHistoryFound;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @withdrawalsHistory.
  ///
  /// In en, this message translates to:
  /// **'Withdrawals History'**
  String get withdrawalsHistory;

  /// No description provided for @rewardsHistory.
  ///
  /// In en, this message translates to:
  /// **'Rewards History'**
  String get rewardsHistory;

  /// No description provided for @purchasedNonWithdrawable.
  ///
  /// In en, this message translates to:
  /// **'Purchased (Non-withdrawable)'**
  String get purchasedNonWithdrawable;

  /// No description provided for @earnedWithdrawable.
  ///
  /// In en, this message translates to:
  /// **'Earned (Withdrawable)'**
  String get earnedWithdrawable;

  /// No description provided for @totalPoints.
  ///
  /// In en, this message translates to:
  /// **'Total Points:'**
  String get totalPoints;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @rearwardsWithdrawals.
  ///
  /// In en, this message translates to:
  /// **'Rearwards & Withdrawals'**
  String get rearwardsWithdrawals;

  /// No description provided for @payoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Payout failed'**
  String get payoutFailed;

  /// No description provided for @withdrawalNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal not allowed'**
  String get withdrawalNotAllowed;

  /// No description provided for @failedToOpenUpdateLink.
  ///
  /// In en, this message translates to:
  /// **'Failed to open update link'**
  String get failedToOpenUpdateLink;

  /// No description provided for @unableToOpenStripeOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Unable to open Stripe onboarding'**
  String get unableToOpenStripeOnboarding;

  /// No description provided for @manageYourPayoutDetailsOnStripe.
  ///
  /// In en, this message translates to:
  /// **'Manage your payout details on Stripe'**
  String get manageYourPayoutDetailsOnStripe;

  /// No description provided for @setUpPayoutsWithStripe.
  ///
  /// In en, this message translates to:
  /// **'Set up payouts with Stripe'**
  String get setUpPayoutsWithStripe;

  /// No description provided for @connectYourAccountWithStripeToSecurelyReceivePayoutsWeUseStripeConnectExpress.
  ///
  /// In en, this message translates to:
  /// **'Connect your account with Stripe to securely receive payouts. We use Stripe Connect Express.'**
  String
      get connectYourAccountWithStripeToSecurelyReceivePayoutsWeUseStripeConnectExpress;

  /// No description provided for @setUpStripeToReceivePayouts.
  ///
  /// In en, this message translates to:
  /// **'Set up Stripe to receive payouts'**
  String get setUpStripeToReceivePayouts;

  /// No description provided for @continueOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Continue onboarding'**
  String get continueOnboarding;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @payoutMethod.
  ///
  /// In en, this message translates to:
  /// **'Payout Method'**
  String get payoutMethod;

  /// No description provided for @failedToStartOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Failed to start onboarding'**
  String get failedToStartOnboarding;

  /// No description provided for @unableToOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Unable to open link'**
  String get unableToOpenLink;

  /// No description provided for @failedToLoadStripeStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed to load Stripe status'**
  String get failedToLoadStripeStatus;

  /// No description provided for @participated.
  ///
  /// In en, this message translates to:
  /// **'Participated'**
  String get participated;

  /// No description provided for @worldRank.
  ///
  /// In en, this message translates to:
  /// **'World Rank'**
  String get worldRank;

  /// No description provided for @contestWin.
  ///
  /// In en, this message translates to:
  /// **'Contest Win'**
  String get contestWin;

  /// No description provided for @pointsTillDate.
  ///
  /// In en, this message translates to:
  /// **'Points Till Date'**
  String get pointsTillDate;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @verifyNowRefresh.
  ///
  /// In en, this message translates to:
  /// **'Verify now/Refresh'**
  String get verifyNowRefresh;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @addBio.
  ///
  /// In en, this message translates to:
  /// **'Add bio'**
  String get addBio;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio;

  /// No description provided for @addAddress.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get addAddress;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @noGenderSelected.
  ///
  /// In en, this message translates to:
  /// **'No gender selected'**
  String get noGenderSelected;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @ddMmYyyy.
  ///
  /// In en, this message translates to:
  /// **'DD/MM/YYYY'**
  String get ddMmYyyy;

  /// No description provided for @dob.
  ///
  /// In en, this message translates to:
  /// **'DOB'**
  String get dob;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @preferNoToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer no to say'**
  String get preferNoToSay;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @tooManyRequestsPleaseTryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again later.'**
  String get tooManyRequestsPleaseTryAgainLater;

  /// No description provided for @userAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'User account not found'**
  String get userAccountNotFound;

  /// No description provided for @pleaseTryAgainRecentLoginRequiredForSecurity.
  ///
  /// In en, this message translates to:
  /// **'Please try again. Recent login required for security.'**
  String get pleaseTryAgainRecentLoginRequiredForSecurity;

  /// No description provided for @invalidEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get invalidEmailAddress;

  /// No description provided for @emailAlreadyInUseByAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'Email already in use by another account'**
  String get emailAlreadyInUseByAnotherAccount;

  /// No description provided for @errorUpdatingProfile.
  ///
  /// In en, this message translates to:
  /// **'Error updating profile'**
  String get errorUpdatingProfile;

  /// No description provided for @emailUpdateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Email update cancelled'**
  String get emailUpdateCancelled;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forSecurityReasonsPleaseEnterYourPasswordToUpdateYourEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'For security reasons, please enter your password to update your email address.'**
  String get forSecurityReasonsPleaseEnterYourPasswordToUpdateYourEmailAddress;

  /// No description provided for @reauthenticationRequired.
  ///
  /// In en, this message translates to:
  /// **'Reauthentication Required'**
  String get reauthenticationRequired;

  /// No description provided for @failedToSaveProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to save profile'**
  String get failedToSaveProfile;

  /// No description provided for @profileUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdatedSuccessfully;

  /// No description provided for @errorSelectingImage.
  ///
  /// In en, this message translates to:
  /// **'Error selecting image'**
  String get errorSelectingImage;

  /// No description provided for @failedToUploadWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload wallpaper'**
  String get failedToUploadWallpaper;

  /// No description provided for @wallpaperUploadedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper uploaded successfully'**
  String get wallpaperUploadedSuccessfully;

  /// No description provided for @failedToLoadWallpapers.
  ///
  /// In en, this message translates to:
  /// **'Failed to load wallpapers'**
  String get failedToLoadWallpapers;

  /// No description provided for @noDefaultWallpapersAvailable.
  ///
  /// In en, this message translates to:
  /// **'No default wallpapers available'**
  String get noDefaultWallpapersAvailable;

  /// No description provided for @defaultWallpapers.
  ///
  /// In en, this message translates to:
  /// **'Default Wallpapers'**
  String get defaultWallpapers;

  /// No description provided for @recentWallpapers.
  ///
  /// In en, this message translates to:
  /// **'Recent Wallpapers'**
  String get recentWallpapers;

  /// No description provided for @joinMeOnChattickSecurePrivateMessaging.
  ///
  /// In en, this message translates to:
  /// **'Join me on Chattick - secure, private messaging! '**
  String get joinMeOnChattickSecurePrivateMessaging;

  /// No description provided for @yourReferralCode.
  ///
  /// In en, this message translates to:
  /// **'Your Referral Code'**
  String get yourReferralCode;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get copyCode;

  /// No description provided for @shareLink.
  ///
  /// In en, this message translates to:
  /// **'Share Link'**
  String get shareLink;

  /// No description provided for @totalEarnings.
  ///
  /// In en, this message translates to:
  /// **'Total Earnings'**
  String get totalEarnings;

  /// No description provided for @referrals.
  ///
  /// In en, this message translates to:
  /// **'Referrals'**
  String get referrals;

  /// No description provided for @howItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it Works'**
  String get howItWorks;

  /// No description provided for @shareYourLink.
  ///
  /// In en, this message translates to:
  /// **'Share Your Link'**
  String get shareYourLink;

  /// No description provided for @sendYourUniqueReferralLinkToFriends.
  ///
  /// In en, this message translates to:
  /// **'Send your unique referral link to friends'**
  String get sendYourUniqueReferralLinkToFriends;

  /// No description provided for @theySignUp.
  ///
  /// In en, this message translates to:
  /// **'They Sign Up'**
  String get theySignUp;

  /// No description provided for @yourFriendsDownloadAndRegisterUsingYourLink.
  ///
  /// In en, this message translates to:
  /// **'Your friends register using your link or using your referral code'**
  String get yourFriendsDownloadAndRegisterUsingYourLink;

  /// No description provided for @earnRewards.
  ///
  /// In en, this message translates to:
  /// **'Earn Rewards'**
  String get earnRewards;

  /// No description provided for @getRewardedWhenYourFriendsMakePurchases.
  ///
  /// In en, this message translates to:
  /// **'Get rewarded when your friends make purchases'**
  String get getRewardedWhenYourFriendsMakePurchases;

  /// No description provided for @noReferralsYet.
  ///
  /// In en, this message translates to:
  /// **'No Referrals Yet'**
  String get noReferralsYet;

  /// No description provided for @shareYourReferralLinkToStartEarning.
  ///
  /// In en, this message translates to:
  /// **'Share your referral link to start earning!'**
  String get shareYourReferralLinkToStartEarning;

  /// No description provided for @yourReferrals.
  ///
  /// In en, this message translates to:
  /// **'Your Referrals'**
  String get yourReferrals;

  /// No description provided for @unknownDate.
  ///
  /// In en, this message translates to:
  /// **'Unknown date'**
  String get unknownDate;

  /// No description provided for @joined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get joined;

  /// No description provided for @earned.
  ///
  /// In en, this message translates to:
  /// **'earned'**
  String get earned;

  /// No description provided for @failedToLoadStats.
  ///
  /// In en, this message translates to:
  /// **'Failed to load stats'**
  String get failedToLoadStats;

  /// No description provided for @uploadFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Upload from Gallery'**
  String get uploadFromGallery;

  /// No description provided for @wallpaperOptions.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper Options'**
  String get wallpaperOptions;

  /// No description provided for @noWallpaperSelected.
  ///
  /// In en, this message translates to:
  /// **'No wallpaper selected'**
  String get noWallpaperSelected;

  /// No description provided for @selectGroupWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Select Group Wallpaper'**
  String get selectGroupWallpaper;

  /// No description provided for @clearMessagesOnScreenOff.
  ///
  /// In en, this message translates to:
  /// **'Clear Messages on Screen Off'**
  String get clearMessagesOnScreenOff;

  /// No description provided for @deleteUnsentMessages.
  ///
  /// In en, this message translates to:
  /// **'Delete Unsent Messages'**
  String get deleteUnsentMessages;

  /// No description provided for @deleteSeenMessages.
  ///
  /// In en, this message translates to:
  /// **'Delete Seen Messages'**
  String get deleteSeenMessages;

  /// No description provided for @messageDisappearing.
  ///
  /// In en, this message translates to:
  /// **'Message Disappearing'**
  String get messageDisappearing;

  /// No description provided for @sendInvitations.
  ///
  /// In en, this message translates to:
  /// **'Send Invitations'**
  String get sendInvitations;

  /// No description provided for @shareLinks.
  ///
  /// In en, this message translates to:
  /// **'Share Links'**
  String get shareLinks;

  /// No description provided for @fileSharing.
  ///
  /// In en, this message translates to:
  /// **'File Sharing'**
  String get fileSharing;

  /// No description provided for @videoCalls.
  ///
  /// In en, this message translates to:
  /// **'Video Calls'**
  String get videoCalls;

  /// No description provided for @audioCalls.
  ///
  /// In en, this message translates to:
  /// **'Audio Calls'**
  String get audioCalls;

  /// No description provided for @sendMessages.
  ///
  /// In en, this message translates to:
  /// **'Send Messages'**
  String get sendMessages;

  /// No description provided for @configureGroupMemberPermissions.
  ///
  /// In en, this message translates to:
  /// **'Configure group member permissions'**
  String get configureGroupMemberPermissions;

  /// No description provided for @groupPermissions.
  ///
  /// In en, this message translates to:
  /// **'Group Permissions'**
  String get groupPermissions;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'Recording...'**
  String get recording;

  /// No description provided for @onlyAdminsCanStartVoiceCalls.
  ///
  /// In en, this message translates to:
  /// **'Only admins can start voice calls'**
  String get onlyAdminsCanStartVoiceCalls;

  /// No description provided for @cannotStartVoiceCallNoNetworkConnection.
  ///
  /// In en, this message translates to:
  /// **'Cannot start voice call: No network connection'**
  String get cannotStartVoiceCallNoNetworkConnection;

  /// No description provided for @onlyAdminsCanStartVideoCalls.
  ///
  /// In en, this message translates to:
  /// **'Only admins can start video calls'**
  String get onlyAdminsCanStartVideoCalls;

  /// No description provided for @cannotStartVideoCallNoNetworkConnection.
  ///
  /// In en, this message translates to:
  /// **'Cannot start video call: No network connection'**
  String get cannotStartVideoCallNoNetworkConnection;

  /// No description provided for @acceptedGroupSettings.
  ///
  /// In en, this message translates to:
  /// **'accepted group settings'**
  String get acceptedGroupSettings;

  /// No description provided for @rejectedGroupSettings.
  ///
  /// In en, this message translates to:
  /// **'rejected group settings'**
  String get rejectedGroupSettings;

  /// No description provided for @screenshots.
  ///
  /// In en, this message translates to:
  /// **'Screenshots'**
  String get screenshots;

  /// No description provided for @messageCopy.
  ///
  /// In en, this message translates to:
  /// **'Message Copy'**
  String get messageCopy;

  /// No description provided for @messageForwarding.
  ///
  /// In en, this message translates to:
  /// **'Message Forwarding'**
  String get messageForwarding;

  /// No description provided for @messageSharing.
  ///
  /// In en, this message translates to:
  /// **'Message Sharing'**
  String get messageSharing;

  /// No description provided for @messageExport.
  ///
  /// In en, this message translates to:
  /// **'Message Export'**
  String get messageExport;

  /// No description provided for @messageDeliveryStatus.
  ///
  /// In en, this message translates to:
  /// **'Message Delivery Status'**
  String get messageDeliveryStatus;

  /// No description provided for @saveMediaToGallery.
  ///
  /// In en, this message translates to:
  /// **'Save Media to Gallery'**
  String get saveMediaToGallery;

  /// No description provided for @wantsToChangeGroupSetting.
  ///
  /// In en, this message translates to:
  /// **'wants to change group setting'**
  String get wantsToChangeGroupSetting;

  /// No description provided for @wantToChangeFollowingGroupSettings.
  ///
  /// In en, this message translates to:
  /// **'want to change following group settings'**
  String get wantToChangeFollowingGroupSettings;

  /// No description provided for @groupMembersMembercount.
  ///
  /// In en, this message translates to:
  /// **'\'Group Members:\' \$memberCount'**
  String get groupMembersMembercount;

  /// No description provided for @groupMembers.
  ///
  /// In en, this message translates to:
  /// **'Group Members:'**
  String get groupMembers;

  /// No description provided for @updateSettings.
  ///
  /// In en, this message translates to:
  /// **'Update Settings'**
  String get updateSettings;

  /// No description provided for @requestChanges.
  ///
  /// In en, this message translates to:
  /// **'Request Changes'**
  String get requestChanges;

  /// No description provided for @updating.
  ///
  /// In en, this message translates to:
  /// **'Updating...'**
  String get updating;

  /// No description provided for @sendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Sending Requests...'**
  String get sendingRequests;

  /// No description provided for @allowSavingMediaFromThisGroupChatToGallery.
  ///
  /// In en, this message translates to:
  /// **'Allow saving media from this group chat to gallery'**
  String get allowSavingMediaFromThisGroupChatToGallery;

  /// No description provided for @showMessageDeliveryStatusInThisGroupChat.
  ///
  /// In en, this message translates to:
  /// **'Show message delivery status in this group chat'**
  String get showMessageDeliveryStatusInThisGroupChat;

  /// No description provided for @allowExportingMessagesFromThisGroupChat.
  ///
  /// In en, this message translates to:
  /// **'Allow exporting messages from this group chat'**
  String get allowExportingMessagesFromThisGroupChat;

  /// No description provided for @allowSharingMessagesFromThisGroupChat.
  ///
  /// In en, this message translates to:
  /// **'Allow sharing messages from this group chat'**
  String get allowSharingMessagesFromThisGroupChat;

  /// No description provided for @allowForwardingMessagesFromThisGroupChat.
  ///
  /// In en, this message translates to:
  /// **'Allow forwarding messages from this group chat'**
  String get allowForwardingMessagesFromThisGroupChat;

  /// No description provided for @allowCopyingMessagesFromThisGroupChat.
  ///
  /// In en, this message translates to:
  /// **'Allow copying messages from this group chat'**
  String get allowCopyingMessagesFromThisGroupChat;

  /// No description provided for @allowTakingScreenshotsOfThisGroupChat.
  ///
  /// In en, this message translates to:
  /// **'Allow taking screenshots of this group chat'**
  String get allowTakingScreenshotsOfThisGroupChat;

  /// No description provided for @privacySecurity.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security'**
  String get privacySecurity;

  /// No description provided for @youCanRequestChangesToTheseSettingsGroupAdminsWillReviewAndApproveYourRequests.
  ///
  /// In en, this message translates to:
  /// **'You can request changes to these settings. Group admins will review and approve your requests.'**
  String
      get youCanRequestChangesToTheseSettingsGroupAdminsWillReviewAndApproveYourRequests;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get member;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @groupSharedSettings.
  ///
  /// In en, this message translates to:
  /// **'Group Shared Settings'**
  String get groupSharedSettings;

  /// No description provided for @areYouSureYouWantToResetAllSharedSettingsToTheirDefaultValues.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reset all shared settings to their default values?'**
  String get areYouSureYouWantToResetAllSharedSettingsToTheirDefaultValues;

  /// No description provided for @resetToDefaults.
  ///
  /// In en, this message translates to:
  /// **'Reset to Defaults'**
  String get resetToDefaults;

  /// No description provided for @failedToUpdateSharedSettings.
  ///
  /// In en, this message translates to:
  /// **'Failed to update shared settings'**
  String get failedToUpdateSharedSettings;

  /// No description provided for @settingsChangeRequestsSentToGroupAdmins.
  ///
  /// In en, this message translates to:
  /// **'Settings change requests sent to group admins'**
  String get settingsChangeRequestsSentToGroupAdmins;

  /// No description provided for @sharedSettingsUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Shared settings updated successfully'**
  String get sharedSettingsUpdatedSuccessfully;

  /// No description provided for @youHaveLeftTheGroup.
  ///
  /// In en, this message translates to:
  /// **'You have left the group'**
  String get youHaveLeftTheGroup;

  /// No description provided for @failedToSendLeaveNotificationError.
  ///
  /// In en, this message translates to:
  /// **'Failed to send leave notification: \$error'**
  String get failedToSendLeaveNotificationError;

  /// No description provided for @leftTheGroup.
  ///
  /// In en, this message translates to:
  /// **'left the group'**
  String get leftTheGroup;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @areYouSureYouWantToLeaveTheGroup.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to leave the group?'**
  String get areYouSureYouWantToLeaveTheGroup;

  /// No description provided for @leaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Leave Group'**
  String get leaveGroup;

  /// No description provided for @asTheOnlyAdminYouCannotLeaveTheGroupPleaseAppointANewAdminFirst.
  ///
  /// In en, this message translates to:
  /// **'As the only admin, you cannot leave the group. Please appoint a new admin first.'**
  String get asTheOnlyAdminYouCannotLeaveTheGroupPleaseAppointANewAdminFirst;

  /// No description provided for @muteMessages.
  ///
  /// In en, this message translates to:
  /// **'Mute Messages'**
  String get muteMessages;

  /// No description provided for @muteVideoCalls.
  ///
  /// In en, this message translates to:
  /// **'Mute Video Calls'**
  String get muteVideoCalls;

  /// No description provided for @muteVoiceCalls.
  ///
  /// In en, this message translates to:
  /// **'Mute Voice Calls'**
  String get muteVoiceCalls;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @customGroupSettings.
  ///
  /// In en, this message translates to:
  /// **'Custom Group Settings'**
  String get customGroupSettings;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @clearMessagesOffScreen.
  ///
  /// In en, this message translates to:
  /// **'Clear Messages (Off Screen)'**
  String get clearMessagesOffScreen;

  /// No description provided for @sendGroupInvitation.
  ///
  /// In en, this message translates to:
  /// **'Send Group Invitation'**
  String get sendGroupInvitation;

  /// No description provided for @allowLinks.
  ///
  /// In en, this message translates to:
  /// **'Allow Links'**
  String get allowLinks;

  /// No description provided for @allowVideoCalls.
  ///
  /// In en, this message translates to:
  /// **'Allow Video Calls'**
  String get allowVideoCalls;

  /// No description provided for @allowAudioCalls.
  ///
  /// In en, this message translates to:
  /// **'Allow Audio Calls'**
  String get allowAudioCalls;

  /// No description provided for @allowMessages.
  ///
  /// In en, this message translates to:
  /// **'Allow Messages'**
  String get allowMessages;

  /// No description provided for @isNowAnAdmin.
  ///
  /// In en, this message translates to:
  /// **'is now an admin'**
  String get isNowAnAdmin;

  /// No description provided for @anAdmin.
  ///
  /// In en, this message translates to:
  /// **'an admin?'**
  String get anAdmin;

  /// No description provided for @made.
  ///
  /// In en, this message translates to:
  /// **'made'**
  String get made;

  /// No description provided for @makeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Make Admin'**
  String get makeAdmin;

  /// No description provided for @areYouSureYouWantToMake.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to make'**
  String get areYouSureYouWantToMake;

  /// No description provided for @hasBeenRemovedFromTheGroup.
  ///
  /// In en, this message translates to:
  /// **'has been removed from the group'**
  String get hasBeenRemovedFromTheGroup;

  /// No description provided for @removed.
  ///
  /// In en, this message translates to:
  /// **'removed'**
  String get removed;

  /// No description provided for @fromGroup.
  ///
  /// In en, this message translates to:
  /// **'From group'**
  String get fromGroup;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @areYouSureYouWantToRemove.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove'**
  String get areYouSureYouWantToRemove;

  /// No description provided for @fromTheGroup.
  ///
  /// In en, this message translates to:
  /// **'from the group?'**
  String get fromTheGroup;

  /// No description provided for @removeMember.
  ///
  /// In en, this message translates to:
  /// **'Remove Member'**
  String get removeMember;

  /// No description provided for @reportGroup.
  ///
  /// In en, this message translates to:
  /// **'Report Group'**
  String get reportGroup;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @searchMembers.
  ///
  /// In en, this message translates to:
  /// **'Search members'**
  String get searchMembers;

  /// No description provided for @addMembers.
  ///
  /// In en, this message translates to:
  /// **'Add Members'**
  String get addMembers;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @mediaLinksAndDocs.
  ///
  /// In en, this message translates to:
  /// **'Media, Links and Docs'**
  String get mediaLinksAndDocs;

  /// No description provided for @cannotStartVideoCallNoInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'Cannot start video call: No internet connection'**
  String get cannotStartVideoCallNoInternetConnection;

  /// No description provided for @audio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audio;

  /// No description provided for @cannotStartVoiceCallNoInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'Cannot start voice call: No internet connection'**
  String get cannotStartVoiceCallNoInternetConnection;

  /// No description provided for @addMember.
  ///
  /// In en, this message translates to:
  /// **'Add Member'**
  String get addMember;

  /// No description provided for @onlyAdminsCanAddMembers.
  ///
  /// In en, this message translates to:
  /// **'Only admins can add members'**
  String get onlyAdminsCanAddMembers;

  /// No description provided for @noDescription.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get noDescription;

  /// No description provided for @editGroupProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Group Profile'**
  String get editGroupProfile;

  /// No description provided for @groupInfo.
  ///
  /// In en, this message translates to:
  /// **'Group Info'**
  String get groupInfo;

  /// No description provided for @failedToLeaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Failed to leave group'**
  String get failedToLeaveGroup;

  /// No description provided for @youHaveDeclinedTheGroupInvitation.
  ///
  /// In en, this message translates to:
  /// **'You have declined the group invitation'**
  String get youHaveDeclinedTheGroupInvitation;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @messageNotFoundOrMayHaveBeenDeleted.
  ///
  /// In en, this message translates to:
  /// **'Message not found or may have been deleted'**
  String get messageNotFoundOrMayHaveBeenDeleted;

  /// No description provided for @onlyGroupAdminsCanEditTheGroupProfile.
  ///
  /// In en, this message translates to:
  /// **'Only group admins can edit the group profile'**
  String get onlyGroupAdminsCanEditTheGroupProfile;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @enterGroupDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Enter group description (optional)'**
  String get enterGroupDescriptionOptional;

  /// No description provided for @groupDescription.
  ///
  /// In en, this message translates to:
  /// **'Group Description'**
  String get groupDescription;

  /// No description provided for @enterGroupName.
  ///
  /// In en, this message translates to:
  /// **'Enter group name'**
  String get enterGroupName;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get groupName;

  /// No description provided for @removeCoverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove Cover Photo'**
  String get removeCoverPhoto;

  /// No description provided for @removeGroupPhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove Group Photo'**
  String get removeGroupPhoto;

  /// No description provided for @failedToTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Failed to take photo'**
  String get failedToTakePhoto;

  /// No description provided for @takeCoverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Cover Photo'**
  String get takeCoverPhoto;

  /// No description provided for @takeGroupPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Group Photo'**
  String get takeGroupPhoto;

  /// No description provided for @chooseCoverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose Cover Photo'**
  String get chooseCoverPhoto;

  /// No description provided for @chooseGroupPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose Group Photo'**
  String get chooseGroupPhoto;

  /// No description provided for @failedToUpdateGroupProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to update group profile'**
  String get failedToUpdateGroupProfile;

  /// No description provided for @groupProfileUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Group profile updated successfully'**
  String get groupProfileUpdatedSuccessfully;

  /// No description provided for @onlyAdminsCanEditGroupProfile.
  ///
  /// In en, this message translates to:
  /// **'Only admins can edit group profile'**
  String get onlyAdminsCanEditGroupProfile;

  /// No description provided for @failedToPickCoverImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick cover image'**
  String get failedToPickCoverImage;

  /// No description provided for @failedToPickGroupImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick group image'**
  String get failedToPickGroupImage;

  /// No description provided for @addSelectedMembers.
  ///
  /// In en, this message translates to:
  /// **'Add Selected Members'**
  String get addSelectedMembers;

  /// No description provided for @failedToAddMembers.
  ///
  /// In en, this message translates to:
  /// **'Failed to add members'**
  String get failedToAddMembers;

  /// No description provided for @failedToInviteMember.
  ///
  /// In en, this message translates to:
  /// **'Failed to invite member'**
  String get failedToInviteMember;

  /// No description provided for @successfullyInvitedMembers.
  ///
  /// In en, this message translates to:
  /// **'Successfully invited members'**
  String get successfullyInvitedMembers;

  /// No description provided for @pleaseSelectAtLeastOneContactToInvite.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one contact to invite'**
  String get pleaseSelectAtLeastOneContactToInvite;

  /// No description provided for @errorLoadingContacts.
  ///
  /// In en, this message translates to:
  /// **'Error loading contacts'**
  String get errorLoadingContacts;

  /// No description provided for @noContactsAvailableToAdd.
  ///
  /// In en, this message translates to:
  /// **'No contacts available to add'**
  String get noContactsAvailableToAdd;

  /// No description provided for @noContactsFoundFor.
  ///
  /// In en, this message translates to:
  /// **'No contacts found for '**
  String get noContactsFoundFor;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get selected;

  /// No description provided for @searchContactsToInvite.
  ///
  /// In en, this message translates to:
  /// **'Search contacts to invite'**
  String get searchContactsToInvite;

  /// No description provided for @errorFetchingGroups.
  ///
  /// In en, this message translates to:
  /// **'Error fetching groups'**
  String get errorFetchingGroups;

  /// No description provided for @noGroupsFound.
  ///
  /// In en, this message translates to:
  /// **'No groups found'**
  String get noGroupsFound;

  /// No description provided for @createNewGroup.
  ///
  /// In en, this message translates to:
  /// **'Create New Group'**
  String get createNewGroup;

  /// No description provided for @yourGroups.
  ///
  /// In en, this message translates to:
  /// **'Your Groups'**
  String get yourGroups;

  /// No description provided for @manageGroups.
  ///
  /// In en, this message translates to:
  /// **'Manage Groups'**
  String get manageGroups;

  /// No description provided for @createGroup.
  ///
  /// In en, this message translates to:
  /// **'Create Group'**
  String get createGroup;

  /// No description provided for @failedToCreateGroup.
  ///
  /// In en, this message translates to:
  /// **'Failed to create group'**
  String get failedToCreateGroup;

  /// No description provided for @groupCreatedAndInvitationsSentSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Group created and invitations sent successfully'**
  String get groupCreatedAndInvitationsSentSuccessfully;

  /// No description provided for @searchForContactsToInvite.
  ///
  /// In en, this message translates to:
  /// **'Search for contacts to invite'**
  String get searchForContactsToInvite;

  /// No description provided for @noContactsFound.
  ///
  /// In en, this message translates to:
  /// **'No contacts found'**
  String get noContactsFound;

  /// No description provided for @groupDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Group Description (Optional)'**
  String get groupDescriptionOptional;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Photo'**
  String get addPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get removePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @failedToPickImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick image'**
  String get failedToPickImage;

  /// No description provided for @requestSentSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Request sent successfully'**
  String get requestSentSuccessfully;

  /// No description provided for @failedToSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to send request'**
  String get failedToSendRequest;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @addAMessageOptional.
  ///
  /// In en, this message translates to:
  /// **'Add a message (optional)'**
  String get addAMessageOptional;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get sendRequest;

  /// No description provided for @request.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get request;

  /// No description provided for @requested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get requested;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blocked;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @failedToAcceptRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to accept request'**
  String get failedToAcceptRequest;

  /// No description provided for @requestHasBeenAccepted.
  ///
  /// In en, this message translates to:
  /// **'Request has been accepted'**
  String get requestHasBeenAccepted;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @failedToRejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to reject request'**
  String get failedToRejectRequest;

  /// No description provided for @requestHasBeenRejected.
  ///
  /// In en, this message translates to:
  /// **'Request has been rejected'**
  String get requestHasBeenRejected;

  /// No description provided for @videoCall.
  ///
  /// In en, this message translates to:
  /// **'Video Call'**
  String get videoCall;

  /// No description provided for @voiceChat.
  ///
  /// In en, this message translates to:
  /// **'Voice Chat'**
  String get voiceChat;

  /// No description provided for @areYouSureYouWantToDeleteThisContact.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this contact'**
  String get areYouSureYouWantToDeleteThisContact;

  /// No description provided for @deleteContact.
  ///
  /// In en, this message translates to:
  /// **'Delete Contact'**
  String get deleteContact;

  /// No description provided for @failedToBlockContact.
  ///
  /// In en, this message translates to:
  /// **'Failed to block contact'**
  String get failedToBlockContact;

  /// No description provided for @contactHasBeenBlocked.
  ///
  /// In en, this message translates to:
  /// **'Contact has been blocked'**
  String get contactHasBeenBlocked;

  /// No description provided for @areYouSureYouWantToBlockThisContact.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to block this contact'**
  String get areYouSureYouWantToBlockThisContact;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @blockContact.
  ///
  /// In en, this message translates to:
  /// **'Block Contact'**
  String get blockContact;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get invite;

  /// No description provided for @activeOnly.
  ///
  /// In en, this message translates to:
  /// **'Active Only'**
  String get activeOnly;

  /// No description provided for @sentRequest.
  ///
  /// In en, this message translates to:
  /// **'Sent Request'**
  String get sentRequest;

  /// No description provided for @noContactsIn.
  ///
  /// In en, this message translates to:
  /// **'No contacts in '**
  String get noContactsIn;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'list'**
  String get list;

  /// No description provided for @selectACustomListToViewContacts.
  ///
  /// In en, this message translates to:
  /// **'Select a custom list to view contacts'**
  String get selectACustomListToViewContacts;

  /// No description provided for @contactListUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Contact list updated successfully'**
  String get contactListUpdatedSuccessfully;

  /// No description provided for @failedToDeleteContact.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete contact'**
  String get failedToDeleteContact;

  /// No description provided for @sendMessageToThatList.
  ///
  /// In en, this message translates to:
  /// **'Send Message to that list'**
  String get sendMessageToThatList;

  /// No description provided for @errorLoadingContactsFromList.
  ///
  /// In en, this message translates to:
  /// **'Error loading contacts from list'**
  String get errorLoadingContactsFromList;

  /// No description provided for @loadingContacts.
  ///
  /// In en, this message translates to:
  /// **'Loading contacts...'**
  String get loadingContacts;

  /// No description provided for @failedToSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to send message'**
  String get failedToSendMessage;

  /// No description provided for @messageSentSuccessfullyToAllContactsInTheList.
  ///
  /// In en, this message translates to:
  /// **'Message sent successfully to all contacts in the list'**
  String get messageSentSuccessfullyToAllContactsInTheList;

  /// No description provided for @noContactsFoundInTheSelectedList.
  ///
  /// In en, this message translates to:
  /// **'No contacts found in the selected list'**
  String get noContactsFoundInTheSelectedList;

  /// No description provided for @pleaseEnterAMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a message'**
  String get pleaseEnterAMessage;

  /// No description provided for @pleaseSelectACustomListFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select a custom list first'**
  String get pleaseSelectACustomListFirst;

  /// No description provided for @errorLoadingCustomLists.
  ///
  /// In en, this message translates to:
  /// **'Error loading custom lists'**
  String get errorLoadingCustomLists;

  /// No description provided for @tapToCreateACustomList.
  ///
  /// In en, this message translates to:
  /// **'Tap + to create a custom list'**
  String get tapToCreateACustomList;

  /// No description provided for @usernamePhoneEmail.
  ///
  /// In en, this message translates to:
  /// **'Username/Phone/Email'**
  String get usernamePhoneEmail;

  /// No description provided for @customContactLists.
  ///
  /// In en, this message translates to:
  /// **'Custom Contact lists'**
  String get customContactLists;

  /// No description provided for @listNameAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'List name already exists'**
  String get listNameAlreadyExists;

  /// No description provided for @addContacts.
  ///
  /// In en, this message translates to:
  /// **'Add Contacts'**
  String get addContacts;

  /// No description provided for @contactsAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Contacts added successfully'**
  String get contactsAddedSuccessfully;

  /// No description provided for @failedToAddContacts.
  ///
  /// In en, this message translates to:
  /// **'Failed to add contacts'**
  String get failedToAddContacts;

  /// No description provided for @contactListSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Contact list saved successfully'**
  String get contactListSavedSuccessfully;

  /// No description provided for @failedToSaveContactList.
  ///
  /// In en, this message translates to:
  /// **'Failed to save contact list'**
  String get failedToSaveContactList;

  /// No description provided for @pleaseSelectAtLeastOneContact.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one contact'**
  String get pleaseSelectAtLeastOneContact;

  /// No description provided for @pleaseEnterAValidListName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid list name'**
  String get pleaseEnterAValidListName;

  /// No description provided for @searchForContacts.
  ///
  /// In en, this message translates to:
  /// **'Search for contacts'**
  String get searchForContacts;

  /// No description provided for @allContactsAreAlreadyInThisList.
  ///
  /// In en, this message translates to:
  /// **'All contacts are already in this list'**
  String get allContactsAreAlreadyInThisList;

  /// No description provided for @emailUsernamePhone.
  ///
  /// In en, this message translates to:
  /// **'Email/Username/Phone'**
  String get emailUsernamePhone;

  /// No description provided for @createCustomList.
  ///
  /// In en, this message translates to:
  /// **'Create Custom List'**
  String get createCustomList;

  /// No description provided for @addContactsToChat.
  ///
  /// In en, this message translates to:
  /// **'Add contacts to chat'**
  String get addContactsToChat;

  /// No description provided for @nameUsernamePhone.
  ///
  /// In en, this message translates to:
  /// **'Name/Username/Phone'**
  String get nameUsernamePhone;

  /// No description provided for @manageContacts.
  ///
  /// In en, this message translates to:
  /// **'Manage Contacts'**
  String get manageContacts;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @errorLoadingBlockedContacts.
  ///
  /// In en, this message translates to:
  /// **'Error loading blocked contacts'**
  String get errorLoadingBlockedContacts;

  /// No description provided for @unblockedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Unblocked successfully'**
  String get unblockedSuccessfully;

  /// No description provided for @youDonTHaveAnyBlockedContacts.
  ///
  /// In en, this message translates to:
  /// **'You don’t have any Blocked contacts'**
  String get youDonTHaveAnyBlockedContacts;

  /// No description provided for @blockedContacts.
  ///
  /// In en, this message translates to:
  /// **'Blocked Contacts'**
  String get blockedContacts;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @failedToLoadVideo.
  ///
  /// In en, this message translates to:
  /// **'Failed to load video'**
  String get failedToLoadVideo;

  /// No description provided for @errorLoadingVideo.
  ///
  /// In en, this message translates to:
  /// **'Error loading video'**
  String get errorLoadingVideo;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @ticket.
  ///
  /// In en, this message translates to:
  /// **'Ticket '**
  String get ticket;

  /// No description provided for @noTutorialsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No tutorials available'**
  String get noTutorialsAvailable;

  /// No description provided for @noTutorialsMatchYourSearch.
  ///
  /// In en, this message translates to:
  /// **'No tutorials match your search'**
  String get noTutorialsMatchYourSearch;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @tutorials.
  ///
  /// In en, this message translates to:
  /// **'Tutorials'**
  String get tutorials;

  /// No description provided for @unsupportedTutorialType.
  ///
  /// In en, this message translates to:
  /// **'Unsupported tutorial type'**
  String get unsupportedTutorialType;

  /// No description provided for @thisTutorialHasNoContentAvailable.
  ///
  /// In en, this message translates to:
  /// **'This tutorial has no content available'**
  String get thisTutorialHasNoContentAvailable;

  /// No description provided for @failedToLoadTutorials.
  ///
  /// In en, this message translates to:
  /// **'Failed to load tutorials'**
  String get failedToLoadTutorials;

  /// No description provided for @failedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get failedToLoad;

  /// No description provided for @noRequestsYet.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get noRequestsYet;

  /// No description provided for @requestList.
  ///
  /// In en, this message translates to:
  /// **'Request List'**
  String get requestList;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get submitting;

  /// No description provided for @submitATicket.
  ///
  /// In en, this message translates to:
  /// **'Submit a ticket'**
  String get submitATicket;

  /// No description provided for @attachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get attachment;

  /// No description provided for @maximum1000Characters.
  ///
  /// In en, this message translates to:
  /// **'Maximum 1000 characters'**
  String get maximum1000Characters;

  /// No description provided for @minimum30Characters.
  ///
  /// In en, this message translates to:
  /// **'Minimum 30 characters'**
  String get minimum30Characters;

  /// No description provided for @messageIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Message is required'**
  String get messageIsRequired;

  /// No description provided for @maximum100Characters.
  ///
  /// In en, this message translates to:
  /// **'Maximum 100 characters'**
  String get maximum100Characters;

  /// No description provided for @minimum10Characters.
  ///
  /// In en, this message translates to:
  /// **'Minimum 10 characters'**
  String get minimum10Characters;

  /// No description provided for @subjectIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Subject is required'**
  String get subjectIsRequired;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @subCategory.
  ///
  /// In en, this message translates to:
  /// **'Sub-category'**
  String get subCategory;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @submitANewRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit a new Request'**
  String get submitANewRequest;

  /// No description provided for @supportRequest.
  ///
  /// In en, this message translates to:
  /// **'Support Request'**
  String get supportRequest;

  /// No description provided for @failedToSubmit.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit'**
  String get failedToSubmit;

  /// No description provided for @ticketSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Ticket submitted'**
  String get ticketSubmitted;

  /// No description provided for @failedToUpload.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload'**
  String get failedToUpload;

  /// No description provided for @messageMustBeAtLeast30Characters.
  ///
  /// In en, this message translates to:
  /// **'Message must be at least 30 characters'**
  String get messageMustBeAtLeast30Characters;

  /// No description provided for @subjectMustBeAtLeast10Characters.
  ///
  /// In en, this message translates to:
  /// **'Subject must be at least 10 characters'**
  String get subjectMustBeAtLeast10Characters;

  /// No description provided for @subjectAndMessageAreRequired.
  ///
  /// In en, this message translates to:
  /// **'Subject and message are required'**
  String get subjectAndMessageAreRequired;

  /// No description provided for @pleaseSelectCategoryAndSubCategory.
  ///
  /// In en, this message translates to:
  /// **'Please select category and sub-category'**
  String get pleaseSelectCategoryAndSubCategory;

  /// No description provided for @noAttachments.
  ///
  /// In en, this message translates to:
  /// **'No attachments'**
  String get noAttachments;

  /// No description provided for @addAttachment.
  ///
  /// In en, this message translates to:
  /// **'Add attachment'**
  String get addAttachment;

  /// No description provided for @uploadComplete.
  ///
  /// In en, this message translates to:
  /// **'Upload complete'**
  String get uploadComplete;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @updated.
  ///
  /// In en, this message translates to:
  /// **' (Updated)'**
  String get updated;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get created;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @requestNotFound.
  ///
  /// In en, this message translates to:
  /// **'Request not found'**
  String get requestNotFound;

  /// No description provided for @noFaqsFound.
  ///
  /// In en, this message translates to:
  /// **'No FAQs found'**
  String get noFaqsFound;

  /// No description provided for @frequentlyAskedQuestions.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get frequentlyAskedQuestions;

  /// No description provided for @faqs.
  ///
  /// In en, this message translates to:
  /// **'FAQs'**
  String get faqs;

  /// No description provided for @errorUpdatingRealTimeStatus.
  ///
  /// In en, this message translates to:
  /// **'Error updating real-time status'**
  String get errorUpdatingRealTimeStatus;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @inviteEarnPoints.
  ///
  /// In en, this message translates to:
  /// **'Invite & Earn Points'**
  String get inviteEarnPoints;

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storage;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @languageDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language for the app interface'**
  String get languageDescription;

  /// No description provided for @languageChangedTo.
  ///
  /// In en, this message translates to:
  /// **'Language changed to'**
  String get languageChangedTo;

  /// No description provided for @multiFactorAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Multi Factor Authentication'**
  String get multiFactorAuthentication;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @chats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chats;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @paymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment Methods'**
  String get paymentMethods;

  /// No description provided for @withdrawalMethods.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal Methods'**
  String get withdrawalMethods;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupport;

  /// No description provided for @activeContacts.
  ///
  /// In en, this message translates to:
  /// **'Active Contacts'**
  String get activeContacts;

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Add Contact'**
  String get addContact;

  /// No description provided for @starredMessages.
  ///
  /// In en, this message translates to:
  /// **'Starred Messages'**
  String get starredMessages;

  /// No description provided for @subscriptionManagement.
  ///
  /// In en, this message translates to:
  /// **'Subscription Management'**
  String get subscriptionManagement;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @unknownGroup.
  ///
  /// In en, this message translates to:
  /// **'Unknown Group'**
  String get unknownGroup;

  /// No description provided for @groupChatNotFoundLocally.
  ///
  /// In en, this message translates to:
  /// **'Group chat not found locally'**
  String get groupChatNotFoundLocally;

  /// No description provided for @newL.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newL;

  /// No description provided for @hey.
  ///
  /// In en, this message translates to:
  /// **'Hey!'**
  String get hey;

  /// No description provided for @ninetyNine.
  ///
  /// In en, this message translates to:
  /// **'99+'**
  String get ninetyNine;

  /// No description provided for @startChattingFrequentInteractions.
  ///
  /// In en, this message translates to:
  /// **'Start chatting. Frequent interactions'**
  String get startChattingFrequentInteractions;

  /// No description provided for @willBeShownHere.
  ///
  /// In en, this message translates to:
  /// **'will be shown here.'**
  String get willBeShownHere;

  /// No description provided for @searchError.
  ///
  /// In en, this message translates to:
  /// **'Search error'**
  String get searchError;

  /// No description provided for @groupMessages.
  ///
  /// In en, this message translates to:
  /// **'Group Messages'**
  String get groupMessages;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @groups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @searchContactsGroups.
  ///
  /// In en, this message translates to:
  /// **'Search contacts, groups'**
  String get searchContactsGroups;

  /// No description provided for @rewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewards;

  /// No description provided for @yourPoints.
  ///
  /// In en, this message translates to:
  /// **'Your Points: '**
  String get yourPoints;

  /// No description provided for @viewContests.
  ///
  /// In en, this message translates to:
  /// **'View contests'**
  String get viewContests;

  /// No description provided for @contests.
  ///
  /// In en, this message translates to:
  /// **'Contests'**
  String get contests;

  /// No description provided for @joinOrCreateGroups.
  ///
  /// In en, this message translates to:
  /// **'Join or create groups'**
  String get joinOrCreateGroups;

  /// No description provided for @startAChat.
  ///
  /// In en, this message translates to:
  /// **'Start a chat'**
  String get startAChat;

  /// No description provided for @frequentInteractions.
  ///
  /// In en, this message translates to:
  /// **'Frequent Interactions'**
  String get frequentInteractions;

  /// No description provided for @viewAllUsage.
  ///
  /// In en, this message translates to:
  /// **'View All Usage'**
  String get viewAllUsage;

  /// No description provided for @usage.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get usage;

  /// No description provided for @chatGroupsContacts.
  ///
  /// In en, this message translates to:
  /// **'Chat, Groups, Contacts'**
  String get chatGroupsContacts;

  /// No description provided for @winningPrice.
  ///
  /// In en, this message translates to:
  /// **'Winning Price:'**
  String get winningPrice;

  /// No description provided for @winnerName.
  ///
  /// In en, this message translates to:
  /// **'Winner Name:'**
  String get winnerName;

  /// No description provided for @resultPending.
  ///
  /// In en, this message translates to:
  /// **'Result Pending'**
  String get resultPending;

  /// No description provided for @noResult.
  ///
  /// In en, this message translates to:
  /// **'No Result'**
  String get noResult;

  /// No description provided for @viewResult.
  ///
  /// In en, this message translates to:
  /// **'View Result'**
  String get viewResult;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date:'**
  String get endDate;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date:'**
  String get startDate;

  /// No description provided for @pleaseWaiteYourAccountIsNotApprovedYet.
  ///
  /// In en, this message translates to:
  /// **'Please waite your account is not approved yet'**
  String get pleaseWaiteYourAccountIsNotApprovedYet;

  /// No description provided for @youHaveBeenBannedPleaseContactCustomerSupport.
  ///
  /// In en, this message translates to:
  /// **'You have been banned please contact customer support'**
  String get youHaveBeenBannedPleaseContactCustomerSupport;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @prizePool.
  ///
  /// In en, this message translates to:
  /// **'Prize Pool:'**
  String get prizePool;

  /// No description provided for @numberOfParticipant.
  ///
  /// In en, this message translates to:
  /// **'Number of Participant:'**
  String get numberOfParticipant;

  /// No description provided for @registrationEnd.
  ///
  /// In en, this message translates to:
  /// **'Registration end:'**
  String get registrationEnd;

  /// No description provided for @registrationStartTime.
  ///
  /// In en, this message translates to:
  /// **'Starts at:'**
  String get registrationStartTime;

  /// No description provided for @entryPrice.
  ///
  /// In en, this message translates to:
  /// **'Entry Price:'**
  String get entryPrice;

  /// No description provided for @winningPrize.
  ///
  /// In en, this message translates to:
  /// **'Winning Prize:'**
  String get winningPrize;

  /// No description provided for @totalWinner.
  ///
  /// In en, this message translates to:
  /// **'Total Winner:'**
  String get totalWinner;

  /// No description provided for @totalParticipants.
  ///
  /// In en, this message translates to:
  /// **'Total Participants:'**
  String get totalParticipants;

  /// No description provided for @winingPrize.
  ///
  /// In en, this message translates to:
  /// **'Wining Prize:'**
  String get winingPrize;

  /// No description provided for @disclaimerByParticipatingInContestYouAgreeToTermsOfServiceUseAndPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer: “By participating in contest you agree to terms of service, use and privacy policy”'**
  String
      get disclaimerByParticipatingInContestYouAgreeToTermsOfServiceUseAndPrivacyPolicy;

  /// No description provided for @youDonTHaveEnoughPoints.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have enough points'**
  String get youDonTHaveEnoughPoints;

  /// No description provided for @enterNow.
  ///
  /// In en, this message translates to:
  /// **'Enter Now '**
  String get enterNow;

  /// No description provided for @numberOfEntries.
  ///
  /// In en, this message translates to:
  /// **'Number Of Entries:'**
  String get numberOfEntries;

  /// No description provided for @availablePoints.
  ///
  /// In en, this message translates to:
  /// **'Available Points'**
  String get availablePoints;

  /// No description provided for @updateContestProfile.
  ///
  /// In en, this message translates to:
  /// **'Update Contest Profile'**
  String get updateContestProfile;

  /// No description provided for @pleaseVerifyYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email'**
  String get pleaseVerifyYourEmail;

  /// No description provided for @pleaseSelectProfileImage.
  ///
  /// In en, this message translates to:
  /// **'Please select profile image'**
  String get pleaseSelectProfileImage;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save Profile'**
  String get saveProfile;

  /// No description provided for @updatePhoto.
  ///
  /// In en, this message translates to:
  /// **'Update Photo'**
  String get updatePhoto;

  /// No description provided for @uploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload Photo'**
  String get uploadPhoto;

  /// No description provided for @contestProfile.
  ///
  /// In en, this message translates to:
  /// **'Contest Profile'**
  String get contestProfile;

  /// No description provided for @noContestFound.
  ///
  /// In en, this message translates to:
  /// **'No contest found'**
  String get noContestFound;

  /// No description provided for @noPreviousResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No previous results found'**
  String get noPreviousResultsFound;

  /// No description provided for @previousResults.
  ///
  /// In en, this message translates to:
  /// **'Previous Results'**
  String get previousResults;

  /// No description provided for @contest.
  ///
  /// In en, this message translates to:
  /// **'Contest'**
  String get contest;

  /// No description provided for @searchContest.
  ///
  /// In en, this message translates to:
  /// **'Search contest'**
  String get searchContest;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @rankings.
  ///
  /// In en, this message translates to:
  /// **'Rankings'**
  String get rankings;

  /// No description provided for @upcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Events'**
  String get upcomingEvents;

  /// No description provided for @group.
  ///
  /// In en, this message translates to:
  /// **'GROUP'**
  String get group;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From: '**
  String get from;

  /// No description provided for @failedToSaveFilterOrder.
  ///
  /// In en, this message translates to:
  /// **'Failed to save filter order'**
  String get failedToSaveFilterOrder;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @cameraAccess.
  ///
  /// In en, this message translates to:
  /// **'Camera Access'**
  String get cameraAccess;

  /// No description provided for @chattickNeedsCameraAccessToTakePhotosAndVideosForSharingWithYourContactsAndMakingVideoCalls.
  ///
  /// In en, this message translates to:
  /// **'Chattick needs camera access to take photos and videos for sharing with your contacts and making video calls.'**
  String
      get chattickNeedsCameraAccessToTakePhotosAndVideosForSharingWithYourContactsAndMakingVideoCalls;

  /// No description provided for @microphoneAccess.
  ///
  /// In en, this message translates to:
  /// **'Microphone Access'**
  String get microphoneAccess;

  /// No description provided for @chattickNeedsMicrophoneAccessToRecordVoiceMessagesAndMakeVoiceVideoCallsWithYourContacts.
  ///
  /// In en, this message translates to:
  /// **'Chattick needs microphone access to record voice messages and make voice/video calls with your contacts.'**
  String
      get chattickNeedsMicrophoneAccessToRecordVoiceMessagesAndMakeVoiceVideoCallsWithYourContacts;

  /// No description provided for @notificationAccess.
  ///
  /// In en, this message translates to:
  /// **'Notification Access'**
  String get notificationAccess;

  /// No description provided for @chattickNeedsNotificationAccessToAlertYouAboutIncomingCallsAndMessagesWhenTheAppIsNotActive.
  ///
  /// In en, this message translates to:
  /// **'Chattick needs notification access to alert you about incoming calls and messages when the app is not active.'**
  String
      get chattickNeedsNotificationAccessToAlertYouAboutIncomingCallsAndMessagesWhenTheAppIsNotActive;

  /// No description provided for @thisFeatureRequiresCameraAccessToTakePhotosAndVideos.
  ///
  /// In en, this message translates to:
  /// **'This feature requires camera access to take photos and videos.'**
  String get thisFeatureRequiresCameraAccessToTakePhotosAndVideos;

  /// No description provided for @thisFeatureRequiresMicrophoneAccessToRecordAudio.
  ///
  /// In en, this message translates to:
  /// **'This feature requires microphone access to record audio.'**
  String get thisFeatureRequiresMicrophoneAccessToRecordAudio;

  /// No description provided for @thisFeatureRequiresNotificationAccessToAlertYou.
  ///
  /// In en, this message translates to:
  /// **'This feature requires notification access to alert you.'**
  String get thisFeatureRequiresNotificationAccessToAlertYou;

  /// No description provided for @permissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Permission Required'**
  String get permissionRequired;

  /// No description provided for @thisFeatureRequiresAdditionalPermissionsToWorkProperly.
  ///
  /// In en, this message translates to:
  /// **'This feature requires additional permissions to work properly.'**
  String get thisFeatureRequiresAdditionalPermissionsToWorkProperly;

  /// No description provided for @callError.
  ///
  /// In en, this message translates to:
  /// **'Call Error'**
  String get callError;

  /// No description provided for @pleaseTryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'Please try again later'**
  String get pleaseTryAgainLater;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotificationsYet;

  /// No description provided for @youWillSeeNotificationsHereWhenYouReceiveThem.
  ///
  /// In en, this message translates to:
  /// **'You will see notifications here when you receive them'**
  String get youWillSeeNotificationsHereWhenYouReceiveThem;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @calls.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get calls;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @totalMinutes.
  ///
  /// In en, this message translates to:
  /// **'TOTAL MINUTES'**
  String get totalMinutes;

  /// No description provided for @welcomeToChattick.
  ///
  /// In en, this message translates to:
  /// **'Welcome to ChatTick'**
  String get welcomeToChattick;

  /// No description provided for @privateSecureAdFreeNstayConnectedWithPeaceOfMindNoDataSellingNoAdsJustSecureMessaging.
  ///
  /// In en, this message translates to:
  /// **'Private. Secure. Ad-Free.\nStay connected with peace of mind—no data selling, no ads, just secure messaging.'**
  String
      get privateSecureAdFreeNstayConnectedWithPeaceOfMindNoDataSellingNoAdsJustSecureMessaging;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @seePlans.
  ///
  /// In en, this message translates to:
  /// **'See Plans'**
  String get seePlans;

  /// No description provided for @startChattingWithConfidence.
  ///
  /// In en, this message translates to:
  /// **'Start chatting with confidence!'**
  String get startChattingWithConfidence;

  /// No description provided for @fillTheFollowingDetailsToLogin.
  ///
  /// In en, this message translates to:
  /// **'Fill the following details to login'**
  String get fillTheFollowingDetailsToLogin;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPassword;

  /// No description provided for @orLoginWith.
  ///
  /// In en, this message translates to:
  /// **'Or Login With'**
  String get orLoginWith;

  /// No description provided for @donTHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account? '**
  String get donTHaveAnAccount;

  /// No description provided for @registerNow.
  ///
  /// In en, this message translates to:
  /// **'Register Now'**
  String get registerNow;

  /// No description provided for @touchFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Touch Fingerprint'**
  String get touchFingerprint;

  /// No description provided for @renewSubscription.
  ///
  /// In en, this message translates to:
  /// **'Renew Subscription'**
  String get renewSubscription;

  /// No description provided for @youNeedToRenewYourPaymentsToContinueUsingTheApp.
  ///
  /// In en, this message translates to:
  /// **'You need to renew your payments to continue using the app.'**
  String get youNeedToRenewYourPaymentsToContinueUsingTheApp;

  /// No description provided for @subscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribe;

  /// No description provided for @pleaseEnterYourEmailAddressPhoneUsernameToResetYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address/phone/username to reset your password.'**
  String get pleaseEnterYourEmailAddressPhoneUsernameToResetYourPassword;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @passwordUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully'**
  String get passwordUpdatedSuccessfully;

  /// No description provided for @failedToVerifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Failed to verify OTP'**
  String get failedToVerifyOtp;

  /// No description provided for @pleaseEnterAValidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get pleaseEnterAValidPhoneNumber;

  /// No description provided for @thisPhoneNumberIsNotAssociatedWithYourAccount.
  ///
  /// In en, this message translates to:
  /// **'This phone number is not associated with your account.'**
  String get thisPhoneNumberIsNotAssociatedWithYourAccount;

  /// No description provided for @sessionExpiredPleaseStartThePasswordResetProcessAgain.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please start the password reset process again.'**
  String get sessionExpiredPleaseStartThePasswordResetProcessAgain;

  /// No description provided for @otpSentSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'OTP sent successfully'**
  String get otpSentSuccessfully;

  /// No description provided for @beforeRequestingANewOtp.
  ///
  /// In en, this message translates to:
  /// **'before requesting a new OTP'**
  String get beforeRequestingANewOtp;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get updatePassword;

  /// No description provided for @verifyNumber.
  ///
  /// In en, this message translates to:
  /// **'Verify Number'**
  String get verifyNumber;

  /// No description provided for @yourEmailAddressIsNotVerifiedPleaseEnterYourRegisteredPhoneNumberToVerifyYourAccountAndResetYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Your email address is not verified. Please enter your registered phone number to verify your account and reset your password.'**
  String
      get yourEmailAddressIsNotVerifiedPleaseEnterYourRegisteredPhoneNumberToVerifyYourAccountAndResetYourPassword;

  /// No description provided for @enterThePhoneNumberEndingWith.
  ///
  /// In en, this message translates to:
  /// **'Enter the phone number ending with **** '**
  String get enterThePhoneNumberEndingWith;

  /// No description provided for @searchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search country'**
  String get searchCountry;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @enterVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter Verification Code'**
  String get enterVerificationCode;

  /// No description provided for @weSentAOneTimeCodeToYourRegisteredNumber.
  ///
  /// In en, this message translates to:
  /// **'We sent a one-time code to your registered number.'**
  String get weSentAOneTimeCodeToYourRegisteredNumber;

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change Number?'**
  String get changeNumber;

  /// No description provided for @youCanRequestANewOtp.
  ///
  /// In en, this message translates to:
  /// **'You can request a new OTP'**
  String get youCanRequestANewOtp;

  /// No description provided for @requestNewOtp.
  ///
  /// In en, this message translates to:
  /// **'Request New OTP'**
  String get requestNewOtp;

  /// No description provided for @passwordDoesNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Password does not match'**
  String get passwordDoesNotMatch;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @enableTwoFactorAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Enable Two-Factor Authentication'**
  String get enableTwoFactorAuthentication;

  /// No description provided for @twoFactorAuthenticationAddsAnExtraLayerOfSecurityToYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication adds an extra layer of security to your account.'**
  String get twoFactorAuthenticationAddsAnExtraLayerOfSecurityToYourAccount;

  /// No description provided for @yourEmailMustBeVerifiedToEnableMfa.
  ///
  /// In en, this message translates to:
  /// **'Your email must be verified to enable MFA.'**
  String get yourEmailMustBeVerifiedToEnableMfa;

  /// No description provided for @enable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enable;

  /// No description provided for @disableTwoFactorAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Disable Two-Factor Authentication'**
  String get disableTwoFactorAuthentication;

  /// No description provided for @areYouSureYouWantToDisableTwoFactorAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to disable two-factor authentication?'**
  String get areYouSureYouWantToDisableTwoFactorAuthentication;

  /// No description provided for @thisWillMakeYourAccountLessSecure.
  ///
  /// In en, this message translates to:
  /// **'This will make your account less secure.'**
  String get thisWillMakeYourAccountLessSecure;

  /// No description provided for @disable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get disable;

  /// No description provided for @enterThe6DigitCodeSentToYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to your phone.'**
  String get enterThe6DigitCodeSentToYourPhone;

  /// No description provided for @smsCode.
  ///
  /// In en, this message translates to:
  /// **'SMS Code'**
  String get smsCode;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @twoFactorAuthenticationEnabledSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication enabled successfully'**
  String get twoFactorAuthenticationEnabledSuccessfully;

  /// No description provided for @reAuthenticateToDisableMfa.
  ///
  /// In en, this message translates to:
  /// **'Re-authenticate to Disable MFA'**
  String get reAuthenticateToDisableMfa;

  /// No description provided for @forSecurityPleaseEnterYourPasswordToDisableTwoFactorAuthentication.
  ///
  /// In en, this message translates to:
  /// **'For security, please enter your password to disable two-factor authentication.'**
  String get forSecurityPleaseEnterYourPasswordToDisableTwoFactorAuthentication;

  /// No description provided for @twoFactorAuthenticationDisabledSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication disabled successfully'**
  String get twoFactorAuthenticationDisabledSuccessfully;

  /// No description provided for @mfaVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'MFA verification failed'**
  String get mfaVerificationFailed;

  /// No description provided for @enterSmsCode.
  ///
  /// In en, this message translates to:
  /// **'Enter SMS Code'**
  String get enterSmsCode;

  /// No description provided for @aVerificationCodeWasSentToYourPhoneEndingIn.
  ///
  /// In en, this message translates to:
  /// **'A verification code was sent to your phone ending in '**
  String get aVerificationCodeWasSentToYourPhoneEndingIn;

  /// No description provided for @enterTheCodeToContinue.
  ///
  /// In en, this message translates to:
  /// **'Enter the code to continue.'**
  String get enterTheCodeToContinue;

  /// No description provided for @errorCompletingMfaReauthSecondFactorRequiredToDisableMfa.
  ///
  /// In en, this message translates to:
  /// **'Error completing MFA reauth: Second factor required to disable MFA.'**
  String get errorCompletingMfaReauthSecondFactorRequiredToDisableMfa;

  /// No description provided for @failedToVerifyCode.
  ///
  /// In en, this message translates to:
  /// **'Failed to verify code'**
  String get failedToVerifyCode;

  /// No description provided for @refreshMfaStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh MFA Status'**
  String get refreshMfaStatus;

  /// No description provided for @checkingMfaStatus.
  ///
  /// In en, this message translates to:
  /// **'Checking MFA status...'**
  String get checkingMfaStatus;

  /// No description provided for @yourAccountIsProtectedWithSmsVerification.
  ///
  /// In en, this message translates to:
  /// **'Your account is protected with SMS verification.'**
  String get yourAccountIsProtectedWithSmsVerification;

  /// No description provided for @emailVerificationRequired.
  ///
  /// In en, this message translates to:
  /// **'Email Verification Required'**
  String get emailVerificationRequired;

  /// No description provided for @youMustVerifyYourEmailAddressBeforeEnablingTwoFactorAuthentication.
  ///
  /// In en, this message translates to:
  /// **'You must verify your email address before enabling two-factor authentication.'**
  String get youMustVerifyYourEmailAddressBeforeEnablingTwoFactorAuthentication;

  /// No description provided for @aboutTwoFactorAuthentication.
  ///
  /// In en, this message translates to:
  /// **'About Two-Factor Authentication'**
  String get aboutTwoFactorAuthentication;

  /// No description provided for @enhancedSecurity.
  ///
  /// In en, this message translates to:
  /// **'Enhanced Security'**
  String get enhancedSecurity;

  /// No description provided for @addsAnExtraLayerOfProtectionToYourAccountBeyondJustYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Adds an extra layer of protection to your account beyond just your password.'**
  String get addsAnExtraLayerOfProtectionToYourAccountBeyondJustYourPassword;

  /// No description provided for @smsVerification.
  ///
  /// In en, this message translates to:
  /// **'SMS Verification'**
  String get smsVerification;

  /// No description provided for @receiveVerificationCodesViaSmsToYourRegisteredPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Receive verification codes via SMS to your registered phone number.'**
  String get receiveVerificationCodesViaSmsToYourRegisteredPhoneNumber;

  /// No description provided for @secureLogin.
  ///
  /// In en, this message translates to:
  /// **'Secure Login'**
  String get secureLogin;

  /// No description provided for @requiredForLoginAfterEnteringYourPasswordCorrectly.
  ///
  /// In en, this message translates to:
  /// **'Required for login after entering your password correctly.'**
  String get requiredForLoginAfterEnteringYourPasswordCorrectly;

  /// No description provided for @twoFactorAuthenticationSignificantlyImprovesYourAccountSecurity.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication significantly improves your account security.'**
  String get twoFactorAuthenticationSignificantlyImprovesYourAccountSecurity;

  /// No description provided for @verifyYourIdentity.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Identity'**
  String get verifyYourIdentity;

  /// No description provided for @weSentAVerificationCodeToYourRegisteredPhoneNumberEndingWith.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification code to your registered phone number ending with'**
  String get weSentAVerificationCodeToYourRegisteredPhoneNumberEndingWith;

  /// No description provided for @sendingVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Sending verification code...'**
  String get sendingVerificationCode;

  /// No description provided for @thisExtraSecurityStepHelpsProtectYourAccountFromUnauthorizedAccess.
  ///
  /// In en, this message translates to:
  /// **'This extra security step helps protect your account from unauthorized access.'**
  String get thisExtraSecurityStepHelpsProtectYourAccountFromUnauthorizedAccess;

  /// No description provided for @profileSetup.
  ///
  /// In en, this message translates to:
  /// **'Profile Setup'**
  String get profileSetup;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @profileCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Profile Created Successfully!'**
  String get profileCreatedSuccessfully;

  /// No description provided for @usernameAlreadyTaken.
  ///
  /// In en, this message translates to:
  /// **'Username already taken'**
  String get usernameAlreadyTaken;

  /// No description provided for @phoneNumberAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'Phone number already registered'**
  String get phoneNumberAlreadyRegistered;

  /// No description provided for @verificationCodeSentToYourNumber.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent to your number'**
  String get verificationCodeSentToYourNumber;

  /// No description provided for @failedToSendOtp.
  ///
  /// In en, this message translates to:
  /// **'Failed to send OTP'**
  String get failedToSendOtp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @usernameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Username is required'**
  String get usernameIsRequired;

  /// No description provided for @usernameMustBeAtLeast4Characters.
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 4 characters'**
  String get usernameMustBeAtLeast4Characters;

  /// No description provided for @pleaseAcceptTheTermsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Please accept the terms and conditions'**
  String get pleaseAcceptTheTermsAndConditions;

  /// No description provided for @yourAccountIsCreatedSelectAPlanToSubscribeAndSetupProfile.
  ///
  /// In en, this message translates to:
  /// **'Your Account is created. Select a plan to subscribe and Setup Profile'**
  String get yourAccountIsCreatedSelectAPlanToSubscribeAndSetupProfile;

  /// No description provided for @selectedPlan.
  ///
  /// In en, this message translates to:
  /// **'Selected Plan'**
  String get selectedPlan;

  /// No description provided for @changePlan.
  ///
  /// In en, this message translates to:
  /// **'Change Plan'**
  String get changePlan;

  /// No description provided for @manageAccount.
  ///
  /// In en, this message translates to:
  /// **'Manage Account'**
  String get manageAccount;

  /// No description provided for @noUserDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No user data available.'**
  String get noUserDataAvailable;

  /// No description provided for @subscriptionDetails.
  ///
  /// In en, this message translates to:
  /// **'Subscription Details'**
  String get subscriptionDetails;

  /// No description provided for @activePlan.
  ///
  /// In en, this message translates to:
  /// **'Active Plan'**
  String get activePlan;

  /// No description provided for @freePlan.
  ///
  /// In en, this message translates to:
  /// **'Free Plan'**
  String get freePlan;

  /// No description provided for @expiryIn.
  ///
  /// In en, this message translates to:
  /// **'Expiry On:'**
  String get expiryIn;

  /// No description provided for @activatedOn.
  ///
  /// In en, this message translates to:
  /// **'Activated On:'**
  String get activatedOn;

  /// No description provided for @managePlans.
  ///
  /// In en, this message translates to:
  /// **'Manage Plans'**
  String get managePlans;

  /// No description provided for @clearCallLog.
  ///
  /// In en, this message translates to:
  /// **'Clear call log'**
  String get clearCallLog;

  /// No description provided for @areYouSureYouWantToClearAllCallLogsThisActionCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear all call logs? This action cannot be undone.'**
  String get areYouSureYouWantToClearAllCallLogsThisActionCannotBeUndone;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @callLogsClearedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Call logs cleared successfully'**
  String get callLogsClearedSuccessfully;

  /// No description provided for @clearAllLogs.
  ///
  /// In en, this message translates to:
  /// **'Clear all logs'**
  String get clearAllLogs;

  /// No description provided for @recentLog.
  ///
  /// In en, this message translates to:
  /// **'Recent Log'**
  String get recentLog;

  /// No description provided for @noHistoryFound.
  ///
  /// In en, this message translates to:
  /// **'No History Found'**
  String get noHistoryFound;

  /// No description provided for @cannotStartCallGroupNotFound.
  ///
  /// In en, this message translates to:
  /// **'Cannot start call: Group not found'**
  String get cannotStartCallGroupNotFound;

  /// No description provided for @failedToLoadCallLogs.
  ///
  /// In en, this message translates to:
  /// **'Failed to load call logs'**
  String get failedToLoadCallLogs;

  /// No description provided for @videoOff.
  ///
  /// In en, this message translates to:
  /// **'Video Off'**
  String get videoOff;

  /// No description provided for @youVideoOff.
  ///
  /// In en, this message translates to:
  /// **'You (Video Off)'**
  String get youVideoOff;

  /// No description provided for @calling.
  ///
  /// In en, this message translates to:
  /// **'Calling...'**
  String get calling;

  /// No description provided for @incomingGroupCall.
  ///
  /// In en, this message translates to:
  /// **'Incoming group call'**
  String get incomingGroupCall;

  /// No description provided for @ringing.
  ///
  /// In en, this message translates to:
  /// **'Ringing...'**
  String get ringing;

  /// No description provided for @callEnded.
  ///
  /// In en, this message translates to:
  /// **'Call ended'**
  String get callEnded;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// No description provided for @participants.
  ///
  /// In en, this message translates to:
  /// **'participants'**
  String get participants;

  /// No description provided for @incomingCall.
  ///
  /// In en, this message translates to:
  /// **'Incoming call...'**
  String get incomingCall;

  /// No description provided for @voiceCall.
  ///
  /// In en, this message translates to:
  /// **'Voice Call'**
  String get voiceCall;

  /// No description provided for @errorAnsweringCall.
  ///
  /// In en, this message translates to:
  /// **'Error answering call'**
  String get errorAnsweringCall;

  /// No description provided for @incomingGroupVideoCall.
  ///
  /// In en, this message translates to:
  /// **'Incoming group video call'**
  String get incomingGroupVideoCall;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get and;

  /// No description provided for @others.
  ///
  /// In en, this message translates to:
  /// **'others'**
  String get others;

  /// No description provided for @errorJoiningCall.
  ///
  /// In en, this message translates to:
  /// **'Error joining call'**
  String get errorJoiningCall;

  /// No description provided for @waitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for'**
  String get waitingFor;

  /// No description provided for @participant.
  ///
  /// In en, this message translates to:
  /// **'Participant'**
  String get participant;

  /// No description provided for @incomingVideoCall.
  ///
  /// In en, this message translates to:
  /// **'Incoming video call...'**
  String get incomingVideoCall;

  /// No description provided for @callDeclined.
  ///
  /// In en, this message translates to:
  /// **'Call Declined'**
  String get callDeclined;

  /// No description provided for @callFailed.
  ///
  /// In en, this message translates to:
  /// **'Call Failed'**
  String get callFailed;

  /// No description provided for @hasBeenInvitedToTheCall.
  ///
  /// In en, this message translates to:
  /// **'has been invited to the call'**
  String get hasBeenInvitedToTheCall;

  /// No description provided for @failedToAddParticipant.
  ///
  /// In en, this message translates to:
  /// **'Failed to add participant'**
  String get failedToAddParticipant;

  /// No description provided for @addParticipant.
  ///
  /// In en, this message translates to:
  /// **'Add Participant'**
  String get addParticipant;

  /// No description provided for @searchContacts.
  ///
  /// In en, this message translates to:
  /// **'Search contacts...'**
  String get searchContacts;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @missedCall.
  ///
  /// In en, this message translates to:
  /// **'Missed call'**
  String get missedCall;

  /// No description provided for @messagesClearedOnOffScreen.
  ///
  /// In en, this message translates to:
  /// **'Messages cleared on off screen'**
  String get messagesClearedOnOffScreen;

  /// No description provided for @userNoAvailableForChat.
  ///
  /// In en, this message translates to:
  /// **'User no available for chat'**
  String get userNoAvailableForChat;

  /// No description provided for @setNickname.
  ///
  /// In en, this message translates to:
  /// **'Set nickname'**
  String get setNickname;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @pinnedMessages.
  ///
  /// In en, this message translates to:
  /// **'Pinned Messages'**
  String get pinnedMessages;

  /// No description provided for @viewAllPinnedMessages.
  ///
  /// In en, this message translates to:
  /// **'View all pinned messages'**
  String get viewAllPinnedMessages;

  /// No description provided for @contactRequestMustBeAcceptedBeforeSendingGifts.
  ///
  /// In en, this message translates to:
  /// **'Contact request must be accepted before sending gifts'**
  String get contactRequestMustBeAcceptedBeforeSendingGifts;

  /// No description provided for @sendAGift.
  ///
  /// In en, this message translates to:
  /// **'Send a Gift'**
  String get sendAGift;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable '**
  String get unavailable;

  /// No description provided for @errorLoadingData.
  ///
  /// In en, this message translates to:
  /// **'Error loading data'**
  String get errorLoadingData;

  /// No description provided for @customNickname.
  ///
  /// In en, this message translates to:
  /// **'Custom Nickname'**
  String get customNickname;

  /// No description provided for @enterNickname.
  ///
  /// In en, this message translates to:
  /// **'Enter nickname'**
  String get enterNickname;

  /// No description provided for @shareSettings.
  ///
  /// In en, this message translates to:
  /// **'Share Settings'**
  String get shareSettings;

  /// No description provided for @allSettings.
  ///
  /// In en, this message translates to:
  /// **'All Settings'**
  String get allSettings;

  /// No description provided for @sharedSettingsWillBeAvailableAfterContactRequestAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Shared settings will be available after contact request acceptance'**
  String get sharedSettingsWillBeAvailableAfterContactRequestAcceptance;

  /// No description provided for @coverMessages.
  ///
  /// In en, this message translates to:
  /// **'Cover Messages'**
  String get coverMessages;

  /// No description provided for @chatSettings.
  ///
  /// In en, this message translates to:
  /// **'Chat Settings'**
  String get chatSettings;

  /// No description provided for @deleteUnseenMessages.
  ///
  /// In en, this message translates to:
  /// **'Delete Unseen Messages'**
  String get deleteUnseenMessages;

  /// No description provided for @lockChat.
  ///
  /// In en, this message translates to:
  /// **'Lock Chat'**
  String get lockChat;

  /// No description provided for @sharedGifts.
  ///
  /// In en, this message translates to:
  /// **'Shared Gifts'**
  String get sharedGifts;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @pointsEarnedTillNow.
  ///
  /// In en, this message translates to:
  /// **'Points Earned Till Now'**
  String get pointsEarnedTillNow;

  /// No description provided for @contactRequestMustBeAcceptedBeforeChangingSharedSettings.
  ///
  /// In en, this message translates to:
  /// **'Contact request must be accepted before changing shared settings'**
  String get contactRequestMustBeAcceptedBeforeChangingSharedSettings;

  /// No description provided for @settingsChangeRequestSentToContact.
  ///
  /// In en, this message translates to:
  /// **'Settings change request sent to contact'**
  String get settingsChangeRequestSentToContact;

  /// No description provided for @noChangesDetected.
  ///
  /// In en, this message translates to:
  /// **'No changes detected'**
  String get noChangesDetected;

  /// No description provided for @failedToSendSettingsChangeRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to send settings change request'**
  String get failedToSendSettingsChangeRequest;

  /// No description provided for @requestSharedSettings.
  ///
  /// In en, this message translates to:
  /// **'Request Shared Settings'**
  String get requestSharedSettings;

  /// No description provided for @requestChangesToSharedSettings.
  ///
  /// In en, this message translates to:
  /// **'Request changes to shared settings'**
  String get requestChangesToSharedSettings;

  /// No description provided for @messageCleanup.
  ///
  /// In en, this message translates to:
  /// **'Message Cleanup'**
  String get messageCleanup;

  /// No description provided for @wipeMessagesAfter.
  ///
  /// In en, this message translates to:
  /// **'Wipe messages after'**
  String get wipeMessagesAfter;

  /// No description provided for @allowTakingScreenshotsOfThisChat.
  ///
  /// In en, this message translates to:
  /// **'Allow taking screenshots of this chat'**
  String get allowTakingScreenshotsOfThisChat;

  /// No description provided for @allowCopyingMessagesFromThisChat.
  ///
  /// In en, this message translates to:
  /// **'Allow copying messages from this chat'**
  String get allowCopyingMessagesFromThisChat;

  /// No description provided for @allowForwardingMessagesFromThisChat.
  ///
  /// In en, this message translates to:
  /// **'Allow forwarding messages from this chat'**
  String get allowForwardingMessagesFromThisChat;

  /// No description provided for @allowSharingMessagesFromThisChat.
  ///
  /// In en, this message translates to:
  /// **'Allow sharing messages from this chat'**
  String get allowSharingMessagesFromThisChat;

  /// No description provided for @allowExportingMessagesFromThisChat.
  ///
  /// In en, this message translates to:
  /// **'Allow exporting messages from this chat'**
  String get allowExportingMessagesFromThisChat;

  /// No description provided for @showMessageDeliveryStatus.
  ///
  /// In en, this message translates to:
  /// **'Show message delivery status'**
  String get showMessageDeliveryStatus;

  /// No description provided for @mediaContent.
  ///
  /// In en, this message translates to:
  /// **'Media & Content'**
  String get mediaContent;

  /// No description provided for @allowSavingMediaFromThisChatToGallery.
  ///
  /// In en, this message translates to:
  /// **'Allow saving media from this chat to gallery'**
  String get allowSavingMediaFromThisChatToGallery;

  /// No description provided for @allowCoveringSensitiveMessages.
  ///
  /// In en, this message translates to:
  /// **'Allow covering sensitive messages'**
  String get allowCoveringSensitiveMessages;

  /// No description provided for @automaticallyClearMessagesWhenAppGoesToBackground.
  ///
  /// In en, this message translates to:
  /// **'Automatically clear messages when app goes to background'**
  String get automaticallyClearMessagesWhenAppGoesToBackground;

  /// No description provided for @sendingRequest.
  ///
  /// In en, this message translates to:
  /// **'Sending Request...'**
  String get sendingRequest;

  /// No description provided for @selectWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Select Wallpaper'**
  String get selectWallpaper;

  /// No description provided for @wallpaperDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper deleted successfully'**
  String get wallpaperDeletedSuccessfully;

  /// No description provided for @andReplacedWithNextAvailableWallpaper.
  ///
  /// In en, this message translates to:
  /// **' and replaced with next available wallpaper'**
  String get andReplacedWithNextAvailableWallpaper;

  /// No description provided for @andRevertedToDefault.
  ///
  /// In en, this message translates to:
  /// **' and reverted to default'**
  String get andRevertedToDefault;

  /// No description provided for @failedToDeleteWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete wallpaper'**
  String get failedToDeleteWallpaper;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfile;

  /// No description provided for @sendRequestAgain.
  ///
  /// In en, this message translates to:
  /// **'Send request again'**
  String get sendRequestAgain;

  /// No description provided for @waitUntil.
  ///
  /// In en, this message translates to:
  /// **'Wait Until '**
  String get waitUntil;

  /// No description provided for @acceptsYourRequest.
  ///
  /// In en, this message translates to:
  /// **'Accepts Your Request'**
  String get acceptsYourRequest;

  /// No description provided for @userIsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'User is not available'**
  String get userIsNotAvailable;

  /// No description provided for @wantsToSendYouAMessageWouldYouLikeTo.
  ///
  /// In en, this message translates to:
  /// **'Wants to send you a message. would you like to?'**
  String get wantsToSendYouAMessageWouldYouLikeTo;

  /// No description provided for @requestHasBeenSentAgain.
  ///
  /// In en, this message translates to:
  /// **'Request has been sent again'**
  String get requestHasBeenSentAgain;

  /// No description provided for @failedToSendRequestAgain.
  ///
  /// In en, this message translates to:
  /// **'Failed to send request again'**
  String get failedToSendRequestAgain;

  /// No description provided for @hasRejectedYourRequestToSendAMessage.
  ///
  /// In en, this message translates to:
  /// **'has rejected your request to send a message.'**
  String get hasRejectedYourRequestToSendAMessage;

  /// No description provided for @youVeBeenInvitedToJoinThisGroupWouldYouLikeToJoin.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been invited to join this group. Would you like to join?'**
  String get youVeBeenInvitedToJoinThisGroupWouldYouLikeToJoin;

  /// No description provided for @groupIsMuted.
  ///
  /// In en, this message translates to:
  /// **'Group is Muted'**
  String get groupIsMuted;

  /// No description provided for @youLeftThisGroup.
  ///
  /// In en, this message translates to:
  /// **'You left this group'**
  String get youLeftThisGroup;

  /// No description provided for @noGiftsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No gifts available.'**
  String get noGiftsAvailable;

  /// No description provided for @failedToSendGift.
  ///
  /// In en, this message translates to:
  /// **'Failed to send gift'**
  String get failedToSendGift;

  /// No description provided for @giftHasBeenSent.
  ///
  /// In en, this message translates to:
  /// **'Gift has been sent'**
  String get giftHasBeenSent;

  /// No description provided for @noMedia.
  ///
  /// In en, this message translates to:
  /// **'No Media'**
  String get noMedia;

  /// No description provided for @photosVideosAndAudioWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Photos, videos and audio will appear here'**
  String get photosVideosAndAudioWillAppearHere;

  /// No description provided for @noGifts.
  ///
  /// In en, this message translates to:
  /// **'No Gifts'**
  String get noGifts;

  /// No description provided for @giftsSharedInThisChatWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Gifts shared in this chat will appear here'**
  String get giftsSharedInThisChatWillAppearHere;

  /// No description provided for @noDocuments.
  ///
  /// In en, this message translates to:
  /// **'No Documents'**
  String get noDocuments;

  /// No description provided for @documentsSharedInThisChatWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Documents shared in this chat will appear here'**
  String get documentsSharedInThisChatWillAppearHere;

  /// No description provided for @document.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get document;

  /// No description provided for @noLinks.
  ///
  /// In en, this message translates to:
  /// **'No Links'**
  String get noLinks;

  /// No description provided for @linksSharedInThisChatWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Links shared in this chat will appear here'**
  String get linksSharedInThisChatWillAppearHere;

  /// No description provided for @messageInfo.
  ///
  /// In en, this message translates to:
  /// **'Message info'**
  String get messageInfo;

  /// No description provided for @deliveryStatus.
  ///
  /// In en, this message translates to:
  /// **'Delivery Status'**
  String get deliveryStatus;

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// No description provided for @delivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @groupDeliveryStatus.
  ///
  /// In en, this message translates to:
  /// **'Group Delivery Status'**
  String get groupDeliveryStatus;

  /// No description provided for @readBy.
  ///
  /// In en, this message translates to:
  /// **'Read by'**
  String get readBy;

  /// No description provided for @deliveredTo.
  ///
  /// In en, this message translates to:
  /// **'Delivered to'**
  String get deliveredTo;

  /// No description provided for @sentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to'**
  String get sentTo;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @basicGroupStatus.
  ///
  /// In en, this message translates to:
  /// **'Basic Group Status'**
  String get basicGroupStatus;

  /// No description provided for @overallStatus.
  ///
  /// In en, this message translates to:
  /// **'Overall Status'**
  String get overallStatus;

  /// No description provided for @memberStatuses.
  ///
  /// In en, this message translates to:
  /// **'Member Statuses:'**
  String get memberStatuses;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @messageUnpinned.
  ///
  /// In en, this message translates to:
  /// **'Message unpinned'**
  String get messageUnpinned;

  /// No description provided for @errorUnpinningMessage.
  ///
  /// In en, this message translates to:
  /// **'Error unpinning message'**
  String get errorUnpinningMessage;

  /// No description provided for @unpinMessage.
  ///
  /// In en, this message translates to:
  /// **'Unpin Message'**
  String get unpinMessage;

  /// No description provided for @areYouSureYouWantToUnpinThisMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to unpin this message?'**
  String get areYouSureYouWantToUnpinThisMessage;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @unpinAllMessages.
  ///
  /// In en, this message translates to:
  /// **'Unpin All Messages'**
  String get unpinAllMessages;

  /// No description provided for @areYouSureYouWantToUnpinAllMessages.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to unpin all messages?'**
  String get areYouSureYouWantToUnpinAllMessages;

  /// No description provided for @unpinAll.
  ///
  /// In en, this message translates to:
  /// **'Unpin All'**
  String get unpinAll;

  /// No description provided for @errorLoadingPinnedMessages.
  ///
  /// In en, this message translates to:
  /// **'Error loading pinned messages'**
  String get errorLoadingPinnedMessages;

  /// No description provided for @noPinnedMessages.
  ///
  /// In en, this message translates to:
  /// **'No Pinned Messages'**
  String get noPinnedMessages;

  /// No description provided for @longPressOnAMessageAndSelectPinToPinItHere.
  ///
  /// In en, this message translates to:
  /// **'Long press on a message and select \"Pin\" to pin it here'**
  String get longPressOnAMessageAndSelectPinToPinItHere;

  /// No description provided for @pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinned;

  /// No description provided for @allMessagesUnpinned.
  ///
  /// In en, this message translates to:
  /// **'All messages unpinned'**
  String get allMessagesUnpinned;

  /// No description provided for @errorUnpinningMessages.
  ///
  /// In en, this message translates to:
  /// **'Error unpinning messages'**
  String get errorUnpinningMessages;

  /// No description provided for @messageUnstarred.
  ///
  /// In en, this message translates to:
  /// **'Message unstarred'**
  String get messageUnstarred;

  /// No description provided for @errorUnstarringMessage.
  ///
  /// In en, this message translates to:
  /// **'Error unstarring message'**
  String get errorUnstarringMessage;

  /// No description provided for @unstarMessage.
  ///
  /// In en, this message translates to:
  /// **'Unstar Message'**
  String get unstarMessage;

  /// No description provided for @areYouSureYouWantToUnstarThisMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to unstar this message?'**
  String get areYouSureYouWantToUnstarThisMessage;

  /// No description provided for @unstar.
  ///
  /// In en, this message translates to:
  /// **'Unstar'**
  String get unstar;

  /// No description provided for @unstarAll.
  ///
  /// In en, this message translates to:
  /// **'Unstar All'**
  String get unstarAll;

  /// No description provided for @errorLoadingStarredMessages.
  ///
  /// In en, this message translates to:
  /// **'Error loading starred messages'**
  String get errorLoadingStarredMessages;

  /// No description provided for @noStarredMessages.
  ///
  /// In en, this message translates to:
  /// **'No Starred Messages'**
  String get noStarredMessages;

  /// No description provided for @longPressOnAMessageAndSelectStarToSaveItHere.
  ///
  /// In en, this message translates to:
  /// **'Long press on a message and select \"Star\" to save it here'**
  String get longPressOnAMessageAndSelectStarToSaveItHere;

  /// No description provided for @starred.
  ///
  /// In en, this message translates to:
  /// **'Starred'**
  String get starred;

  /// No description provided for @groupChat.
  ///
  /// In en, this message translates to:
  /// **'Group Chat'**
  String get groupChat;

  /// No description provided for @unstarAllMessages.
  ///
  /// In en, this message translates to:
  /// **'Unstar All Messages'**
  String get unstarAllMessages;

  /// No description provided for @areYouSureYouWantToUnstarAllMessagesThisActionCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to unstar all messages? This action cannot be undone.'**
  String get areYouSureYouWantToUnstarAllMessagesThisActionCannotBeUndone;

  /// No description provided for @allMessagesUnstarred.
  ///
  /// In en, this message translates to:
  /// **'All messages unstarred'**
  String get allMessagesUnstarred;

  /// No description provided for @errorUnstarringMessages.
  ///
  /// In en, this message translates to:
  /// **'Error unstarring messages'**
  String get errorUnstarringMessages;

  /// No description provided for @doNotDisturb.
  ///
  /// In en, this message translates to:
  /// **'Do not disturb'**
  String get doNotDisturb;

  /// No description provided for @lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get lastSeen;

  /// No description provided for @typeHere.
  ///
  /// In en, this message translates to:
  /// **'Type here...'**
  String get typeHere;

  /// No description provided for @sendGift.
  ///
  /// In en, this message translates to:
  /// **'Send Gift'**
  String get sendGift;

  /// No description provided for @pleaseLongPressToRecordVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'Please long press to record voice note'**
  String get pleaseLongPressToRecordVoiceNote;

  /// No description provided for @wipeMessagesRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Wipe messages request sent'**
  String get wipeMessagesRequestSent;

  /// No description provided for @failedToLoadContactsAndGroups.
  ///
  /// In en, this message translates to:
  /// **'Failed to load contacts and groups'**
  String get failedToLoadContactsAndGroups;

  /// No description provided for @contactNotFound.
  ///
  /// In en, this message translates to:
  /// **'Contact not found'**
  String get contactNotFound;

  /// No description provided for @groupNotFound.
  ///
  /// In en, this message translates to:
  /// **'Group not found'**
  String get groupNotFound;

  /// No description provided for @failedToForwardMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to forward message'**
  String get failedToForwardMessage;

  /// No description provided for @messageForwarded.
  ///
  /// In en, this message translates to:
  /// **'Message forwarded'**
  String get messageForwarded;

  /// No description provided for @forwardTo.
  ///
  /// In en, this message translates to:
  /// **'Forward to'**
  String get forwardTo;

  /// No description provided for @searchContactsAndGroups.
  ///
  /// In en, this message translates to:
  /// **'Search contacts and groups'**
  String get searchContactsAndGroups;

  /// No description provided for @noContactsOrGroupsFound.
  ///
  /// In en, this message translates to:
  /// **'No contacts or groups found'**
  String get noContactsOrGroupsFound;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @changedFollowingSettings.
  ///
  /// In en, this message translates to:
  /// **'changed following settings'**
  String get changedFollowingSettings;

  /// No description provided for @gift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get gift;

  /// No description provided for @messagePinned.
  ///
  /// In en, this message translates to:
  /// **'Message pinned'**
  String get messagePinned;

  /// No description provided for @messageStarred.
  ///
  /// In en, this message translates to:
  /// **'Message starred'**
  String get messageStarred;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @forward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get forward;

  /// No description provided for @star.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get star;

  /// No description provided for @deleteForMe.
  ///
  /// In en, this message translates to:
  /// **'Delete for me'**
  String get deleteForMe;

  /// No description provided for @messageCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get messageCopied;

  /// No description provided for @deleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete Message'**
  String get deleteMessage;

  /// No description provided for @thisMessageWillBeDeletedFromYourChatOnly.
  ///
  /// In en, this message translates to:
  /// **'This message will be deleted from your chat only.'**
  String get thisMessageWillBeDeletedFromYourChatOnly;

  /// No description provided for @messageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Message deleted'**
  String get messageDeleted;

  /// No description provided for @failedToDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete message'**
  String get failedToDeleteMessage;

  /// No description provided for @deliveryStatusIsDisabledForThisChat.
  ///
  /// In en, this message translates to:
  /// **'Delivery status is disabled for this chat'**
  String get deliveryStatusIsDisabledForThisChat;

  /// No description provided for @youDontHavePermissionToPinMessages.
  ///
  /// In en, this message translates to:
  /// **'You dont have permission to pin messages'**
  String get youDontHavePermissionToPinMessages;

  /// No description provided for @removeThisMessageFromYourChatOnly.
  ///
  /// In en, this message translates to:
  /// **'Remove this message from your chat only'**
  String get removeThisMessageFromYourChatOnly;

  /// No description provided for @deleteForEveryone.
  ///
  /// In en, this message translates to:
  /// **'Delete for everyone?'**
  String get deleteForEveryone;

  /// No description provided for @removeThisMessageForAllGroupMembers.
  ///
  /// In en, this message translates to:
  /// **'Remove this message for all group members'**
  String get removeThisMessageForAllGroupMembers;

  /// No description provided for @removeThisMessageForBothYouAndRecipient.
  ///
  /// In en, this message translates to:
  /// **'Remove this message for both you and recipient'**
  String get removeThisMessageForBothYouAndRecipient;

  /// No description provided for @thisMessageWillBeDeletedForAllGroupMembersThisActionCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This message will be deleted for all group members. This action cannot be undone.'**
  String get thisMessageWillBeDeletedForAllGroupMembersThisActionCannotBeUndone;

  /// No description provided for @messageDeletedForEveryone.
  ///
  /// In en, this message translates to:
  /// **'Message deleted for everyone'**
  String get messageDeletedForEveryone;

  /// No description provided for @failedToDeleteMessageForEveryone.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete message for everyone'**
  String get failedToDeleteMessageForEveryone;

  /// No description provided for @thisMessageWillBeDeletedForBothYouAndTheRecipientThisActionCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This message will be deleted for both you and the recipient. This action cannot be undone.'**
  String
      get thisMessageWillBeDeletedForBothYouAndTheRecipientThisActionCannotBeUndone;

  /// No description provided for @contactInformationNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Contact information not available'**
  String get contactInformationNotAvailable;

  /// No description provided for @reactions.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get reactions;

  /// No description provided for @choosePhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose Photos'**
  String get choosePhotos;

  /// No description provided for @cameraPermissionIsRequiredToTakePhotosInIos.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required to take photos in iOS'**
  String get cameraPermissionIsRequiredToTakePhotosInIos;

  /// No description provided for @cameraPermissionIsRequiredToTakePhotos.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required to take photos'**
  String get cameraPermissionIsRequiredToTakePhotos;

  /// No description provided for @chooseVideo.
  ///
  /// In en, this message translates to:
  /// **'Choose Video'**
  String get chooseVideo;

  /// No description provided for @recordVideo.
  ///
  /// In en, this message translates to:
  /// **'Record Video'**
  String get recordVideo;

  /// No description provided for @cameraPermissionIsRequiredToRecordVideos.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required to record videos'**
  String get cameraPermissionIsRequiredToRecordVideos;

  /// No description provided for @searchChatsMessages.
  ///
  /// In en, this message translates to:
  /// **'Search chats & messages'**
  String get searchChatsMessages;

  /// No description provided for @typeToSearchChatsOrMessages.
  ///
  /// In en, this message translates to:
  /// **'Type to search chats or messages'**
  String get typeToSearchChatsOrMessages;

  /// No description provided for @noChatsFound.
  ///
  /// In en, this message translates to:
  /// **'No chats found'**
  String get noChatsFound;

  /// No description provided for @errorLoadingConversations.
  ///
  /// In en, this message translates to:
  /// **'Error loading conversations'**
  String get errorLoadingConversations;

  /// No description provided for @createNewFilter.
  ///
  /// In en, this message translates to:
  /// **'Create New Filter'**
  String get createNewFilter;

  /// No description provided for @customFilter.
  ///
  /// In en, this message translates to:
  /// **'Custom Filter'**
  String get customFilter;

  /// No description provided for @createAFilterWithSpecificChats.
  ///
  /// In en, this message translates to:
  /// **'Create a filter with specific chats'**
  String get createAFilterWithSpecificChats;

  /// No description provided for @fromContactList.
  ///
  /// In en, this message translates to:
  /// **'From Contact List'**
  String get fromContactList;

  /// No description provided for @createFilterFromExistingContactList.
  ///
  /// In en, this message translates to:
  /// **'Create filter from existing contact list'**
  String get createFilterFromExistingContactList;

  /// No description provided for @reorderFilters.
  ///
  /// In en, this message translates to:
  /// **'Reorder Filters'**
  String get reorderFilters;

  /// No description provided for @changeTheOrderOfYourCustomFilters.
  ///
  /// In en, this message translates to:
  /// **'Change the order of your custom filters'**
  String get changeTheOrderOfYourCustomFilters;

  /// No description provided for @editFilter.
  ///
  /// In en, this message translates to:
  /// **'Edit Filter'**
  String get editFilter;

  /// No description provided for @deleteFilter.
  ///
  /// In en, this message translates to:
  /// **'Delete Filter'**
  String get deleteFilter;

  /// No description provided for @areYouSureYouWantToDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete?'**
  String get areYouSureYouWantToDelete;

  /// No description provided for @selectPlan.
  ///
  /// In en, this message translates to:
  /// **'Select Plan'**
  String get selectPlan;

  /// No description provided for @referralProgram.
  ///
  /// In en, this message translates to:
  /// **'Referral Program'**
  String get referralProgram;

  /// No description provided for @referralCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Referral code copied!'**
  String get referralCodeCopied;

  /// No description provided for @youCanAttachUpTo.
  ///
  /// In en, this message translates to:
  /// **'You can attach up to'**
  String get youCanAttachUpTo;

  /// No description provided for @saveOrder.
  ///
  /// In en, this message translates to:
  /// **'Save Order'**
  String get saveOrder;

  /// No description provided for @errorNavigatingToChat.
  ///
  /// In en, this message translates to:
  /// **'Error navigating to chat'**
  String get errorNavigatingToChat;

  /// No description provided for @filterOrderSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Filter order saved successfully'**
  String get filterOrderSavedSuccessfully;

  /// No description provided for @noConversationsFound.
  ///
  /// In en, this message translates to:
  /// **'No conversations found'**
  String get noConversationsFound;

  /// No description provided for @pleaseLogIn.
  ///
  /// In en, this message translates to:
  /// **'Please log in'**
  String get pleaseLogIn;

  /// No description provided for @visibilitySettingsUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Visibility settings updated successfully'**
  String get visibilitySettingsUpdatedSuccessfully;

  /// No description provided for @setDifferentVisibilityStatusForEachContactList.
  ///
  /// In en, this message translates to:
  /// **'Set different visibility status for each contact list'**
  String get setDifferentVisibilityStatusForEachContactList;

  /// No description provided for @noteContactsNotInAnyCustomListWillSeeTheMyContactsStatus.
  ///
  /// In en, this message translates to:
  /// **'Note: Contacts not in any custom list will see the \"My Contacts\" status'**
  String get noteContactsNotInAnyCustomListWillSeeTheMyContactsStatus;

  /// No description provided for @saveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get saveSettings;

  /// No description provided for @getPointsRewardedWheneverYourFriendsSubscribeRenewSubscription.
  ///
  /// In en, this message translates to:
  /// **'Get points rewarded whenever your friends subscribe/renew subscription'**
  String get getPointsRewardedWheneverYourFriendsSubscribeRenewSubscription;

  /// No description provided for @usePointsForInAppPurchasesContestsParticipationOrWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Use points for in app purchases, contests participation or withdrawal'**
  String get usePointsForInAppPurchasesContestsParticipationOrWithdrawal;

  /// No description provided for @hdidLabel.
  ///
  /// In en, this message translates to:
  /// **'HDID'**
  String get hdidLabel;

  /// No description provided for @hdidView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get hdidView;

  /// No description provided for @hdidNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get hdidNotSet;

  /// No description provided for @hdidVerifyDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify password'**
  String get hdidVerifyDialogTitle;

  /// No description provided for @hdidVerifyDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to reveal HDID'**
  String get hdidVerifyDialogBody;

  /// No description provided for @hdidPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get hdidPasswordHint;

  /// No description provided for @hdidEnterPasswordValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get hdidEnterPasswordValidation;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
