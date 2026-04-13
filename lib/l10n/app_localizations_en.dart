// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get dismiss => 'Dismiss';

  @override
  String get experiencingNetworkIssuesSomeFeaturesMayBeUnavailable =>
      'Experiencing network issues. Some features may be unavailable.';

  @override
  String get storageManagement => 'Storage Management';

  @override
  String get cleanUpTemporaryFilesAndCache =>
      'Clean up temporary files and cache';

  @override
  String get lastRun => 'Last Run:';

  @override
  String get lastCleanup => 'Last Cleanup';

  @override
  String get orphanedFiles => 'Orphaned Files';

  @override
  String get filesNotReferencedInDatabase => 'Files not referenced in database';

  @override
  String get networkCacheAndExpiredFiles => 'Network cache and expired files';

  @override
  String get expiredCache => 'Expired Cache';

  @override
  String get thumbnailsOlderThan30Days => 'Thumbnails older than 30 days';

  @override
  String get oldThumbnails => 'Old Thumbnails';

  @override
  String get filesOlderThan24Hours => 'Files older than 24 hours';

  @override
  String get temporaryFiles => 'Temporary Files';

  @override
  String get cleanupCategories => 'Cleanup Categories';

  @override
  String get backgroundTasksMayBeDisabledInDeviceSettingsPleaseEnableBackgroundAppRefreshForAutomaticCleanup =>
      'Background tasks may be disabled in device settings. Please enable background app refresh for automatic cleanup.';

  @override
  String get enabled => 'Enabled';

  @override
  String get disabled => 'Disabled';

  @override
  String get backgroundCleanup => 'Background Cleanup';

  @override
  String get automaticDailyCleanupRunsInTheBackgroundToKeepYourStorageOptimized =>
      'Automatic daily cleanup runs in the background to keep your storage optimized.';

  @override
  String get automaticCleanup => 'Automatic Cleanup';

  @override
  String get nothingToClean => 'Nothing to Clean';

  @override
  String get cleanNow => 'Clean Now ';

  @override
  String get manuallyCleanUpTemporaryFilesOldThumbnailsExpiredCacheAndOrphanedFiles =>
      'Manually clean up temporary files, old thumbnails, expired cache, and orphaned files.';

  @override
  String get manualCleanup => 'Manual Cleanup';

  @override
  String get loadingStorageInformation => 'Loading storage information...';

  @override
  String get totalCleanable => 'Total Cleanable:';

  @override
  String get cacheFiles => 'Cache Files';

  @override
  String get storageOverview => 'Storage Overview';

  @override
  String get justNow => 'Just now';

  @override
  String get day => 'day';

  @override
  String get ago => 'ago';

  @override
  String get hour => 'hour';

  @override
  String get minute => ' minute';

  @override
  String get cancel => 'Cancel';

  @override
  String get online => 'Online';

  @override
  String get returnedFromStripe => 'Returned from Stripe';

  @override
  String get cleanupFailed => 'Cleanup failed';

  @override
  String get month => '/month';

  @override
  String get startingAt => 'Starting at ';

  @override
  String get upgradeAt => 'Upgrade at ';

  @override
  String get downgradeAt => 'Downgrade at ';

  @override
  String get currentlyActive => 'Currently active';

  @override
  String get tierFreemium => 'Freemium';

  @override
  String get tierStandard => 'Standard';

  @override
  String get tierPremium => 'Premium';

  @override
  String get monthlyLabel => 'Monthly';

  @override
  String get yearlyLabel => 'Yearly';

  @override
  String get monthlyPeriod => 'Monthly';

  @override
  String get annualPeriod => 'Annual';

  @override
  String noProductsAvailableFor(Object title) {
    return 'No products available for $title';
  }

  @override
  String get stayFlexibleWithAOneMonthCommitment =>
      'Stay Flexible with a one-month commitment';

  @override
  String get daysFreeTrialThen => '7 days free trial then';

  @override
  String get monthlyYouCanCancelAnytime => ' monthly. You can cancel anytime';

  @override
  String get paymentsWillProcessesAfterThisStep =>
      'Payments will processes after this step.';

  @override
  String get confirm => 'Confirm';

  @override
  String get subscriptionPlan => 'Subscription Plan';

  @override
  String get unableToLoadPlansPleaseTryAgainLater =>
      'Unable to load plans. Please try again later.';

  @override
  String get paymentComplete => 'Payment Complete';

  @override
  String get setupProfile => 'Setup Profile';

  @override
  String get goToHome => 'Go to Home';

  @override
  String get failedToSubscribe => 'Failed to subscribe';

  @override
  String get noSubscriptionTiersAvailable => 'No subscription tiers available.';

  @override
  String get comparePlan => 'Compare plan';

  @override
  String get loginOrSignupToSubscribeToAnyPlan =>
      'Login or Signup to subscribe to any plan';

  @override
  String get noActiveSubscriptionFoundToRestore =>
      'No active subscription found to restore.';

  @override
  String get restoredPurchases => 'Restored purchases';

  @override
  String get restoreFailed => 'Restore failed';

  @override
  String get restore => 'Restore';

  @override
  String get chooseBillingPeriod => 'Choose billing period';

  @override
  String get purchaseFailedPleaseTryAgain =>
      'Purchase failed. Please try again.';

  @override
  String get yearlyPricingPlansSave20 => 'Yearly Pricing Plans - Save 20% 🎉';

  @override
  String get monthlyPricingPlansBestValueWithStandard =>
      'Monthly Pricing Plans - Best Value with Standard🔥';

  @override
  String get unlimited => 'Unlimited';

  @override
  String get receiveOnly => 'Receive only';

  @override
  String get sendReceiveHighValue => 'Send & receive (high value)';

  @override
  String get sendReceiveMediumValue => 'Send & receive (medium value)';

  @override
  String get fullCustomization => 'Full customization';

  @override
  String get limitedOptions => 'Limited options';

  @override
  String get notAvailable => 'Not available';

  @override
  String get notSpecified => 'Not specified';

  @override
  String get prioritySupport => 'Priority support';

  @override
  String get limitedPrioritySupport => 'Limited priority support';

  @override
  String get standardSupport => 'Standard support';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get allContests => 'All contests';

  @override
  String get dailyWeekly => 'Daily & weekly';

  @override
  String get dailyLowPrizes => 'Daily (low prizes)';

  @override
  String get noSubscriptionDataAvailableConnectToTheInternetToSync =>
      'No subscription data available. Connect to the internet to sync.';

  @override
  String get included => 'Included';

  @override
  String get endToEndEncryption => 'End-to-End Encryption';

  @override
  String get noAdsDataSharing => 'No Ads & Data Sharing';

  @override
  String get themesStickers => 'Themes & Stickers';

  @override
  String get groupChats => 'Group Chats';

  @override
  String get voiceVideoCalls => 'Voice & Video Calls';

  @override
  String get cloudBackup => 'Cloud Backup';

  @override
  String get exclusiveRewards => 'Exclusive Rewards';

  @override
  String get features => 'Features';

  @override
  String get price => 'Price';

  @override
  String get yearlyPrice => 'Yearly Price';

  @override
  String get nA => 'N/A';

  @override
  String get fileUploadNlimit => 'File Upload\\nLimit';

  @override
  String get messagesNmonth => 'Messages /\\nMonth';

  @override
  String get callMinutesNmonth => 'Call Minutes /\\nMonth';

  @override
  String get videoMinutesNmonth => 'Video Minutes /\\nMonth';

  @override
  String get downloadQuota => 'Download Quota';

  @override
  String get storageNquota => 'Storage\\nQuota';

  @override
  String get devicesAllowed => 'Devices Allowed';

  @override
  String get monthlyReferrals => 'Monthly Referrals';

  @override
  String get contestAccess => 'Contest Access';

  @override
  String get monthlyEarningsCap => 'Monthly Earnings Cap';

  @override
  String get withdrawalPolicy => 'Withdrawal Policy';

  @override
  String get giftAccess => 'Gift Access';

  @override
  String get customization => 'Customization';

  @override
  String get supportLevel => 'Support Level';

  @override
  String get earlyAccess => 'Early Access';

  @override
  String get get => 'Get';

  @override
  String get buyNow => 'Buy Now';

  @override
  String get buyPoints => 'Buy Points';

  @override
  String get unableToLoadPointsPleaseTryAgainLater =>
      'Unable to load points. Please try again later.';

  @override
  String get points => 'Points';

  @override
  String get noPointsPackagesAvailable => 'No points packages available';

  @override
  String get purchase => 'Purchase';

  @override
  String get tfor => 'for';

  @override
  String get chatsThatTickYourPrivacyAndSecurityConcerns =>
      'Chats that tick your privacy and security concerns';

  @override
  String get purchased => 'Purchased';

  @override
  String get getStarted => 'Get Started';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get clearAll => 'Clear all';

  @override
  String get youAreAllSet => 'You are all set';

  @override
  String get errorLoadingNotifications => 'Error loading notifications';

  @override
  String get colorScheme => 'Color Scheme';

  @override
  String get darkTheme => 'Dark theme';

  @override
  String get lightTheme => 'Light theme';

  @override
  String get followSystemTheme => 'Follow system theme';

  @override
  String get systemDefault => 'System Default';

  @override
  String get themeMode => 'Theme Mode';

  @override
  String get themes => 'Themes';

  @override
  String get createNewList => '+ Create New List';

  @override
  String get contacts => 'Contacts';

  @override
  String get createContactList => 'Create Contact List';

  @override
  String get listName => 'List Name';

  @override
  String get enterListName => 'Enter list name';

  @override
  String get youCanAddContactsToThisListLaterFromYourContactsPage =>
      'You can add contacts to this list later from your contacts page.';

  @override
  String get create => 'Create';

  @override
  String get pleaseEnterAListName => 'Please enter a list name';

  @override
  String get aListWithThisNameAlreadyExists =>
      'A list with this name already exists';

  @override
  String get contactList => 'Contact list';

  @override
  String get createdSuccessfully => 'created successfully';

  @override
  String get failedToCreateContactList => 'Failed to create contact list';

  @override
  String get chooseWhichContactListsCanSeeYourStatusOthersWillSeeYouAsInvisible =>
      'Choose which contact lists can see your status. Others will see you as invisible.';

  @override
  String get applyStatus => 'Apply Status';

  @override
  String get statusUpdatedSuccessfully => 'Status updated successfully';

  @override
  String get failedToUpdateStatus => 'Failed to update status';

  @override
  String get minutesAgo => 'minutes ago';

  @override
  String get hoursAgo => 'hours ago';

  @override
  String get visibilityStatus => 'Visibility Status';

  @override
  String get currentStatus => 'Current Status';

  @override
  String get visibleTo => 'Visible to';

  @override
  String get lastUpdated => 'Last updated';

  @override
  String get selectStatus => 'Select Status';

  @override
  String get automaticallyUpdatesBasedOnYourActivity =>
      'Automatically updates based on your activity';

  @override
  String get othersWillSeeYouAsBusy => 'Others will see you as busy';

  @override
  String get othersWillSeeYouAsOffline => 'Others will see you as offline';

  @override
  String get createList => 'Create List';

  @override
  String get listA => 'List A';

  @override
  String get myContacts => 'My Contacts';

  @override
  String get systemGeneratedVisibility => 'System Generated Visibility';

  @override
  String get yourAutomaticVisibilityBasedOneUse =>
      'Your Automatic Visibility Based one use';

  @override
  String get offline => 'Offline';

  @override
  String get away => 'Away';

  @override
  String get failedToUpdateFontSize => 'Failed to update font size';

  @override
  String get fontSizeUpdatedForAllChats => 'Font size updated for all chats';

  @override
  String get fontSize => 'Font Size';

  @override
  String get wallpaper => 'Wallpaper';

  @override
  String get failedToUpdateWallpaper => 'Failed to update wallpaper';

  @override
  String get wallpaperUpdatedForAllChats => 'Wallpaper updated for all chats';

  @override
  String get manageChats => 'Manage Chats';

  @override
  String get friendsOfFriends => 'Friends of Friends';

  @override
  String get allUsers => 'All Users';

  @override
  String get failedToUpdateSetting => 'Failed to update setting';

  @override
  String get contactRequestSettingUpdated => 'Contact request setting updated';

  @override
  String get loading => 'Loading...';

  @override
  String get allowContactRequestsFrom => 'Allow Contact Requests from';

  @override
  String get failedToLoadPhoneSetting => 'Failed to load phone setting';

  @override
  String get failedToUpdatePhoneLookupSetting =>
      'Failed to update phone lookup setting';

  @override
  String get phoneLookupSettingUpdated => 'Phone lookup setting updated';

  @override
  String get withPhone => 'With Phone';

  @override
  String get failedToLoadEmailSetting => 'Failed to load email setting';

  @override
  String get failedToUpdateEmailLookupSetting =>
      'Failed to update email lookup setting';

  @override
  String get emailLookupSettingUpdated => 'Email lookup setting updated';

  @override
  String get withEmail => 'With Email';

  @override
  String get peopleCanFindYouWith => 'People can find you with';

  @override
  String get contactLookupSettings => 'Contact Lookup Settings';

  @override
  String get processing => 'Processing...';

  @override
  String get logoutAllSessions => 'Logout All Sessions';

  @override
  String get thisActionCannotBeUndoneMakeSureYouHaveAccessToYourLoginCredentialsBeforeProceeding =>
      'This action cannot be undone. Make sure you have access to your login credentials before proceeding.';

  @override
  String get importantNotice => 'Important Notice';

  @override
  String get theLogoutTakesEffectImmediatelyAcrossAllYourDevices =>
      'The logout takes effect immediately across all your devices.';

  @override
  String get immediateEffect => 'Immediate Effect';

  @override
  String get reAuthenticationRequired => 'Re-authentication Required';

  @override
  String get youWillNeedToLogInAgainOnAnyDeviceYouWantToUse =>
      'You will need to log in again on any device you want to use.';

  @override
  String get allActiveAuthenticationTokensWillBeInvalidatedAndCannotBeUsedAgain =>
      'All active authentication tokens will be invalidated and cannot be used again.';

  @override
  String get sessionSecurity => 'Session Security';

  @override
  String get youWillBeSignedOutFromAllDevicesIncludingPhonesTabletsAndComputers =>
      'You will be signed out from all devices including phones, tablets, and computers.';

  @override
  String get allDevicesLoggedOut => 'All Devices Logged Out';

  @override
  String get whatHappensWhenYouLogoutAllSessions =>
      'What Happens When You Logout All Sessions';

  @override
  String get localSessionWillBeTerminatedWithEnhancedSecurityMeasures =>
      'Local session will be terminated with enhanced security measures.';

  @override
  String get allSessionsWillBeTerminatedAcrossAllDevicesUsingFirebaseSOfficialSessionManagement =>
      'All sessions will be terminated across all devices using Firebase\'s official session management.';

  @override
  String get enhancedLocalSecurity => 'Enhanced Local Security';

  @override
  String get maximumSecurityAvailable => 'Maximum Security Available';

  @override
  String get thisActionWillLogYouOutFromAllDevicesWhereYouReCurrentlySignedInIncludingThisOneAllActiveSessionsWillBeTerminatedImmediately =>
      'This action will log you out from all devices where you\'re currently signed in, including this one. All active sessions will be terminated immediately.';

  @override
  String get terminateAllActiveSessions => 'Terminate all active sessions';

  @override
  String get logoutFromAllDevices => 'Logout from All Devices';

  @override
  String get logoutOfAllSessions => 'Logout of All Sessions';

  @override
  String get successfullyLoggedOutWithEnhancedLocalSecurityMeasures =>
      'Successfully logged out with enhanced local security measures';

  @override
  String get usingEnhancedLocalSecurityMeasuresCloudFunctionNotAvailable =>
      'Using enhanced local security measures (Cloud Function not available)';

  @override
  String get successfullyLoggedOutFromAllSessionsAcrossAllDevices =>
      'Successfully logged out from all sessions across all devices';

  @override
  String get logoutAll => 'Logout All';

  @override
  String get thisActionCannotBeUndone => 'This action cannot be undone';

  @override
  String get thisWillTerminateAllActiveSessionsAcrossAllYourDevicesIncludingThisOneYouWillNeedToLogInAgainOnAllDevices =>
      'This will terminate all active sessions across all your devices, including this one. You will need to log in again on all devices.';

  @override
  String get areYouSureYouWantToLogOutFromAllDevices =>
      'Are you sure you want to log out from all devices?';

  @override
  String get logoutFromAllSessions => 'Logout from All Sessions';

  @override
  String get youRecentlyLoggedOutFromAllSessions =>
      'You recently logged out from all sessions';

  @override
  String get changePassword => 'Change Password';

  @override
  String get verifyPassword => 'Verify Password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get pleaseConfirmYourNewPassword => 'Please confirm your new password';

  @override
  String get confirmNewPassword => 'Confirm New Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get enterYourNewPassword => 'Enter your new password';

  @override
  String get resendCode => 'Resend Code';

  @override
  String get youCanRequestANewCode => 'You can request a new code';

  @override
  String get codeSentTo => 'Code sent to';

  @override
  String get enterTheVerificationCodeSentToYourPhone =>
      'Enter the verification code sent to your phone';

  @override
  String get twoFactorAuthentication => 'Two-Factor Authentication';

  @override
  String get currentPasswordIsRequired => 'Current password is required';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get pleaseEnterYourCurrentPasswordToContinue =>
      'Please enter your current password to continue';

  @override
  String get ok => 'OK';

  @override
  String get yourPasswordHasBeenChangedSuccessfully =>
      'Your password has been changed successfully!';

  @override
  String get success => 'Success';

  @override
  String get unexpectedMfaRequirementPleaseTryAgain =>
      'Unexpected MFA requirement. Please try again.';

  @override
  String get pleaseWait => 'Please wait ';

  @override
  String get beforeRequestingANewCode => 'before requesting a new code';

  @override
  String get mfaVerificationSuccessful => 'MFA verification successful';

  @override
  String get pleaseRequestANewCode => 'Please request a new code';

  @override
  String get verificationCodeSentToYourPhone =>
      'Verification code sent to your phone';

  @override
  String get done => 'Done';

  @override
  String get wohooYourMoneyIsOnTheWay => 'Wohoo! your money is on the way';

  @override
  String get withdrawRequested => 'withdraw requested!';

  @override
  String get insufficientWithdrawablePoints =>
      'Insufficient withdrawable points';

  @override
  String get maximumWithdrawalAmountIs => 'Maximum withdrawal amount is';

  @override
  String get perTransaction => 'per transaction';

  @override
  String get youNeedAtLeast => 'You need at least';

  @override
  String get pointsToWithdraw => 'points to withdraw';

  @override
  String get minimumWithdrawThresholdIs => 'Minimum withdraw threshold is';

  @override
  String get pleaseEnterValidPointsToWithdraw =>
      'Please enter valid points to withdraw';

  @override
  String get withdrawNow => 'Withdraw Now';

  @override
  String get remainingEarned => 'Remaining (Earned):';

  @override
  String get pointsToMoneyRate => 'Points to Money Rate:';

  @override
  String get youWillReceive => 'You will Receive';

  @override
  String get withdrawPoints => 'Withdraw Points:';

  @override
  String get maxFrequency => 'Max frequency:';

  @override
  String get maxPerWithdrawal => 'Max per withdrawal:';

  @override
  String get minThreshold => 'Min threshold:';

  @override
  String get yourWithdrawalPolicy => 'Your Withdrawal Policy:';

  @override
  String get availableEarned => 'Available (Earned):';

  @override
  String get stripeHostsYourPayoutDetailsUseTheButtonAboveToUpdateBankAccountAddressOrIdentityDocuments =>
      'Stripe hosts your payout details. Use the button above to update bank account, address, or identity documents.';

  @override
  String get changePayoutDetails => 'Change payout details';

  @override
  String get setUpWithStripe => 'Set up with Stripe';

  @override
  String get requirementsDue => 'Requirements due';

  @override
  String get incomplete => 'Incomplete';

  @override
  String get detailsSubmitted => 'Details submitted';

  @override
  String get payoutsEnabled => 'Payouts enabled';

  @override
  String get stripeConnectAccount => 'Stripe Connect account';

  @override
  String get withdrawTo => 'Withdraw to';

  @override
  String get noWithdrawalsYet => 'No withdrawals yet.';

  @override
  String get noRewardHistoryFound => 'No reward history found.';

  @override
  String get title => 'Title';

  @override
  String get withdrawalsHistory => 'Withdrawals History';

  @override
  String get rewardsHistory => 'Rewards History';

  @override
  String get purchasedNonWithdrawable => 'Purchased (Non-withdrawable)';

  @override
  String get earnedWithdrawable => 'Earned (Withdrawable)';

  @override
  String get totalPoints => 'Total Points:';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get rearwardsWithdrawals => 'Rearwards & Withdrawals';

  @override
  String get payoutFailed => 'Payout failed';

  @override
  String get withdrawalNotAllowed => 'Withdrawal not allowed';

  @override
  String get failedToOpenUpdateLink => 'Failed to open update link';

  @override
  String get unableToOpenStripeOnboarding => 'Unable to open Stripe onboarding';

  @override
  String get manageYourPayoutDetailsOnStripe =>
      'Manage your payout details on Stripe';

  @override
  String get setUpPayoutsWithStripe => 'Set up payouts with Stripe';

  @override
  String get connectYourAccountWithStripeToSecurelyReceivePayoutsWeUseStripeConnectExpress =>
      'Connect your account with Stripe to securely receive payouts. We use Stripe Connect Express.';

  @override
  String get setUpStripeToReceivePayouts => 'Set up Stripe to receive payouts';

  @override
  String get continueOnboarding => 'Continue onboarding';

  @override
  String get refresh => 'Refresh';

  @override
  String get payoutMethod => 'Payout Method';

  @override
  String get failedToStartOnboarding => 'Failed to start onboarding';

  @override
  String get unableToOpenLink => 'Unable to open link';

  @override
  String get failedToLoadStripeStatus => 'Failed to load Stripe status';

  @override
  String get participated => 'Participated';

  @override
  String get worldRank => 'World Rank';

  @override
  String get contestWin => 'Contest Win';

  @override
  String get pointsTillDate => 'Points Till Date';

  @override
  String get verified => 'Verified';

  @override
  String get verifyNowRefresh => 'Verify now/Refresh';

  @override
  String get email => 'Email';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get addBio => 'Add bio';

  @override
  String get bio => 'Bio';

  @override
  String get addAddress => 'Add address';

  @override
  String get address => 'Address';

  @override
  String get noGenderSelected => 'No gender selected';

  @override
  String get gender => 'Gender';

  @override
  String get ddMmYyyy => 'DD/MM/YYYY';

  @override
  String get dob => 'DOB';

  @override
  String get username => 'Username';

  @override
  String get myProfile => 'My Profile';

  @override
  String get save => 'Save';

  @override
  String get preferNoToSay => 'Prefer no to say';

  @override
  String get female => 'Female';

  @override
  String get male => 'Male';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get fullName => 'Full Name';

  @override
  String get tooManyRequestsPleaseTryAgainLater =>
      'Too many requests. Please try again later.';

  @override
  String get userAccountNotFound => 'User account not found';

  @override
  String get pleaseTryAgainRecentLoginRequiredForSecurity =>
      'Please try again. Recent login required for security.';

  @override
  String get invalidEmailAddress => 'Invalid email address';

  @override
  String get emailAlreadyInUseByAnotherAccount =>
      'Email already in use by another account';

  @override
  String get errorUpdatingProfile => 'Error updating profile';

  @override
  String get emailUpdateCancelled => 'Email update cancelled';

  @override
  String get password => 'Password';

  @override
  String get forSecurityReasonsPleaseEnterYourPasswordToUpdateYourEmailAddress =>
      'For security reasons, please enter your password to update your email address.';

  @override
  String get reauthenticationRequired => 'Reauthentication Required';

  @override
  String get failedToSaveProfile => 'Failed to save profile';

  @override
  String get profileUpdatedSuccessfully => 'Profile updated successfully';

  @override
  String get errorSelectingImage => 'Error selecting image';

  @override
  String get failedToUploadWallpaper => 'Failed to upload wallpaper';

  @override
  String get wallpaperUploadedSuccessfully => 'Wallpaper uploaded successfully';

  @override
  String get failedToLoadWallpapers => 'Failed to load wallpapers';

  @override
  String get noDefaultWallpapersAvailable => 'No default wallpapers available';

  @override
  String get defaultWallpapers => 'Default Wallpapers';

  @override
  String get recentWallpapers => 'Recent Wallpapers';

  @override
  String get joinMeOnChattickSecurePrivateMessaging =>
      'Join me on Chattick - secure, private messaging! ';

  @override
  String get yourReferralCode => 'Your Referral Code';

  @override
  String get copyCode => 'Copy Code';

  @override
  String get shareLink => 'Share Link';

  @override
  String get totalEarnings => 'Total Earnings';

  @override
  String get referrals => 'Referrals';

  @override
  String get howItWorks => 'How it Works';

  @override
  String get shareYourLink => 'Share Your Link';

  @override
  String get sendYourUniqueReferralLinkToFriends =>
      'Send your unique referral link to friends';

  @override
  String get theySignUp => 'They Sign Up';

  @override
  String get yourFriendsDownloadAndRegisterUsingYourLink =>
      'Your friends register using your link or using your referral code';

  @override
  String get earnRewards => 'Earn Rewards';

  @override
  String get getRewardedWhenYourFriendsMakePurchases =>
      'Get rewarded when your friends make purchases';

  @override
  String get noReferralsYet => 'No Referrals Yet';

  @override
  String get shareYourReferralLinkToStartEarning =>
      'Share your referral link to start earning!';

  @override
  String get yourReferrals => 'Your Referrals';

  @override
  String get unknownDate => 'Unknown date';

  @override
  String get joined => 'Joined';

  @override
  String get earned => 'earned';

  @override
  String get failedToLoadStats => 'Failed to load stats';

  @override
  String get uploadFromGallery => 'Upload from Gallery';

  @override
  String get wallpaperOptions => 'Wallpaper Options';

  @override
  String get noWallpaperSelected => 'No wallpaper selected';

  @override
  String get selectGroupWallpaper => 'Select Group Wallpaper';

  @override
  String get clearMessagesOnScreenOff => 'Clear Messages on Screen Off';

  @override
  String get deleteUnsentMessages => 'Delete Unsent Messages';

  @override
  String get deleteSeenMessages => 'Delete Seen Messages';

  @override
  String get messageDisappearing => 'Message Disappearing';

  @override
  String get sendInvitations => 'Send Invitations';

  @override
  String get shareLinks => 'Share Links';

  @override
  String get fileSharing => 'File Sharing';

  @override
  String get videoCalls => 'Video Calls';

  @override
  String get audioCalls => 'Audio Calls';

  @override
  String get sendMessages => 'Send Messages';

  @override
  String get configureGroupMemberPermissions =>
      'Configure group member permissions';

  @override
  String get groupPermissions => 'Group Permissions';

  @override
  String get recording => 'Recording...';

  @override
  String get onlyAdminsCanStartVoiceCalls =>
      'Only admins can start voice calls';

  @override
  String get cannotStartVoiceCallNoNetworkConnection =>
      'Cannot start voice call: No network connection';

  @override
  String get onlyAdminsCanStartVideoCalls =>
      'Only admins can start video calls';

  @override
  String get cannotStartVideoCallNoNetworkConnection =>
      'Cannot start video call: No network connection';

  @override
  String get acceptedGroupSettings => 'accepted group settings';

  @override
  String get rejectedGroupSettings => 'rejected group settings';

  @override
  String get screenshots => 'Screenshots';

  @override
  String get messageCopy => 'Message Copy';

  @override
  String get messageForwarding => 'Message Forwarding';

  @override
  String get messageSharing => 'Message Sharing';

  @override
  String get messageExport => 'Message Export';

  @override
  String get messageDeliveryStatus => 'Message Delivery Status';

  @override
  String get saveMediaToGallery => 'Save Media to Gallery';

  @override
  String get wantsToChangeGroupSetting => 'wants to change group setting';

  @override
  String get wantToChangeFollowingGroupSettings =>
      'want to change following group settings';

  @override
  String get groupMembersMembercount => '\'Group Members:\' \$memberCount';

  @override
  String get groupMembers => 'Group Members:';

  @override
  String get updateSettings => 'Update Settings';

  @override
  String get requestChanges => 'Request Changes';

  @override
  String get updating => 'Updating...';

  @override
  String get sendingRequests => 'Sending Requests...';

  @override
  String get allowSavingMediaFromThisGroupChatToGallery =>
      'Allow saving media from this group chat to gallery';

  @override
  String get showMessageDeliveryStatusInThisGroupChat =>
      'Show message delivery status in this group chat';

  @override
  String get allowExportingMessagesFromThisGroupChat =>
      'Allow exporting messages from this group chat';

  @override
  String get allowSharingMessagesFromThisGroupChat =>
      'Allow sharing messages from this group chat';

  @override
  String get allowForwardingMessagesFromThisGroupChat =>
      'Allow forwarding messages from this group chat';

  @override
  String get allowCopyingMessagesFromThisGroupChat =>
      'Allow copying messages from this group chat';

  @override
  String get allowTakingScreenshotsOfThisGroupChat =>
      'Allow taking screenshots of this group chat';

  @override
  String get privacySecurity => 'Privacy & Security';

  @override
  String get youCanRequestChangesToTheseSettingsGroupAdminsWillReviewAndApproveYourRequests =>
      'You can request changes to these settings. Group admins will review and approve your requests.';

  @override
  String get admin => 'Admin';

  @override
  String get member => 'Member';

  @override
  String get reset => 'Reset';

  @override
  String get groupSharedSettings => 'Group Shared Settings';

  @override
  String get areYouSureYouWantToResetAllSharedSettingsToTheirDefaultValues =>
      'Are you sure you want to reset all shared settings to their default values?';

  @override
  String get resetToDefaults => 'Reset to Defaults';

  @override
  String get failedToUpdateSharedSettings => 'Failed to update shared settings';

  @override
  String get settingsChangeRequestsSentToGroupAdmins =>
      'Settings change requests sent to group admins';

  @override
  String get sharedSettingsUpdatedSuccessfully =>
      'Shared settings updated successfully';

  @override
  String get youHaveLeftTheGroup => 'You have left the group';

  @override
  String get failedToSendLeaveNotificationError =>
      'Failed to send leave notification: \$error';

  @override
  String get leftTheGroup => 'left the group';

  @override
  String get leave => 'Leave';

  @override
  String get areYouSureYouWantToLeaveTheGroup =>
      'Are you sure you want to leave the group?';

  @override
  String get leaveGroup => 'Leave Group';

  @override
  String get asTheOnlyAdminYouCannotLeaveTheGroupPleaseAppointANewAdminFirst =>
      'As the only admin, you cannot leave the group. Please appoint a new admin first.';

  @override
  String get muteMessages => 'Mute Messages';

  @override
  String get muteVideoCalls => 'Mute Video Calls';

  @override
  String get muteVoiceCalls => 'Mute Voice Calls';

  @override
  String get select => 'Select';

  @override
  String get customGroupSettings => 'Custom Group Settings';

  @override
  String get manage => 'Manage';

  @override
  String get clearMessagesOffScreen => 'Clear Messages (Off Screen)';

  @override
  String get sendGroupInvitation => 'Send Group Invitation';

  @override
  String get allowLinks => 'Allow Links';

  @override
  String get allowVideoCalls => 'Allow Video Calls';

  @override
  String get allowAudioCalls => 'Allow Audio Calls';

  @override
  String get allowMessages => 'Allow Messages';

  @override
  String get isNowAnAdmin => 'is now an admin';

  @override
  String get anAdmin => 'an admin?';

  @override
  String get made => 'made';

  @override
  String get makeAdmin => 'Make Admin';

  @override
  String get areYouSureYouWantToMake => 'Are you sure you want to make';

  @override
  String get hasBeenRemovedFromTheGroup => 'has been removed from the group';

  @override
  String get removed => 'removed';

  @override
  String get fromGroup => 'From group';

  @override
  String get remove => 'Remove';

  @override
  String get areYouSureYouWantToRemove => 'Are you sure you want to remove';

  @override
  String get fromTheGroup => 'from the group?';

  @override
  String get removeMember => 'Remove Member';

  @override
  String get reportGroup => 'Report Group';

  @override
  String get viewAll => 'View All';

  @override
  String get searchMembers => 'Search members';

  @override
  String get addMembers => 'Add Members';

  @override
  String get members => 'Members';

  @override
  String get mediaLinksAndDocs => 'Media, Links and Docs';

  @override
  String get cannotStartVideoCallNoInternetConnection =>
      'Cannot start video call: No internet connection';

  @override
  String get audio => 'Audio';

  @override
  String get cannotStartVoiceCallNoInternetConnection =>
      'Cannot start voice call: No internet connection';

  @override
  String get addMember => 'Add Member';

  @override
  String get onlyAdminsCanAddMembers => 'Only admins can add members';

  @override
  String get noDescription => 'No description';

  @override
  String get editGroupProfile => 'Edit Group Profile';

  @override
  String get groupInfo => 'Group Info';

  @override
  String get failedToLeaveGroup => 'Failed to leave group';

  @override
  String get youHaveDeclinedTheGroupInvitation =>
      'You have declined the group invitation';

  @override
  String get error => 'Error';

  @override
  String get messageNotFoundOrMayHaveBeenDeleted =>
      'Message not found or may have been deleted';

  @override
  String get onlyGroupAdminsCanEditTheGroupProfile =>
      'Only group admins can edit the group profile';

  @override
  String get saving => 'Saving...';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get enterGroupDescriptionOptional =>
      'Enter group description (optional)';

  @override
  String get groupDescription => 'Group Description';

  @override
  String get enterGroupName => 'Enter group name';

  @override
  String get groupName => 'Group Name';

  @override
  String get removeCoverPhoto => 'Remove Cover Photo';

  @override
  String get removeGroupPhoto => 'Remove Group Photo';

  @override
  String get failedToTakePhoto => 'Failed to take photo';

  @override
  String get takeCoverPhoto => 'Take Cover Photo';

  @override
  String get takeGroupPhoto => 'Take Group Photo';

  @override
  String get chooseCoverPhoto => 'Choose Cover Photo';

  @override
  String get chooseGroupPhoto => 'Choose Group Photo';

  @override
  String get failedToUpdateGroupProfile => 'Failed to update group profile';

  @override
  String get groupProfileUpdatedSuccessfully =>
      'Group profile updated successfully';

  @override
  String get onlyAdminsCanEditGroupProfile =>
      'Only admins can edit group profile';

  @override
  String get failedToPickCoverImage => 'Failed to pick cover image';

  @override
  String get failedToPickGroupImage => 'Failed to pick group image';

  @override
  String get addSelectedMembers => 'Add Selected Members';

  @override
  String get failedToAddMembers => 'Failed to add members';

  @override
  String get failedToInviteMember => 'Failed to invite member';

  @override
  String get successfullyInvitedMembers => 'Successfully invited members';

  @override
  String get pleaseSelectAtLeastOneContactToInvite =>
      'Please select at least one contact to invite';

  @override
  String get errorLoadingContacts => 'Error loading contacts';

  @override
  String get noContactsAvailableToAdd => 'No contacts available to add';

  @override
  String get noContactsFoundFor => 'No contacts found for ';

  @override
  String get selected => 'selected';

  @override
  String get searchContactsToInvite => 'Search contacts to invite';

  @override
  String get errorFetchingGroups => 'Error fetching groups';

  @override
  String get noGroupsFound => 'No groups found';

  @override
  String get createNewGroup => 'Create New Group';

  @override
  String get yourGroups => 'Your Groups';

  @override
  String get manageGroups => 'Manage Groups';

  @override
  String get createGroup => 'Create Group';

  @override
  String get failedToCreateGroup => 'Failed to create group';

  @override
  String get groupCreatedAndInvitationsSentSuccessfully =>
      'Group created and invitations sent successfully';

  @override
  String get searchForContactsToInvite => 'Search for contacts to invite';

  @override
  String get noContactsFound => 'No contacts found';

  @override
  String get groupDescriptionOptional => 'Group Description (Optional)';

  @override
  String get addPhoto => 'Add Photo';

  @override
  String get removePhoto => 'Remove Photo';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get failedToPickImage => 'Failed to pick image';

  @override
  String get requestSentSuccessfully => 'Request sent successfully';

  @override
  String get failedToSendRequest => 'Failed to send request';

  @override
  String get send => 'Send';

  @override
  String get addAMessageOptional => 'Add a message (optional)';

  @override
  String get sendRequest => 'Send Request';

  @override
  String get request => 'Request';

  @override
  String get requested => 'Requested';

  @override
  String get message => 'Message';

  @override
  String get blocked => 'Blocked';

  @override
  String get accept => 'Accept';

  @override
  String get failedToAcceptRequest => 'Failed to accept request';

  @override
  String get requestHasBeenAccepted => 'Request has been accepted';

  @override
  String get reject => 'Reject';

  @override
  String get failedToRejectRequest => 'Failed to reject request';

  @override
  String get requestHasBeenRejected => 'Request has been rejected';

  @override
  String get videoCall => 'Video Call';

  @override
  String get voiceChat => 'Voice Chat';

  @override
  String get areYouSureYouWantToDeleteThisContact =>
      'Are you sure you want to delete this contact';

  @override
  String get deleteContact => 'Delete Contact';

  @override
  String get failedToBlockContact => 'Failed to block contact';

  @override
  String get contactHasBeenBlocked => 'Contact has been blocked';

  @override
  String get areYouSureYouWantToBlockThisContact =>
      'Are you sure you want to block this contact';

  @override
  String get block => 'Block';

  @override
  String get blockContact => 'Block Contact';

  @override
  String get you => 'You';

  @override
  String get add => 'Add';

  @override
  String get invite => 'Invite';

  @override
  String get activeOnly => 'Active Only';

  @override
  String get sentRequest => 'Sent Request';

  @override
  String get noContactsIn => 'No contacts in ';

  @override
  String get list => 'list';

  @override
  String get selectACustomListToViewContacts =>
      'Select a custom list to view contacts';

  @override
  String get contactListUpdatedSuccessfully =>
      'Contact list updated successfully';

  @override
  String get failedToDeleteContact => 'Failed to delete contact';

  @override
  String get sendMessageToThatList => 'Send Message to that list';

  @override
  String get errorLoadingContactsFromList => 'Error loading contacts from list';

  @override
  String get loadingContacts => 'Loading contacts...';

  @override
  String get failedToSendMessage => 'Failed to send message';

  @override
  String get messageSentSuccessfullyToAllContactsInTheList =>
      'Message sent successfully to all contacts in the list';

  @override
  String get noContactsFoundInTheSelectedList =>
      'No contacts found in the selected list';

  @override
  String get pleaseEnterAMessage => 'Please enter a message';

  @override
  String get pleaseSelectACustomListFirst =>
      'Please select a custom list first';

  @override
  String get errorLoadingCustomLists => 'Error loading custom lists';

  @override
  String get tapToCreateACustomList => 'Tap + to create a custom list';

  @override
  String get usernamePhoneEmail => 'Username/Phone/Email';

  @override
  String get customContactLists => 'Custom Contact lists';

  @override
  String get listNameAlreadyExists => 'List name already exists';

  @override
  String get addContacts => 'Add Contacts';

  @override
  String get contactsAddedSuccessfully => 'Contacts added successfully';

  @override
  String get failedToAddContacts => 'Failed to add contacts';

  @override
  String get contactListSavedSuccessfully => 'Contact list saved successfully';

  @override
  String get failedToSaveContactList => 'Failed to save contact list';

  @override
  String get pleaseSelectAtLeastOneContact =>
      'Please select at least one contact';

  @override
  String get pleaseEnterAValidListName => 'Please enter a valid list name';

  @override
  String get searchForContacts => 'Search for contacts';

  @override
  String get allContactsAreAlreadyInThisList =>
      'All contacts are already in this list';

  @override
  String get emailUsernamePhone => 'Email/Username/Phone';

  @override
  String get createCustomList => 'Create Custom List';

  @override
  String get addContactsToChat => 'Add contacts to chat';

  @override
  String get nameUsernamePhone => 'Name/Username/Phone';

  @override
  String get manageContacts => 'Manage Contacts';

  @override
  String get unblock => 'Unblock';

  @override
  String get errorLoadingBlockedContacts => 'Error loading blocked contacts';

  @override
  String get unblockedSuccessfully => 'Unblocked successfully';

  @override
  String get youDonTHaveAnyBlockedContacts =>
      'You don’t have any Blocked contacts';

  @override
  String get blockedContacts => 'Blocked Contacts';

  @override
  String get retry => 'Retry';

  @override
  String get failedToLoadVideo => 'Failed to load video';

  @override
  String get errorLoadingVideo => 'Error loading video';

  @override
  String get open => 'Open';

  @override
  String get closed => 'Closed';

  @override
  String get ticket => 'Ticket ';

  @override
  String get noTutorialsAvailable => 'No tutorials available';

  @override
  String get noTutorialsMatchYourSearch => 'No tutorials match your search';

  @override
  String get search => 'Search';

  @override
  String get tutorials => 'Tutorials';

  @override
  String get unsupportedTutorialType => 'Unsupported tutorial type';

  @override
  String get thisTutorialHasNoContentAvailable =>
      'This tutorial has no content available';

  @override
  String get failedToLoadTutorials => 'Failed to load tutorials';

  @override
  String get failedToLoad => 'Failed to load';

  @override
  String get noRequestsYet => 'No requests yet';

  @override
  String get requestList => 'Request List';

  @override
  String get submitting => 'Submitting...';

  @override
  String get submitATicket => 'Submit a ticket';

  @override
  String get attachment => 'Attachment';

  @override
  String get maximum1000Characters => 'Maximum 1000 characters';

  @override
  String get minimum30Characters => 'Minimum 30 characters';

  @override
  String get messageIsRequired => 'Message is required';

  @override
  String get maximum100Characters => 'Maximum 100 characters';

  @override
  String get minimum10Characters => 'Minimum 10 characters';

  @override
  String get subjectIsRequired => 'Subject is required';

  @override
  String get subject => 'Subject';

  @override
  String get subCategory => 'Sub-category';

  @override
  String get category => 'Category';

  @override
  String get submitANewRequest => 'Submit a new Request';

  @override
  String get supportRequest => 'Support Request';

  @override
  String get failedToSubmit => 'Failed to submit';

  @override
  String get ticketSubmitted => 'Ticket submitted';

  @override
  String get failedToUpload => 'Failed to upload';

  @override
  String get messageMustBeAtLeast30Characters =>
      'Message must be at least 30 characters';

  @override
  String get subjectMustBeAtLeast10Characters =>
      'Subject must be at least 10 characters';

  @override
  String get subjectAndMessageAreRequired => 'Subject and message are required';

  @override
  String get pleaseSelectCategoryAndSubCategory =>
      'Please select category and sub-category';

  @override
  String get noAttachments => 'No attachments';

  @override
  String get addAttachment => 'Add attachment';

  @override
  String get uploadComplete => 'Upload complete';

  @override
  String get attachments => 'Attachments';

  @override
  String get updated => ' (Updated)';

  @override
  String get created => 'Created';

  @override
  String get status => 'Status';

  @override
  String get requestNotFound => 'Request not found';

  @override
  String get noFaqsFound => 'No FAQs found';

  @override
  String get frequentlyAskedQuestions => 'Frequently Asked Questions';

  @override
  String get faqs => 'FAQs';

  @override
  String get errorUpdatingRealTimeStatus => 'Error updating real-time status';

  @override
  String get logout => 'Logout';

  @override
  String get inviteEarnPoints => 'Invite & Earn Points';

  @override
  String get storage => 'Storage';

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get languageDescription =>
      'Choose your preferred language for the app interface';

  @override
  String get languageChangedTo => 'Language changed to';

  @override
  String get multiFactorAuthentication => 'Multi Factor Authentication';

  @override
  String get security => 'Security';

  @override
  String get chats => 'Chats';

  @override
  String get settings => 'Settings';

  @override
  String get paymentMethods => 'Payment Methods';

  @override
  String get withdrawalMethods => 'Withdrawal Methods';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get activeContacts => 'Active Contacts';

  @override
  String get addContact => 'Add Contact';

  @override
  String get starredMessages => 'Starred Messages';

  @override
  String get subscriptionManagement => 'Subscription Management';

  @override
  String get unknown => 'Unknown';

  @override
  String get unknownGroup => 'Unknown Group';

  @override
  String get groupChatNotFoundLocally => 'Group chat not found locally';

  @override
  String get newL => 'New';

  @override
  String get hey => 'Hey!';

  @override
  String get ninetyNine => '99+';

  @override
  String get startChattingFrequentInteractions =>
      'Start chatting. Frequent interactions';

  @override
  String get willBeShownHere => 'will be shown here.';

  @override
  String get searchError => 'Search error';

  @override
  String get groupMessages => 'Group Messages';

  @override
  String get messages => 'Messages';

  @override
  String get groups => 'Groups';

  @override
  String get noResults => 'No results';

  @override
  String get searchContactsGroups => 'Search contacts, groups';

  @override
  String get rewards => 'Rewards';

  @override
  String get yourPoints => 'Your Points: ';

  @override
  String get viewContests => 'View contests';

  @override
  String get contests => 'Contests';

  @override
  String get joinOrCreateGroups => 'Join or create groups';

  @override
  String get startAChat => 'Start a chat';

  @override
  String get frequentInteractions => 'Frequent Interactions';

  @override
  String get viewAllUsage => 'View All Usage';

  @override
  String get usage => 'Usage';

  @override
  String get chatGroupsContacts => 'Chat, Groups, Contacts';

  @override
  String get winningPrice => 'Winning Price:';

  @override
  String get winnerName => 'Winner Name:';

  @override
  String get resultPending => 'Result Pending';

  @override
  String get noResult => 'No Result';

  @override
  String get viewResult => 'View Result';

  @override
  String get endDate => 'End date:';

  @override
  String get startDate => 'Start date:';

  @override
  String get pleaseWaiteYourAccountIsNotApprovedYet =>
      'Please waite your account is not approved yet';

  @override
  String get youHaveBeenBannedPleaseContactCustomerSupport =>
      'You have been banned please contact customer support';

  @override
  String get join => 'Join';

  @override
  String get prizePool => 'Prize Pool:';

  @override
  String get numberOfParticipant => 'Number of Participant:';

  @override
  String get registrationEnd => 'Registration end:';

  @override
  String get registrationStartTime => 'Starts at:';

  @override
  String get entryPrice => 'Entry Price:';

  @override
  String get winningPrize => 'Winning Prize:';

  @override
  String get totalWinner => 'Total Winner:';

  @override
  String get totalParticipants => 'Total Participants:';

  @override
  String get winingPrize => 'Wining Prize:';

  @override
  String get disclaimerByParticipatingInContestYouAgreeToTermsOfServiceUseAndPrivacyPolicy =>
      'Disclaimer: “By participating in contest you agree to terms of service, use and privacy policy”';

  @override
  String get youDonTHaveEnoughPoints => 'You don\'t have enough points';

  @override
  String get enterNow => 'Enter Now ';

  @override
  String get numberOfEntries => 'Number Of Entries:';

  @override
  String get availablePoints => 'Available Points';

  @override
  String get updateContestProfile => 'Update Contest Profile';

  @override
  String get pleaseVerifyYourEmail => 'Please verify your email';

  @override
  String get pleaseSelectProfileImage => 'Please select profile image';

  @override
  String get saveProfile => 'Save Profile';

  @override
  String get updatePhoto => 'Update Photo';

  @override
  String get uploadPhoto => 'Upload Photo';

  @override
  String get contestProfile => 'Contest Profile';

  @override
  String get noContestFound => 'No contest found';

  @override
  String get noPreviousResultsFound => 'No previous results found';

  @override
  String get previousResults => 'Previous Results';

  @override
  String get contest => 'Contest';

  @override
  String get searchContest => 'Search contest';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get rankings => 'Rankings';

  @override
  String get upcomingEvents => 'Upcoming Events';

  @override
  String get group => 'GROUP';

  @override
  String get from => 'From: ';

  @override
  String get failedToSaveFilterOrder => 'Failed to save filter order';

  @override
  String get allow => 'Allow';

  @override
  String get cameraAccess => 'Camera Access';

  @override
  String get chattickNeedsCameraAccessToTakePhotosAndVideosForSharingWithYourContactsAndMakingVideoCalls =>
      'Chattick needs camera access to take photos and videos for sharing with your contacts and making video calls.';

  @override
  String get microphoneAccess => 'Microphone Access';

  @override
  String get chattickNeedsMicrophoneAccessToRecordVoiceMessagesAndMakeVoiceVideoCallsWithYourContacts =>
      'Chattick needs microphone access to record voice messages and make voice/video calls with your contacts.';

  @override
  String get notificationAccess => 'Notification Access';

  @override
  String get chattickNeedsNotificationAccessToAlertYouAboutIncomingCallsAndMessagesWhenTheAppIsNotActive =>
      'Chattick needs notification access to alert you about incoming calls and messages when the app is not active.';

  @override
  String get thisFeatureRequiresCameraAccessToTakePhotosAndVideos =>
      'This feature requires camera access to take photos and videos.';

  @override
  String get thisFeatureRequiresMicrophoneAccessToRecordAudio =>
      'This feature requires microphone access to record audio.';

  @override
  String get thisFeatureRequiresNotificationAccessToAlertYou =>
      'This feature requires notification access to alert you.';

  @override
  String get permissionRequired => 'Permission Required';

  @override
  String get thisFeatureRequiresAdditionalPermissionsToWorkProperly =>
      'This feature requires additional permissions to work properly.';

  @override
  String get callError => 'Call Error';

  @override
  String get pleaseTryAgainLater => 'Please try again later';

  @override
  String get noNotificationsYet => 'No notifications yet';

  @override
  String get youWillSeeNotificationsHereWhenYouReceiveThem =>
      'You will see notifications here when you receive them';

  @override
  String get home => 'Home';

  @override
  String get calls => 'Calls';

  @override
  String get account => 'Account';

  @override
  String get totalMinutes => 'TOTAL MINUTES';

  @override
  String get welcomeToChattick => 'Welcome to ChatTick';

  @override
  String get privateSecureAdFreeNstayConnectedWithPeaceOfMindNoDataSellingNoAdsJustSecureMessaging =>
      'Private. Secure. Ad-Free.\nStay connected with peace of mind—no data selling, no ads, just secure messaging.';

  @override
  String get login => 'Login';

  @override
  String get signUp => 'Sign Up';

  @override
  String get seePlans => 'See Plans';

  @override
  String get startChattingWithConfidence => 'Start chatting with confidence!';

  @override
  String get fillTheFollowingDetailsToLogin =>
      'Fill the following details to login';

  @override
  String get rememberMe => 'Remember Me';

  @override
  String get forgotPassword => 'Forgot Password';

  @override
  String get orLoginWith => 'Or Login With';

  @override
  String get donTHaveAnAccount => 'Don’t have an account? ';

  @override
  String get registerNow => 'Register Now';

  @override
  String get touchFingerprint => 'Touch Fingerprint';

  @override
  String get renewSubscription => 'Renew Subscription';

  @override
  String get youNeedToRenewYourPaymentsToContinueUsingTheApp =>
      'You need to renew your payments to continue using the app.';

  @override
  String get subscribe => 'Subscribe';

  @override
  String get pleaseEnterYourEmailAddressPhoneUsernameToResetYourPassword =>
      'Please enter your email address/phone/username to reset your password.';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get passwordUpdatedSuccessfully => 'Password updated successfully';

  @override
  String get failedToVerifyOtp => 'Failed to verify OTP';

  @override
  String get pleaseEnterAValidPhoneNumber =>
      'Please enter a valid phone number';

  @override
  String get thisPhoneNumberIsNotAssociatedWithYourAccount =>
      'This phone number is not associated with your account.';

  @override
  String get sessionExpiredPleaseStartThePasswordResetProcessAgain =>
      'Session expired. Please start the password reset process again.';

  @override
  String get otpSentSuccessfully => 'OTP sent successfully';

  @override
  String get beforeRequestingANewOtp => 'before requesting a new OTP';

  @override
  String get updatePassword => 'Update Password';

  @override
  String get verifyNumber => 'Verify Number';

  @override
  String get yourEmailAddressIsNotVerifiedPleaseEnterYourRegisteredPhoneNumberToVerifyYourAccountAndResetYourPassword =>
      'Your email address is not verified. Please enter your registered phone number to verify your account and reset your password.';

  @override
  String get enterThePhoneNumberEndingWith =>
      'Enter the phone number ending with **** ';

  @override
  String get searchCountry => 'Search country';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get enterVerificationCode => 'Enter Verification Code';

  @override
  String get weSentAOneTimeCodeToYourRegisteredNumber =>
      'We sent a one-time code to your registered number.';

  @override
  String get changeNumber => 'Change Number?';

  @override
  String get youCanRequestANewOtp => 'You can request a new OTP';

  @override
  String get requestNewOtp => 'Request New OTP';

  @override
  String get passwordDoesNotMatch => 'Password does not match';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get enableTwoFactorAuthentication =>
      'Enable Two-Factor Authentication';

  @override
  String get twoFactorAuthenticationAddsAnExtraLayerOfSecurityToYourAccount =>
      'Two-factor authentication adds an extra layer of security to your account.';

  @override
  String get yourEmailMustBeVerifiedToEnableMfa =>
      'Your email must be verified to enable MFA.';

  @override
  String get enable => 'Enable';

  @override
  String get disableTwoFactorAuthentication =>
      'Disable Two-Factor Authentication';

  @override
  String get areYouSureYouWantToDisableTwoFactorAuthentication =>
      'Are you sure you want to disable two-factor authentication?';

  @override
  String get thisWillMakeYourAccountLessSecure =>
      'This will make your account less secure.';

  @override
  String get disable => 'Disable';

  @override
  String get enterThe6DigitCodeSentToYourPhone =>
      'Enter the 6-digit code sent to your phone.';

  @override
  String get smsCode => 'SMS Code';

  @override
  String get verify => 'Verify';

  @override
  String get twoFactorAuthenticationEnabledSuccessfully =>
      'Two-factor authentication enabled successfully';

  @override
  String get reAuthenticateToDisableMfa => 'Re-authenticate to Disable MFA';

  @override
  String get forSecurityPleaseEnterYourPasswordToDisableTwoFactorAuthentication =>
      'For security, please enter your password to disable two-factor authentication.';

  @override
  String get twoFactorAuthenticationDisabledSuccessfully =>
      'Two-factor authentication disabled successfully';

  @override
  String get mfaVerificationFailed => 'MFA verification failed';

  @override
  String get enterSmsCode => 'Enter SMS Code';

  @override
  String get aVerificationCodeWasSentToYourPhoneEndingIn =>
      'A verification code was sent to your phone ending in ';

  @override
  String get enterTheCodeToContinue => 'Enter the code to continue.';

  @override
  String get errorCompletingMfaReauthSecondFactorRequiredToDisableMfa =>
      'Error completing MFA reauth: Second factor required to disable MFA.';

  @override
  String get failedToVerifyCode => 'Failed to verify code';

  @override
  String get refreshMfaStatus => 'Refresh MFA Status';

  @override
  String get checkingMfaStatus => 'Checking MFA status...';

  @override
  String get yourAccountIsProtectedWithSmsVerification =>
      'Your account is protected with SMS verification.';

  @override
  String get emailVerificationRequired => 'Email Verification Required';

  @override
  String get youMustVerifyYourEmailAddressBeforeEnablingTwoFactorAuthentication =>
      'You must verify your email address before enabling two-factor authentication.';

  @override
  String get aboutTwoFactorAuthentication => 'About Two-Factor Authentication';

  @override
  String get enhancedSecurity => 'Enhanced Security';

  @override
  String get addsAnExtraLayerOfProtectionToYourAccountBeyondJustYourPassword =>
      'Adds an extra layer of protection to your account beyond just your password.';

  @override
  String get smsVerification => 'SMS Verification';

  @override
  String get receiveVerificationCodesViaSmsToYourRegisteredPhoneNumber =>
      'Receive verification codes via SMS to your registered phone number.';

  @override
  String get secureLogin => 'Secure Login';

  @override
  String get requiredForLoginAfterEnteringYourPasswordCorrectly =>
      'Required for login after entering your password correctly.';

  @override
  String get twoFactorAuthenticationSignificantlyImprovesYourAccountSecurity =>
      'Two-factor authentication significantly improves your account security.';

  @override
  String get verifyYourIdentity => 'Verify Your Identity';

  @override
  String get weSentAVerificationCodeToYourRegisteredPhoneNumberEndingWith =>
      'We sent a verification code to your registered phone number ending with';

  @override
  String get sendingVerificationCode => 'Sending verification code...';

  @override
  String get thisExtraSecurityStepHelpsProtectYourAccountFromUnauthorizedAccess =>
      'This extra security step helps protect your account from unauthorized access.';

  @override
  String get profileSetup => 'Profile Setup';

  @override
  String get phone => 'Phone';

  @override
  String get profileCreatedSuccessfully => 'Profile Created Successfully!';

  @override
  String get usernameAlreadyTaken => 'Username already taken';

  @override
  String get phoneNumberAlreadyRegistered => 'Phone number already registered';

  @override
  String get verificationCodeSentToYourNumber =>
      'Verification code sent to your number';

  @override
  String get failedToSendOtp => 'Failed to send OTP';

  @override
  String get createAccount => 'Create Account';

  @override
  String get usernameIsRequired => 'Username is required';

  @override
  String get usernameMustBeAtLeast4Characters =>
      'Username must be at least 4 characters';

  @override
  String get pleaseAcceptTheTermsAndConditions =>
      'Please accept the terms and conditions';

  @override
  String get yourAccountIsCreatedSelectAPlanToSubscribeAndSetupProfile =>
      'Your Account is created. Select a plan to subscribe and Setup Profile';

  @override
  String get selectedPlan => 'Selected Plan';

  @override
  String get changePlan => 'Change Plan';

  @override
  String get manageAccount => 'Manage Account';

  @override
  String get noUserDataAvailable => 'No user data available.';

  @override
  String get subscriptionDetails => 'Subscription Details';

  @override
  String get activePlan => 'Active Plan';

  @override
  String get freePlan => 'Free Plan';

  @override
  String get expiryIn => 'Expiry On:';

  @override
  String get activatedOn => 'Activated On:';

  @override
  String get managePlans => 'Manage Plans';

  @override
  String get clearCallLog => 'Clear call log';

  @override
  String get areYouSureYouWantToClearAllCallLogsThisActionCannotBeUndone =>
      'Are you sure you want to clear all call logs? This action cannot be undone.';

  @override
  String get clear => 'Clear';

  @override
  String get callLogsClearedSuccessfully => 'Call logs cleared successfully';

  @override
  String get clearAllLogs => 'Clear all logs';

  @override
  String get recentLog => 'Recent Log';

  @override
  String get noHistoryFound => 'No History Found';

  @override
  String get cannotStartCallGroupNotFound =>
      'Cannot start call: Group not found';

  @override
  String get failedToLoadCallLogs => 'Failed to load call logs';

  @override
  String get videoOff => 'Video Off';

  @override
  String get youVideoOff => 'You (Video Off)';

  @override
  String get calling => 'Calling...';

  @override
  String get incomingGroupCall => 'Incoming group call';

  @override
  String get ringing => 'Ringing...';

  @override
  String get callEnded => 'Call ended';

  @override
  String get connecting => 'Connecting...';

  @override
  String get participants => 'participants';

  @override
  String get incomingCall => 'Incoming call...';

  @override
  String get voiceCall => 'Voice Call';

  @override
  String get errorAnsweringCall => 'Error answering call';

  @override
  String get incomingGroupVideoCall => 'Incoming group video call';

  @override
  String get and => 'and';

  @override
  String get others => 'others';

  @override
  String get errorJoiningCall => 'Error joining call';

  @override
  String get waitingFor => 'Waiting for';

  @override
  String get participant => 'Participant';

  @override
  String get incomingVideoCall => 'Incoming video call...';

  @override
  String get callDeclined => 'Call Declined';

  @override
  String get callFailed => 'Call Failed';

  @override
  String get hasBeenInvitedToTheCall => 'has been invited to the call';

  @override
  String get failedToAddParticipant => 'Failed to add participant';

  @override
  String get addParticipant => 'Add Participant';

  @override
  String get searchContacts => 'Search contacts...';

  @override
  String get connected => 'Connected';

  @override
  String get missedCall => 'Missed call';

  @override
  String get messagesClearedOnOffScreen => 'Messages cleared on off screen';

  @override
  String get userNoAvailableForChat => 'User no available for chat';

  @override
  String get setNickname => 'Set nickname';

  @override
  String get video => 'Video';

  @override
  String get pinnedMessages => 'Pinned Messages';

  @override
  String get viewAllPinnedMessages => 'View all pinned messages';

  @override
  String get contactRequestMustBeAcceptedBeforeSendingGifts =>
      'Contact request must be accepted before sending gifts';

  @override
  String get sendAGift => 'Send a Gift';

  @override
  String get unavailable => 'Unavailable ';

  @override
  String get errorLoadingData => 'Error loading data';

  @override
  String get customNickname => 'Custom Nickname';

  @override
  String get enterNickname => 'Enter nickname';

  @override
  String get shareSettings => 'Share Settings';

  @override
  String get allSettings => 'All Settings';

  @override
  String get sharedSettingsWillBeAvailableAfterContactRequestAcceptance =>
      'Shared settings will be available after contact request acceptance';

  @override
  String get coverMessages => 'Cover Messages';

  @override
  String get chatSettings => 'Chat Settings';

  @override
  String get deleteUnseenMessages => 'Delete Unseen Messages';

  @override
  String get lockChat => 'Lock Chat';

  @override
  String get sharedGifts => 'Shared Gifts';

  @override
  String get delete => 'Delete';

  @override
  String get pointsEarnedTillNow => 'Points Earned Till Now';

  @override
  String get contactRequestMustBeAcceptedBeforeChangingSharedSettings =>
      'Contact request must be accepted before changing shared settings';

  @override
  String get settingsChangeRequestSentToContact =>
      'Settings change request sent to contact';

  @override
  String get noChangesDetected => 'No changes detected';

  @override
  String get failedToSendSettingsChangeRequest =>
      'Failed to send settings change request';

  @override
  String get requestSharedSettings => 'Request Shared Settings';

  @override
  String get requestChangesToSharedSettings =>
      'Request changes to shared settings';

  @override
  String get messageCleanup => 'Message Cleanup';

  @override
  String get wipeMessagesAfter => 'Wipe messages after';

  @override
  String get allowTakingScreenshotsOfThisChat =>
      'Allow taking screenshots of this chat';

  @override
  String get allowCopyingMessagesFromThisChat =>
      'Allow copying messages from this chat';

  @override
  String get allowForwardingMessagesFromThisChat =>
      'Allow forwarding messages from this chat';

  @override
  String get allowSharingMessagesFromThisChat =>
      'Allow sharing messages from this chat';

  @override
  String get allowExportingMessagesFromThisChat =>
      'Allow exporting messages from this chat';

  @override
  String get showMessageDeliveryStatus => 'Show message delivery status';

  @override
  String get mediaContent => 'Media & Content';

  @override
  String get allowSavingMediaFromThisChatToGallery =>
      'Allow saving media from this chat to gallery';

  @override
  String get allowCoveringSensitiveMessages =>
      'Allow covering sensitive messages';

  @override
  String get automaticallyClearMessagesWhenAppGoesToBackground =>
      'Automatically clear messages when app goes to background';

  @override
  String get sendingRequest => 'Sending Request...';

  @override
  String get selectWallpaper => 'Select Wallpaper';

  @override
  String get wallpaperDeletedSuccessfully => 'Wallpaper deleted successfully';

  @override
  String get andReplacedWithNextAvailableWallpaper =>
      ' and replaced with next available wallpaper';

  @override
  String get andRevertedToDefault => ' and reverted to default';

  @override
  String get failedToDeleteWallpaper => 'Failed to delete wallpaper';

  @override
  String get viewProfile => 'View Profile';

  @override
  String get sendRequestAgain => 'Send request again';

  @override
  String get waitUntil => 'Wait Until ';

  @override
  String get acceptsYourRequest => 'Accepts Your Request';

  @override
  String get userIsNotAvailable => 'User is not available';

  @override
  String get wantsToSendYouAMessageWouldYouLikeTo =>
      'Wants to send you a message. would you like to?';

  @override
  String get requestHasBeenSentAgain => 'Request has been sent again';

  @override
  String get failedToSendRequestAgain => 'Failed to send request again';

  @override
  String get hasRejectedYourRequestToSendAMessage =>
      'has rejected your request to send a message.';

  @override
  String get youVeBeenInvitedToJoinThisGroupWouldYouLikeToJoin =>
      'You\'ve been invited to join this group. Would you like to join?';

  @override
  String get groupIsMuted => 'Group is Muted';

  @override
  String get youLeftThisGroup => 'You left this group';

  @override
  String get noGiftsAvailable => 'No gifts available.';

  @override
  String get failedToSendGift => 'Failed to send gift';

  @override
  String get giftHasBeenSent => 'Gift has been sent';

  @override
  String get noMedia => 'No Media';

  @override
  String get photosVideosAndAudioWillAppearHere =>
      'Photos, videos and audio will appear here';

  @override
  String get noGifts => 'No Gifts';

  @override
  String get giftsSharedInThisChatWillAppearHere =>
      'Gifts shared in this chat will appear here';

  @override
  String get noDocuments => 'No Documents';

  @override
  String get documentsSharedInThisChatWillAppearHere =>
      'Documents shared in this chat will appear here';

  @override
  String get document => 'Document';

  @override
  String get noLinks => 'No Links';

  @override
  String get linksSharedInThisChatWillAppearHere =>
      'Links shared in this chat will appear here';

  @override
  String get messageInfo => 'Message info';

  @override
  String get deliveryStatus => 'Delivery Status';

  @override
  String get sent => 'Sent';

  @override
  String get delivered => 'Delivered';

  @override
  String get read => 'Read';

  @override
  String get failed => 'Failed';

  @override
  String get groupDeliveryStatus => 'Group Delivery Status';

  @override
  String get readBy => 'Read by';

  @override
  String get deliveredTo => 'Delivered to';

  @override
  String get sentTo => 'Sent to';

  @override
  String get time => 'Time';

  @override
  String get basicGroupStatus => 'Basic Group Status';

  @override
  String get overallStatus => 'Overall Status';

  @override
  String get memberStatuses => 'Member Statuses:';

  @override
  String get photo => 'Photo';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get messageUnpinned => 'Message unpinned';

  @override
  String get errorUnpinningMessage => 'Error unpinning message';

  @override
  String get unpinMessage => 'Unpin Message';

  @override
  String get areYouSureYouWantToUnpinThisMessage =>
      'Are you sure you want to unpin this message?';

  @override
  String get unpin => 'Unpin';

  @override
  String get unpinAllMessages => 'Unpin All Messages';

  @override
  String get areYouSureYouWantToUnpinAllMessages =>
      'Are you sure you want to unpin all messages?';

  @override
  String get unpinAll => 'Unpin All';

  @override
  String get errorLoadingPinnedMessages => 'Error loading pinned messages';

  @override
  String get noPinnedMessages => 'No Pinned Messages';

  @override
  String get longPressOnAMessageAndSelectPinToPinItHere =>
      'Long press on a message and select \"Pin\" to pin it here';

  @override
  String get pinned => 'Pinned';

  @override
  String get allMessagesUnpinned => 'All messages unpinned';

  @override
  String get errorUnpinningMessages => 'Error unpinning messages';

  @override
  String get messageUnstarred => 'Message unstarred';

  @override
  String get errorUnstarringMessage => 'Error unstarring message';

  @override
  String get unstarMessage => 'Unstar Message';

  @override
  String get areYouSureYouWantToUnstarThisMessage =>
      'Are you sure you want to unstar this message?';

  @override
  String get unstar => 'Unstar';

  @override
  String get unstarAll => 'Unstar All';

  @override
  String get errorLoadingStarredMessages => 'Error loading starred messages';

  @override
  String get noStarredMessages => 'No Starred Messages';

  @override
  String get longPressOnAMessageAndSelectStarToSaveItHere =>
      'Long press on a message and select \"Star\" to save it here';

  @override
  String get starred => 'Starred';

  @override
  String get groupChat => 'Group Chat';

  @override
  String get unstarAllMessages => 'Unstar All Messages';

  @override
  String get areYouSureYouWantToUnstarAllMessagesThisActionCannotBeUndone =>
      'Are you sure you want to unstar all messages? This action cannot be undone.';

  @override
  String get allMessagesUnstarred => 'All messages unstarred';

  @override
  String get errorUnstarringMessages => 'Error unstarring messages';

  @override
  String get doNotDisturb => 'Do not disturb';

  @override
  String get lastSeen => 'Last seen';

  @override
  String get typeHere => 'Type here...';

  @override
  String get sendGift => 'Send Gift';

  @override
  String get pleaseLongPressToRecordVoiceNote =>
      'Please long press to record voice note';

  @override
  String get wipeMessagesRequestSent => 'Wipe messages request sent';

  @override
  String get failedToLoadContactsAndGroups =>
      'Failed to load contacts and groups';

  @override
  String get contactNotFound => 'Contact not found';

  @override
  String get groupNotFound => 'Group not found';

  @override
  String get failedToForwardMessage => 'Failed to forward message';

  @override
  String get messageForwarded => 'Message forwarded';

  @override
  String get forwardTo => 'Forward to';

  @override
  String get searchContactsAndGroups => 'Search contacts and groups';

  @override
  String get noContactsOrGroupsFound => 'No contacts or groups found';

  @override
  String get noResultsFound => 'No results found';

  @override
  String get changedFollowingSettings => 'changed following settings';

  @override
  String get gift => 'Gift';

  @override
  String get messagePinned => 'Message pinned';

  @override
  String get messageStarred => 'Message starred';

  @override
  String get copy => 'Copy';

  @override
  String get pin => 'Pin';

  @override
  String get reply => 'Reply';

  @override
  String get forward => 'Forward';

  @override
  String get star => 'Star';

  @override
  String get deleteForMe => 'Delete for me';

  @override
  String get messageCopied => 'Message copied';

  @override
  String get deleteMessage => 'Delete Message';

  @override
  String get thisMessageWillBeDeletedFromYourChatOnly =>
      'This message will be deleted from your chat only.';

  @override
  String get messageDeleted => 'Message deleted';

  @override
  String get failedToDeleteMessage => 'Failed to delete message';

  @override
  String get deliveryStatusIsDisabledForThisChat =>
      'Delivery status is disabled for this chat';

  @override
  String get youDontHavePermissionToPinMessages =>
      'You dont have permission to pin messages';

  @override
  String get removeThisMessageFromYourChatOnly =>
      'Remove this message from your chat only';

  @override
  String get deleteForEveryone => 'Delete for everyone?';

  @override
  String get removeThisMessageForAllGroupMembers =>
      'Remove this message for all group members';

  @override
  String get removeThisMessageForBothYouAndRecipient =>
      'Remove this message for both you and recipient';

  @override
  String get thisMessageWillBeDeletedForAllGroupMembersThisActionCannotBeUndone =>
      'This message will be deleted for all group members. This action cannot be undone.';

  @override
  String get messageDeletedForEveryone => 'Message deleted for everyone';

  @override
  String get failedToDeleteMessageForEveryone =>
      'Failed to delete message for everyone';

  @override
  String get thisMessageWillBeDeletedForBothYouAndTheRecipientThisActionCannotBeUndone =>
      'This message will be deleted for both you and the recipient. This action cannot be undone.';

  @override
  String get contactInformationNotAvailable =>
      'Contact information not available';

  @override
  String get reactions => 'Reactions';

  @override
  String get choosePhotos => 'Choose Photos';

  @override
  String get cameraPermissionIsRequiredToTakePhotosInIos =>
      'Camera permission is required to take photos in iOS';

  @override
  String get cameraPermissionIsRequiredToTakePhotos =>
      'Camera permission is required to take photos';

  @override
  String get chooseVideo => 'Choose Video';

  @override
  String get recordVideo => 'Record Video';

  @override
  String get cameraPermissionIsRequiredToRecordVideos =>
      'Camera permission is required to record videos';

  @override
  String get searchChatsMessages => 'Search chats & messages';

  @override
  String get typeToSearchChatsOrMessages => 'Type to search chats or messages';

  @override
  String get noChatsFound => 'No chats found';

  @override
  String get errorLoadingConversations => 'Error loading conversations';

  @override
  String get createNewFilter => 'Create New Filter';

  @override
  String get customFilter => 'Custom Filter';

  @override
  String get createAFilterWithSpecificChats =>
      'Create a filter with specific chats';

  @override
  String get fromContactList => 'From Contact List';

  @override
  String get createFilterFromExistingContactList =>
      'Create filter from existing contact list';

  @override
  String get reorderFilters => 'Reorder Filters';

  @override
  String get changeTheOrderOfYourCustomFilters =>
      'Change the order of your custom filters';

  @override
  String get editFilter => 'Edit Filter';

  @override
  String get deleteFilter => 'Delete Filter';

  @override
  String get areYouSureYouWantToDelete => 'Are you sure you want to delete?';

  @override
  String get selectPlan => 'Select Plan';

  @override
  String get referralProgram => 'Referral Program';

  @override
  String get referralCodeCopied => 'Referral code copied!';

  @override
  String get youCanAttachUpTo => 'You can attach up to';

  @override
  String get saveOrder => 'Save Order';

  @override
  String get errorNavigatingToChat => 'Error navigating to chat';

  @override
  String get filterOrderSavedSuccessfully => 'Filter order saved successfully';

  @override
  String get noConversationsFound => 'No conversations found';

  @override
  String get pleaseLogIn => 'Please log in';

  @override
  String get visibilitySettingsUpdatedSuccessfully =>
      'Visibility settings updated successfully';

  @override
  String get setDifferentVisibilityStatusForEachContactList =>
      'Set different visibility status for each contact list';

  @override
  String get noteContactsNotInAnyCustomListWillSeeTheMyContactsStatus =>
      'Note: Contacts not in any custom list will see the \"My Contacts\" status';

  @override
  String get saveSettings => 'Save Settings';

  @override
  String get getPointsRewardedWheneverYourFriendsSubscribeRenewSubscription =>
      'Get points rewarded whenever your friends subscribe/renew subscription';

  @override
  String get usePointsForInAppPurchasesContestsParticipationOrWithdrawal =>
      'Use points for in app purchases, contests participation or withdrawal';

  @override
  String get hdidLabel => 'HDID';

  @override
  String get hdidView => 'View';

  @override
  String get hdidNotSet => 'Not set';

  @override
  String get hdidVerifyDialogTitle => 'Verify password';

  @override
  String get hdidVerifyDialogBody => 'Enter your password to reveal HDID';

  @override
  String get hdidPasswordHint => 'Password';

  @override
  String get hdidEnterPasswordValidation => 'Enter password';
}
