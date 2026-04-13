// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get dismiss => 'رد کریں';

  @override
  String get experiencingNetworkIssuesSomeFeaturesMayBeUnavailable =>
      'نیٹ ورک کے مسائل درپیش ہیں۔ کچھ خصوصیات دستیاب نہیں ہو سکتی ہیں۔';

  @override
  String get storageManagement => 'اسٹوریج مینجمنٹ';

  @override
  String get cleanUpTemporaryFilesAndCache => 'عارضی فائلیں اور کیش صاف کریں';

  @override
  String get lastRun => 'آخری بار چلایا گیا:';

  @override
  String get lastCleanup => 'آخری صفائی';

  @override
  String get orphanedFiles => 'یتیم فائلیں';

  @override
  String get filesNotReferencedInDatabase =>
      'ڈیٹا بیس میں حوالہ نہ دی گئی فائلیں';

  @override
  String get networkCacheAndExpiredFiles =>
      'نیٹ ورک کیش اور میعاد ختم شدہ فائلیں';

  @override
  String get expiredCache => 'میعاد ختم شدہ کیش';

  @override
  String get thumbnailsOlderThan30Days => '30 دن سے پرانی تھمب نیلز';

  @override
  String get oldThumbnails => 'پرانے تھمب نیلز';

  @override
  String get filesOlderThan24Hours => '24 گھنٹے سے پرانی فائلیں';

  @override
  String get temporaryFiles => 'عارضی فائلیں';

  @override
  String get cleanupCategories => 'صفائی کی اقسام';

  @override
  String get backgroundTasksMayBeDisabledInDeviceSettingsPleaseEnableBackgroundAppRefreshForAutomaticCleanup =>
      'ڈیوائس سیٹنگز میں بیک گراونڈ ٹاسکس غیر فعال ہو سکتے ہیں۔ خودکار صفائی کے لیے بیک گراونڈ ایپ ریفریش فعال کریں۔';

  @override
  String get enabled => 'فعال';

  @override
  String get disabled => 'غیر فعال';

  @override
  String get backgroundCleanup => 'بیک گراونڈ صفائی';

  @override
  String get automaticDailyCleanupRunsInTheBackgroundToKeepYourStorageOptimized =>
      'اسٹوریج کو بہتر رکھنے کے لیے روزانہ خودکار صفائی بیک گراونڈ میں چلتی ہے۔';

  @override
  String get automaticCleanup => 'خودکار صفائی';

  @override
  String get nothingToClean => 'صاف کرنے کے لیے کچھ نہیں';

  @override
  String get cleanNow => 'اب صاف کریں';

  @override
  String get manuallyCleanUpTemporaryFilesOldThumbnailsExpiredCacheAndOrphanedFiles =>
      'عارضی فائلیں، پرانے تھمب نیلز، میعاد ختم شدہ کیش، اور یتیم فائلیں دستی طور پر صاف کریں۔';

  @override
  String get manualCleanup => 'دستی صفائی';

  @override
  String get loadingStorageInformation =>
      'اسٹوریج کی معلومات لوڈ ہو رہی ہیں...';

  @override
  String get totalCleanable => 'کل قابل صفائی:';

  @override
  String get cacheFiles => 'کیش فائلیں';

  @override
  String get storageOverview => 'اسٹوریج کا خلاصہ';

  @override
  String get justNow => 'ابھی ابھی';

  @override
  String get day => 'دن';

  @override
  String get ago => 'پہلے';

  @override
  String get hour => 'گھنٹہ';

  @override
  String get minute => 'منٹ';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get online => 'آن لائن';

  @override
  String get returnedFromStripe => 'Stripe سے واپس آیا';

  @override
  String get cleanupFailed => 'صفائی ناکام ہوگئی';

  @override
  String get month => '/ماہ';

  @override
  String get startingAt => 'شروع ہو رہا ہے ';

  @override
  String get upgradeAt => 'اپ گریڈ کریں ';

  @override
  String get downgradeAt => 'ڈاؤن گریڈ کریں ';

  @override
  String get currentlyActive => 'اس وقت فعال';

  @override
  String get tierFreemium => 'فریمیئم';

  @override
  String get tierStandard => 'اسٹینڈرڈ';

  @override
  String get tierPremium => 'پریمیم';

  @override
  String get monthlyLabel => 'ماہانہ';

  @override
  String get yearlyLabel => 'سالانہ';

  @override
  String get monthlyPeriod => 'ماہانہ';

  @override
  String get annualPeriod => 'سالانہ';

  @override
  String noProductsAvailableFor(Object title) {
    return '$title کے لیے کوئی مصنوعات دستیاب نہیں';
  }

  @override
  String get stayFlexibleWithAOneMonthCommitment =>
      'ایک ماہ کی رکنیت کے ساتھ لچکدار رہیں';

  @override
  String get daysFreeTrialThen => '7 دن کی مفت آزمائش، اس کے بعد';

  @override
  String get monthlyYouCanCancelAnytime =>
      'ماہانہ۔ آپ کسی بھی وقت منسوخ کر سکتے ہیں۔';

  @override
  String get paymentsWillProcessesAfterThisStep =>
      'ادائیگیاں اس مرحلے کے بعد عمل میں آئیں گی۔';

  @override
  String get confirm => 'تصدیق کریں';

  @override
  String get subscriptionPlan => 'سبسکرپشن پلان';

  @override
  String get unableToLoadPlansPleaseTryAgainLater =>
      'پلان لوڈ نہیں ہو سکے۔ بعد میں دوبارہ کوشش کریں۔';

  @override
  String get paymentComplete => 'ادائیگی مکمل ہو گئی';

  @override
  String get setupProfile => 'پروفائل سیٹ کریں';

  @override
  String get goToHome => 'ہوم پر جائیں';

  @override
  String get failedToSubscribe => 'سبسکرائب کرنے میں ناکامی';

  @override
  String get noSubscriptionTiersAvailable => 'کوئی سبسکرپشن سطح دستیاب نہیں۔';

  @override
  String get comparePlan => 'پلان کا موازنہ کریں';

  @override
  String get loginOrSignupToSubscribeToAnyPlan =>
      'کسی بھی پلان کے لیے لاگ ان یا سائن اپ کریں';

  @override
  String get noActiveSubscriptionFoundToRestore =>
      'کوئی فعال سبسکرپشن بحال کرنے کے لیے نہیں ملی۔';

  @override
  String get restoredPurchases => 'خریداری بحال کر دی گئی';

  @override
  String get restoreFailed => 'بحالی ناکام ہوگئی';

  @override
  String get restore => 'بحال کریں';

  @override
  String get chooseBillingPeriod => 'بلنگ کی مدت منتخب کریں';

  @override
  String get purchaseFailedPleaseTryAgain =>
      'خریداری ناکام ہوگئی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get yearlyPricingPlansSave20 => 'سالانہ قیمت کے پلان - 20٪ بچت 🎉';

  @override
  String get monthlyPricingPlansBestValueWithStandard =>
      'ماہانہ قیمت کے پلان - بہترین ویلیو🔥';

  @override
  String get unlimited => 'لامحدود';

  @override
  String get receiveOnly => 'صرف وصول کریں';

  @override
  String get sendReceiveHighValue => 'بھیجیں اور وصول کریں (زیادہ قیمت)';

  @override
  String get sendReceiveMediumValue => 'بھیجیں اور وصول کریں (درمیانی قیمت)';

  @override
  String get fullCustomization => 'مکمل تخصیص';

  @override
  String get limitedOptions => 'محدود اختیارات';

  @override
  String get notAvailable => 'دستیاب نہیں';

  @override
  String get notSpecified => 'متعین نہیں';

  @override
  String get prioritySupport => 'ترجیحی مدد';

  @override
  String get limitedPrioritySupport => 'محدود ترجیحی مدد';

  @override
  String get standardSupport => 'معیاری مدد';

  @override
  String get yes => 'ہاں';

  @override
  String get no => 'نہیں';

  @override
  String get allContests => 'تمام مقابلے';

  @override
  String get dailyWeekly => 'روزانہ اور ہفتہ وار';

  @override
  String get dailyLowPrizes => 'روزانہ (کم انعامات)';

  @override
  String get noSubscriptionDataAvailableConnectToTheInternetToSync =>
      'کوئی سبسکرپشن ڈیٹا دستیاب نہیں۔ مطابقت کے لیے انٹرنیٹ سے جڑیں۔';

  @override
  String get included => 'شامل';

  @override
  String get endToEndEncryption => 'اینڈ ٹو اینڈ انکرپشن';

  @override
  String get noAdsDataSharing => 'کوئی اشتہارات یا ڈیٹا شیئرنگ نہیں';

  @override
  String get themesStickers => 'تھیمز اور اسٹیکرز';

  @override
  String get groupChats => 'گروپ چیٹس';

  @override
  String get voiceVideoCalls => 'آواز اور ویڈیو کالز';

  @override
  String get cloudBackup => 'کلاؤڈ بیک اپ';

  @override
  String get exclusiveRewards => 'خصوصی انعامات';

  @override
  String get features => 'خصوصیات';

  @override
  String get price => 'قیمت';

  @override
  String get yearlyPrice => 'سالانہ قیمت';

  @override
  String get nA => 'N/A';

  @override
  String get fileUploadNlimit => 'فائل اپ لوڈ\\nحد';

  @override
  String get messagesNmonth => 'پیغامات /\\nماہ';

  @override
  String get callMinutesNmonth => 'کال منٹس /\\nماہ';

  @override
  String get videoMinutesNmonth => 'ویڈیو منٹس /\\nماہ';

  @override
  String get downloadQuota => 'ڈاؤن لوڈ کوٹہ';

  @override
  String get storageNquota => 'اسٹوریج\\nکوٹہ';

  @override
  String get devicesAllowed => 'اجازت یافتہ ڈیوائسز';

  @override
  String get monthlyReferrals => 'ماہانہ ریفرلز';

  @override
  String get contestAccess => 'مقابلے تک رسائی';

  @override
  String get monthlyEarningsCap => 'ماہانہ کمائی کی حد';

  @override
  String get withdrawalPolicy => 'واپسی کی پالیسی';

  @override
  String get giftAccess => 'تحفہ تک رسائی';

  @override
  String get customization => 'تخصیص';

  @override
  String get supportLevel => 'مدد کی سطح';

  @override
  String get earlyAccess => 'ابتدائی رسائی';

  @override
  String get get => 'حاصل کریں';

  @override
  String get buyNow => 'اب خریدیں';

  @override
  String get buyPoints => 'پوائنٹس خریدیں';

  @override
  String get unableToLoadPointsPleaseTryAgainLater =>
      'پوائنٹس لوڈ نہیں ہو سکے۔ بعد میں دوبارہ کوشش کریں۔';

  @override
  String get points => 'پوائنٹس';

  @override
  String get noPointsPackagesAvailable => 'کوئی پوائنٹس پیکیج دستیاب نہیں';

  @override
  String get purchase => 'خریداری';

  @override
  String get tfor => 'کے لیے';

  @override
  String get chatsThatTickYourPrivacyAndSecurityConcerns =>
      'ایسی چیٹس جو آپ کی رازداری اور سیکیورٹی کا خیال رکھتی ہیں';

  @override
  String get purchased => 'خریدی گئی';

  @override
  String get getStarted => 'شروع کریں';

  @override
  String get next => 'اگلا';

  @override
  String get skip => 'چھوڑ دیں';

  @override
  String get notifications => 'اطلاعات';

  @override
  String get markAllAsRead => 'سب کو پڑھا ہوا نشان زد کریں';

  @override
  String get clearAll => 'سب صاف کریں';

  @override
  String get youAreAllSet => 'آپ تیار ہیں';

  @override
  String get errorLoadingNotifications => 'اطلاعات لوڈ کرنے میں خرابی';

  @override
  String get colorScheme => 'رنگ اسکیم';

  @override
  String get darkTheme => 'تاریک تھیم';

  @override
  String get lightTheme => 'روشن تھیم';

  @override
  String get followSystemTheme => 'سسٹم تھیم کی پیروی کریں';

  @override
  String get systemDefault => 'سسٹم ڈیفالٹ';

  @override
  String get themeMode => 'تھیم موڈ';

  @override
  String get themes => 'تھیمز';

  @override
  String get createNewList => '+ نئی فہرست بنائیں';

  @override
  String get contacts => 'رابطے';

  @override
  String get createContactList => 'رابطوں کی فہرست بنائیں';

  @override
  String get listName => 'فہرست کا نام';

  @override
  String get enterListName => 'فہرست کا نام درج کریں';

  @override
  String get youCanAddContactsToThisListLaterFromYourContactsPage =>
      'آپ بعد میں اپنے رابطوں کے صفحے سے اس فہرست میں رابطے شامل کر سکتے ہیں۔';

  @override
  String get create => 'بنائیں';

  @override
  String get pleaseEnterAListName => 'براہ کرم فہرست کا نام درج کریں';

  @override
  String get aListWithThisNameAlreadyExists =>
      'اس نام کی فہرست پہلے سے موجود ہے';

  @override
  String get contactList => 'رابطوں کی فہرست';

  @override
  String get createdSuccessfully => 'کامیابی سے بنائی گئی';

  @override
  String get failedToCreateContactList => 'رابطوں کی فہرست بنانے میں ناکامی';

  @override
  String get chooseWhichContactListsCanSeeYourStatusOthersWillSeeYouAsInvisible =>
      'منتخب کریں کہ کون سی فہرستیں آپ کی حیثیت دیکھ سکتی ہیں۔ دیگر آپ کو پوشیدہ دیکھیں گے۔';

  @override
  String get applyStatus => 'حیثیت لاگو کریں';

  @override
  String get statusUpdatedSuccessfully => 'حیثیت کامیابی سے اپ ڈیٹ کی گئی';

  @override
  String get failedToUpdateStatus => 'حیثیت اپ ڈیٹ کرنے میں ناکامی';

  @override
  String get minutesAgo => 'منٹ پہلے';

  @override
  String get hoursAgo => 'گھنٹے پہلے';

  @override
  String get visibilityStatus => 'نظر آنے کی حیثیت';

  @override
  String get currentStatus => 'موجودہ حیثیت';

  @override
  String get visibleTo => 'دکھائی دے رہا ہے';

  @override
  String get lastUpdated => 'آخری اپ ڈیٹ';

  @override
  String get selectStatus => 'حیثیت منتخب کریں';

  @override
  String get automaticallyUpdatesBasedOnYourActivity =>
      'آپ کی سرگرمی کے مطابق خودکار اپ ڈیٹ ہوتا ہے';

  @override
  String get othersWillSeeYouAsBusy => 'دوسرے آپ کو مصروف دیکھیں گے';

  @override
  String get othersWillSeeYouAsOffline => 'دوسرے آپ کو آف لائن دیکھیں گے';

  @override
  String get createList => 'فہرست بنائیں';

  @override
  String get listA => 'فہرست A';

  @override
  String get myContacts => 'میرے رابطے';

  @override
  String get systemGeneratedVisibility => 'سسٹم سے بنائی گئی نظر';

  @override
  String get yourAutomaticVisibilityBasedOneUse =>
      'آپ کی خودکار نظر استعمال پر مبنی ہے';

  @override
  String get offline => 'آف لائن';

  @override
  String get away => 'غیر حاضر';

  @override
  String get failedToUpdateFontSize => 'فونٹ سائز اپ ڈیٹ کرنے میں ناکامی';

  @override
  String get fontSizeUpdatedForAllChats =>
      'تمام چیٹس کے لیے فونٹ سائز اپ ڈیٹ کر دیا گیا';

  @override
  String get fontSize => 'فونٹ سائز';

  @override
  String get wallpaper => 'وال پیپر';

  @override
  String get failedToUpdateWallpaper => 'وال پیپر اپ ڈیٹ کرنے میں ناکامی';

  @override
  String get wallpaperUpdatedForAllChats =>
      'تمام چیٹس کے لیے وال پیپر اپ ڈیٹ کیا گیا';

  @override
  String get manageChats => 'چیٹس کا نظم کریں';

  @override
  String get friendsOfFriends => 'دوستوں کے دوست';

  @override
  String get allUsers => 'تمام صارفین';

  @override
  String get failedToUpdateSetting => 'ترتیب اپ ڈیٹ کرنے میں ناکامی';

  @override
  String get contactRequestSettingUpdated =>
      'رابطے کی درخواست کی ترتیب اپ ڈیٹ کر دی گئی';

  @override
  String get loading => 'لوڈ ہو رہا ہے...';

  @override
  String get allowContactRequestsFrom => 'رابطے کی درخواستیں اجازت دیں';

  @override
  String get failedToLoadPhoneSetting => 'فون سیٹنگ لوڈ کرنے میں ناکامی';

  @override
  String get failedToUpdatePhoneLookupSetting =>
      'فون تلاش کی ترتیب اپ ڈیٹ کرنے میں ناکامی';

  @override
  String get phoneLookupSettingUpdated => 'فون تلاش کی ترتیب اپ ڈیٹ ہو گئی';

  @override
  String get withPhone => 'فون کے ذریعے';

  @override
  String get failedToLoadEmailSetting => 'ای میل سیٹنگ لوڈ کرنے میں ناکامی';

  @override
  String get failedToUpdateEmailLookupSetting =>
      'ای میل تلاش کی ترتیب اپ ڈیٹ کرنے میں ناکامی';

  @override
  String get emailLookupSettingUpdated => 'ای میل تلاش کی ترتیب اپ ڈیٹ ہو گئی';

  @override
  String get withEmail => 'ای میل کے ذریعے';

  @override
  String get peopleCanFindYouWith =>
      'لوگ آپ کو درج ذیل کے ذریعے تلاش کر سکتے ہیں';

  @override
  String get contactLookupSettings => 'رابطے کی تلاش کی ترتیبات';

  @override
  String get processing => 'پروسیسنگ جاری ہے...';

  @override
  String get logoutAllSessions => 'تمام سیشنز سے لاگ آؤٹ کریں';

  @override
  String get thisActionCannotBeUndoneMakeSureYouHaveAccessToYourLoginCredentialsBeforeProceeding =>
      'یہ عمل واپس نہیں لیا جا سکتا۔ آگے بڑھنے سے پہلے یقینی بنائیں کہ آپ کے پاس لاگ ان تفصیلات تک رسائی ہے۔';

  @override
  String get importantNotice => 'اہم اطلاع';

  @override
  String get theLogoutTakesEffectImmediatelyAcrossAllYourDevices =>
      'لاگ آؤٹ فوراً تمام ڈیوائسز پر مؤثر ہو جائے گا۔';

  @override
  String get immediateEffect => 'فوری اثر';

  @override
  String get reAuthenticationRequired => 'دوبارہ تصدیق درکار ہے';

  @override
  String get youWillNeedToLogInAgainOnAnyDeviceYouWantToUse =>
      'آپ کو ہر اس ڈیوائس پر دوبارہ لاگ ان کرنا ہوگا جسے آپ استعمال کرنا چاہتے ہیں۔';

  @override
  String get allActiveAuthenticationTokensWillBeInvalidatedAndCannotBeUsedAgain =>
      'تمام فعال تصدیقی ٹوکن غیر مؤثر کر دیے جائیں گے اور دوبارہ استعمال نہیں ہو سکیں گے۔';

  @override
  String get sessionSecurity => 'سیشن سیکیورٹی';

  @override
  String get youWillBeSignedOutFromAllDevicesIncludingPhonesTabletsAndComputers =>
      'آپ تمام ڈیوائسز، بشمول فونز، ٹیبلیٹس، اور کمپیوٹرز سے سائن آؤٹ کر دیے جائیں گے۔';

  @override
  String get allDevicesLoggedOut => 'تمام ڈیوائسز سے لاگ آؤٹ کر دیا گیا';

  @override
  String get whatHappensWhenYouLogoutAllSessions =>
      'جب آپ تمام سیشنز سے لاگ آؤٹ کرتے ہیں تو کیا ہوتا ہے';

  @override
  String get localSessionWillBeTerminatedWithEnhancedSecurityMeasures =>
      'مقامی سیشن کو اضافی حفاظتی اقدامات کے ساتھ ختم کر دیا جائے گا۔';

  @override
  String get allSessionsWillBeTerminatedAcrossAllDevicesUsingFirebaseSOfficialSessionManagement =>
      'فائر بیس کے آفیشل سیشن مینجمنٹ کے ذریعے تمام ڈیوائسز پر موجود تمام سیشنز ختم کر دیے جائیں گے۔';

  @override
  String get enhancedLocalSecurity => 'بہتر مقامی سیکیورٹی';

  @override
  String get maximumSecurityAvailable => 'زیادہ سے زیادہ سیکیورٹی دستیاب';

  @override
  String get thisActionWillLogYouOutFromAllDevicesWhereYouReCurrentlySignedInIncludingThisOneAllActiveSessionsWillBeTerminatedImmediately =>
      'یہ عمل آپ کو تمام ڈیوائسز سے لاگ آؤٹ کر دے گا جہاں آپ اس وقت لاگ ان ہیں، بشمول اس ڈیوائس کے۔ تمام فعال سیشنز فوری طور پر ختم کر دیے جائیں گے۔';

  @override
  String get terminateAllActiveSessions => 'تمام فعال سیشنز ختم کریں';

  @override
  String get logoutFromAllDevices => 'تمام ڈیوائسز سے لاگ آؤٹ کریں';

  @override
  String get logoutOfAllSessions => 'تمام سیشنز سے لاگ آؤٹ کریں';

  @override
  String get successfullyLoggedOutWithEnhancedLocalSecurityMeasures =>
      'اضافی حفاظتی اقدامات کے ساتھ کامیابی سے لاگ آؤٹ کر دیا گیا';

  @override
  String get usingEnhancedLocalSecurityMeasuresCloudFunctionNotAvailable =>
      'اضافی حفاظتی اقدامات استعمال کیے جا رہے ہیں (کلاؤڈ فنکشن دستیاب نہیں)';

  @override
  String get successfullyLoggedOutFromAllSessionsAcrossAllDevices =>
      'تمام ڈیوائسز پر موجود تمام سیشنز سے کامیابی سے لاگ آؤٹ کیا گیا';

  @override
  String get logoutAll => 'تمام کو لاگ آؤٹ کریں';

  @override
  String get thisActionCannotBeUndone => 'یہ عمل واپس نہیں لیا جا سکتا';

  @override
  String get thisWillTerminateAllActiveSessionsAcrossAllYourDevicesIncludingThisOneYouWillNeedToLogInAgainOnAllDevices =>
      'یہ آپ کی تمام ڈیوائسز پر موجود فعال سیشنز کو ختم کر دے گا، بشمول اس ڈیوائس کے۔ آپ کو دوبارہ تمام ڈیوائسز پر لاگ ان کرنا ہوگا۔';

  @override
  String get areYouSureYouWantToLogOutFromAllDevices =>
      'کیا آپ واقعی تمام ڈیوائسز سے لاگ آؤٹ کرنا چاہتے ہیں؟';

  @override
  String get logoutFromAllSessions => 'تمام سیشنز سے لاگ آؤٹ کریں';

  @override
  String get youRecentlyLoggedOutFromAllSessions =>
      'آپ نے حال ہی میں تمام سیشنز سے لاگ آؤٹ کیا ہے';

  @override
  String get changePassword => 'پاس ورڈ تبدیل کریں';

  @override
  String get verifyPassword => 'پاس ورڈ کی تصدیق کریں';

  @override
  String get passwordsDoNotMatch => 'پاس ورڈ مطابقت نہیں رکھتے';

  @override
  String get pleaseConfirmYourNewPassword =>
      'براہ کرم اپنا نیا پاس ورڈ تصدیق کریں';

  @override
  String get confirmNewPassword => 'نیا پاس ورڈ تصدیق کریں';

  @override
  String get newPassword => 'نیا پاس ورڈ';

  @override
  String get enterYourNewPassword => 'اپنا نیا پاس ورڈ درج کریں';

  @override
  String get resendCode => 'کوڈ دوبارہ بھیجیں';

  @override
  String get youCanRequestANewCode => 'آپ نیا کوڈ طلب کر سکتے ہیں';

  @override
  String get codeSentTo => 'کوڈ بھیجا گیا:';

  @override
  String get enterTheVerificationCodeSentToYourPhone =>
      'اپنے فون پر بھیجا گیا تصدیقی کوڈ درج کریں';

  @override
  String get twoFactorAuthentication => 'دو مرحلہ جاتی تصدیق';

  @override
  String get currentPasswordIsRequired => 'موجودہ پاس ورڈ ضروری ہے';

  @override
  String get currentPassword => 'موجودہ پاس ورڈ';

  @override
  String get pleaseEnterYourCurrentPasswordToContinue =>
      'براہ کرم جاری رکھنے کے لیے اپنا موجودہ پاس ورڈ درج کریں';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String get yourPasswordHasBeenChangedSuccessfully =>
      'آپ کا پاس ورڈ کامیابی سے تبدیل ہو گیا ہے!';

  @override
  String get success => 'کامیابی';

  @override
  String get unexpectedMfaRequirementPleaseTryAgain =>
      'غیر متوقع MFA تقاضہ۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get pleaseWait => 'براہ کرم انتظار کریں';

  @override
  String get beforeRequestingANewCode => 'نیا کوڈ طلب کرنے سے پہلے';

  @override
  String get mfaVerificationSuccessful => 'MFA تصدیق کامیاب';

  @override
  String get pleaseRequestANewCode => 'براہ کرم نیا کوڈ طلب کریں';

  @override
  String get verificationCodeSentToYourPhone =>
      'تصدیقی کوڈ آپ کے فون پر بھیج دیا گیا ہے';

  @override
  String get done => 'مکمل';

  @override
  String get wohooYourMoneyIsOnTheWay => 'زبردست! آپ کے پیسے راستے میں ہیں';

  @override
  String get withdrawRequested => 'نکالنے کی درخواست کی گئی!';

  @override
  String get insufficientWithdrawablePoints => 'واپسی کے لیے ناکافی پوائنٹس';

  @override
  String get maximumWithdrawalAmountIs => 'زیادہ سے زیادہ رقم نکالنے کی حد ہے';

  @override
  String get perTransaction => 'فی لین دین';

  @override
  String get youNeedAtLeast => 'آپ کو کم از کم درکار ہیں';

  @override
  String get pointsToWithdraw => 'پوائنٹس نکالنے کے لیے';

  @override
  String get minimumWithdrawThresholdIs => 'کم از کم نکالنے کی حد ہے';

  @override
  String get pleaseEnterValidPointsToWithdraw =>
      'براہ کرم نکالنے کے لیے درست پوائنٹس درج کریں';

  @override
  String get withdrawNow => 'ابھی نکالیں';

  @override
  String get remainingEarned => 'باقی (حاصل شدہ):';

  @override
  String get pointsToMoneyRate => 'پوائنٹس سے رقم کا تناسب:';

  @override
  String get youWillReceive => 'آپ کو موصول ہوں گے';

  @override
  String get withdrawPoints => 'پوائنٹس نکالیں:';

  @override
  String get maxFrequency => 'زیادہ سے زیادہ فریکوئنسی:';

  @override
  String get maxPerWithdrawal => 'زیادہ سے زیادہ فی نکالنا:';

  @override
  String get minThreshold => 'کم از کم حد:';

  @override
  String get yourWithdrawalPolicy => 'آپ کی نکالنے کی پالیسی:';

  @override
  String get availableEarned => 'دستیاب (حاصل شدہ):';

  @override
  String get stripeHostsYourPayoutDetailsUseTheButtonAboveToUpdateBankAccountAddressOrIdentityDocuments =>
      'اسٹرائپ آپ کی ادائیگی کی تفصیلات محفوظ کرتا ہے۔ بینک اکاؤنٹ، پتہ، یا شناختی دستاویزات کو اپ ڈیٹ کرنے کے لیے اوپر والے بٹن کا استعمال کریں۔';

  @override
  String get changePayoutDetails => 'ادائیگی کی تفصیلات تبدیل کریں';

  @override
  String get setUpWithStripe => 'اسٹرائپ کے ساتھ سیٹ اپ کریں';

  @override
  String get requirementsDue => 'ضروریات باقی ہیں';

  @override
  String get incomplete => 'نامکمل';

  @override
  String get detailsSubmitted => 'تفصیلات جمع کرا دی گئیں';

  @override
  String get payoutsEnabled => 'ادائیگیاں فعال ہیں';

  @override
  String get stripeConnectAccount => 'اسٹرائپ کنیکٹ اکاؤنٹ';

  @override
  String get withdrawTo => 'واپس لیں میں:';

  @override
  String get noWithdrawalsYet => 'ابھی تک کوئی نکالنے نہیں کی گئی۔';

  @override
  String get noRewardHistoryFound => 'کوئی انعامی تاریخ نہیں ملی۔';

  @override
  String get title => 'عنوان';

  @override
  String get withdrawalsHistory => 'نکالنے کی تاریخ';

  @override
  String get rewardsHistory => 'انعامات کی تاریخ';

  @override
  String get purchasedNonWithdrawable => 'خریدے گئے (نہ نکالے جا سکنے والے)';

  @override
  String get earnedWithdrawable => 'حاصل شدہ (نکالے جا سکنے والے)';

  @override
  String get totalPoints => 'کل پوائنٹس:';

  @override
  String get withdraw => 'نکالیں';

  @override
  String get rearwardsWithdrawals => 'انعامات اور نکالنے';

  @override
  String get payoutFailed => 'ادائیگی ناکام';

  @override
  String get withdrawalNotAllowed => 'واپسی کی اجازت نہیں';

  @override
  String get failedToOpenUpdateLink => 'اپ ڈیٹ لنک کھولنے میں ناکام';

  @override
  String get unableToOpenStripeOnboarding =>
      'اسٹرائپ آن بورڈنگ کھولنے میں ناکام';

  @override
  String get manageYourPayoutDetailsOnStripe =>
      'اپنی ادائیگی کی تفصیلات اسٹرائپ پر منظم کریں';

  @override
  String get setUpPayoutsWithStripe => 'اسٹرائپ کے ساتھ ادائیگیاں سیٹ اپ کریں';

  @override
  String get connectYourAccountWithStripeToSecurelyReceivePayoutsWeUseStripeConnectExpress =>
      'اپنے اکاؤنٹ کو اسٹرائپ سے منسلک کریں تاکہ محفوظ ادائیگیاں وصول کر سکیں۔ ہم اسٹرائپ کنیکٹ ایکسپریس استعمال کرتے ہیں۔';

  @override
  String get setUpStripeToReceivePayouts =>
      'ادائیگی وصول کرنے کے لیے اسٹرائپ سیٹ اپ کریں';

  @override
  String get continueOnboarding => 'آن بورڈنگ جاری رکھیں';

  @override
  String get refresh => 'تازہ کریں';

  @override
  String get payoutMethod => 'ادائیگی کا طریقہ';

  @override
  String get failedToStartOnboarding => 'آن بورڈنگ شروع کرنے میں ناکام';

  @override
  String get unableToOpenLink => 'لنک کھولنے میں ناکام';

  @override
  String get failedToLoadStripeStatus => 'اسٹرائپ کی حیثیت لوڈ کرنے میں ناکام';

  @override
  String get participated => 'شرکت کی';

  @override
  String get worldRank => 'عالمی درجہ بندی';

  @override
  String get contestWin => 'مقابلہ جیتا';

  @override
  String get pointsTillDate => 'اب تک کے پوائنٹس';

  @override
  String get verified => 'تصدیق شدہ';

  @override
  String get verifyNowRefresh => 'ابھی تصدیق کریں / تازہ کریں';

  @override
  String get email => 'ای میل';

  @override
  String get editProfile => 'پروفائل میں ترمیم کریں';

  @override
  String get addBio => 'بائیو شامل کریں';

  @override
  String get bio => 'بائیو';

  @override
  String get addAddress => 'پتہ شامل کریں';

  @override
  String get address => 'پتہ';

  @override
  String get noGenderSelected => 'کوئی جنس منتخب نہیں کی گئی';

  @override
  String get gender => 'جنس';

  @override
  String get ddMmYyyy => 'دن/مہینہ/سال';

  @override
  String get dob => 'تاریخ پیدائش';

  @override
  String get username => 'یوزر نیم';

  @override
  String get myProfile => 'میرا پروفائل';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get preferNoToSay => 'کہنا پسند نہیں';

  @override
  String get female => 'خاتون';

  @override
  String get male => 'مرد';

  @override
  String get emailAddress => 'ای میل پتہ';

  @override
  String get fullName => 'پورا نام';

  @override
  String get tooManyRequestsPleaseTryAgainLater =>
      'بہت زیادہ درخواستیں۔ براہ کرم بعد میں دوبارہ کوشش کریں۔';

  @override
  String get userAccountNotFound => 'یوزر اکاؤنٹ نہیں ملا';

  @override
  String get pleaseTryAgainRecentLoginRequiredForSecurity =>
      'براہ کرم دوبارہ کوشش کریں۔ سیکیورٹی کے لیے حالیہ لاگ ان درکار ہے۔';

  @override
  String get invalidEmailAddress => 'غلط ای میل پتہ';

  @override
  String get emailAlreadyInUseByAnotherAccount =>
      'ای میل پہلے سے کسی دوسرے اکاؤنٹ کے ذریعے استعمال میں ہے';

  @override
  String get errorUpdatingProfile => 'پروفائل اپ ڈیٹ کرنے میں خرابی';

  @override
  String get emailUpdateCancelled => 'ای میل اپ ڈیٹ منسوخ کر دیا گیا';

  @override
  String get password => 'پاس ورڈ';

  @override
  String get forSecurityReasonsPleaseEnterYourPasswordToUpdateYourEmailAddress =>
      'سیکیورٹی وجوہات کی بنا پر، ای میل اپ ڈیٹ کرنے کے لیے اپنا پاس ورڈ درج کریں۔';

  @override
  String get reauthenticationRequired => 'دوبارہ تصدیق درکار ہے';

  @override
  String get failedToSaveProfile => 'پروفائل محفوظ کرنے میں ناکام';

  @override
  String get profileUpdatedSuccessfully => 'پروفائل کامیابی سے اپ ڈیٹ ہو گیا';

  @override
  String get errorSelectingImage => 'تصویر منتخب کرنے میں خرابی';

  @override
  String get failedToUploadWallpaper => 'وال پیپر اپ لوڈ کرنے میں ناکامی';

  @override
  String get wallpaperUploadedSuccessfully =>
      'وال پیپر کامیابی سے اپ لوڈ ہو گیا';

  @override
  String get failedToLoadWallpapers => 'وال پیپرز لوڈ کرنے میں ناکامی';

  @override
  String get noDefaultWallpapersAvailable => 'کوئی ڈیفالٹ وال پیپر دستیاب نہیں';

  @override
  String get defaultWallpapers => 'ڈیفالٹ وال پیپرز';

  @override
  String get recentWallpapers => 'حالیہ وال پیپرز';

  @override
  String get joinMeOnChattickSecurePrivateMessaging =>
      'میرے ساتھ چیٹک پر شامل ہوں - محفوظ، نجی پیغام رسانی!';

  @override
  String get yourReferralCode => 'آپ کا ریفرل کوڈ';

  @override
  String get copyCode => 'کوڈ کاپی کریں';

  @override
  String get shareLink => 'لنک شیئر کریں';

  @override
  String get totalEarnings => 'کل آمدنی';

  @override
  String get referrals => 'ریفرلز';

  @override
  String get howItWorks => 'یہ کیسے کام کرتا ہے';

  @override
  String get shareYourLink => 'اپنا لنک شیئر کریں';

  @override
  String get sendYourUniqueReferralLinkToFriends =>
      'اپنا منفرد ریفرل لنک دوستوں کو بھیجیں';

  @override
  String get theySignUp => 'وہ سائن اپ کرتے ہیں';

  @override
  String get yourFriendsDownloadAndRegisterUsingYourLink =>
      'آپ کے دوست آپ کے لنک سے ایپ ڈاؤن لوڈ اور رجسٹر کرتے ہیں';

  @override
  String get earnRewards => 'انعام حاصل کریں';

  @override
  String get getRewardedWhenYourFriendsMakePurchases =>
      'جب آپ کے دوست خریداری کرتے ہیں تو انعام حاصل کریں';

  @override
  String get noReferralsYet => 'ابھی تک کوئی ریفرل نہیں';

  @override
  String get shareYourReferralLinkToStartEarning =>
      'کمائی شروع کرنے کے لیے اپنا ریفرل لنک شیئر کریں!';

  @override
  String get yourReferrals => 'آپ کے ریفرلز';

  @override
  String get unknownDate => 'نامعلوم تاریخ';

  @override
  String get joined => 'شمولیت اختیار کی';

  @override
  String get earned => 'حاصل شدہ';

  @override
  String get failedToLoadStats => 'اعداد و شمار لوڈ کرنے میں ناکامی';

  @override
  String get uploadFromGallery => 'گیلری سے اپ لوڈ کریں';

  @override
  String get wallpaperOptions => 'وال پیپر کے اختیارات';

  @override
  String get noWallpaperSelected => 'کوئی وال پیپر منتخب نہیں کیا گیا';

  @override
  String get selectGroupWallpaper => 'گروپ وال پیپر منتخب کریں';

  @override
  String get clearMessagesOnScreenOff => 'اسکرین بند ہونے پر پیغامات صاف کریں';

  @override
  String get deleteUnsentMessages => 'نہ بھیجے گئے پیغامات حذف کریں';

  @override
  String get deleteSeenMessages => 'دیکھے گئے پیغامات حذف کریں';

  @override
  String get messageDisappearing => 'پیغام غائب ہونا';

  @override
  String get sendInvitations => 'دعوت نامے بھیجیں';

  @override
  String get shareLinks => 'لنکس شیئر کریں';

  @override
  String get fileSharing => 'فائل شیئرنگ';

  @override
  String get videoCalls => 'ویڈیو کالز';

  @override
  String get audioCalls => 'آڈیو کالز';

  @override
  String get sendMessages => 'پیغامات بھیجیں';

  @override
  String get configureGroupMemberPermissions =>
      'گروپ ممبرز کے اختیارات ترتیب دیں';

  @override
  String get groupPermissions => 'گروپ کے اختیارات';

  @override
  String get recording => 'ریکارڈنگ...';

  @override
  String get onlyAdminsCanStartVoiceCalls =>
      'صرف ایڈمن وائس کال شروع کر سکتے ہیں';

  @override
  String get cannotStartVoiceCallNoNetworkConnection =>
      'وائس کال شروع نہیں ہو سکتی: نیٹ ورک کنکشن نہیں';

  @override
  String get onlyAdminsCanStartVideoCalls =>
      'صرف ایڈمن ویڈیو کال شروع کر سکتے ہیں';

  @override
  String get cannotStartVideoCallNoNetworkConnection =>
      'ویڈیو کال شروع نہیں ہو سکتی: نیٹ ورک کنکشن نہیں';

  @override
  String get acceptedGroupSettings => 'گروپ سیٹنگز قبول کیں';

  @override
  String get rejectedGroupSettings => 'گروپ سیٹنگز مسترد کیں';

  @override
  String get screenshots => 'سکرین شاٹس';

  @override
  String get messageCopy => 'پیغام کاپی';

  @override
  String get messageForwarding => 'پیغام آگے بھیجنا';

  @override
  String get messageSharing => 'پیغام شیئرنگ';

  @override
  String get messageExport => 'پیغام ایکسپورٹ';

  @override
  String get messageDeliveryStatus => 'پیغام کی ترسیل کی حیثیت';

  @override
  String get saveMediaToGallery => 'میڈیا کو گیلری میں محفوظ کریں';

  @override
  String get wantsToChangeGroupSetting => 'گروپ سیٹنگ تبدیل کرنا چاہتا ہے';

  @override
  String get wantToChangeFollowingGroupSettings =>
      'درج ذیل گروپ سیٹنگز تبدیل کرنا چاہتا ہے';

  @override
  String get groupMembersMembercount => '\'گروپ ممبرز:\' \$memberCount';

  @override
  String get groupMembers => 'گروپ ممبرز:';

  @override
  String get updateSettings => 'سیٹنگز اپ ڈیٹ کریں';

  @override
  String get requestChanges => 'تبدیلی کی درخواست کریں';

  @override
  String get updating => 'اپ ڈیٹ ہو رہا ہے...';

  @override
  String get sendingRequests => 'درخواستیں بھیجی جا رہی ہیں...';

  @override
  String get allowSavingMediaFromThisGroupChatToGallery =>
      'اس گروپ چیٹ سے میڈیا کو گیلری میں محفوظ کرنے کی اجازت دیں';

  @override
  String get showMessageDeliveryStatusInThisGroupChat =>
      'اس گروپ چیٹ میں پیغام کی ترسیل کی حیثیت دکھائیں';

  @override
  String get allowExportingMessagesFromThisGroupChat =>
      'اس گروپ چیٹ سے پیغامات ایکسپورٹ کرنے کی اجازت دیں';

  @override
  String get allowSharingMessagesFromThisGroupChat =>
      'اس گروپ چیٹ سے پیغامات شیئر کرنے کی اجازت دیں';

  @override
  String get allowForwardingMessagesFromThisGroupChat =>
      'اس گروپ چیٹ سے پیغامات فارورڈ کرنے کی اجازت دیں';

  @override
  String get allowCopyingMessagesFromThisGroupChat =>
      'اس گروپ چیٹ سے پیغامات کاپی کرنے کی اجازت دیں';

  @override
  String get allowTakingScreenshotsOfThisGroupChat =>
      'اس گروپ چیٹ کے اسکرین شاٹس لینے کی اجازت دیں';

  @override
  String get privacySecurity => 'رازداری اور سیکیورٹی';

  @override
  String get youCanRequestChangesToTheseSettingsGroupAdminsWillReviewAndApproveYourRequests =>
      'آپ ان ترتیبات میں تبدیلیوں کی درخواست کر سکتے ہیں۔ گروپ ایڈمنز آپ کی درخواستوں کا جائزہ لیں گے اور منظوری دیں گے۔';

  @override
  String get admin => 'ایڈمن';

  @override
  String get member => 'رکن';

  @override
  String get reset => 'ری سیٹ';

  @override
  String get groupSharedSettings => 'گروپ شیئر کردہ ترتیبات';

  @override
  String get areYouSureYouWantToResetAllSharedSettingsToTheirDefaultValues =>
      'کیا آپ واقعی تمام شیئر کردہ ترتیبات کو ان کی ڈیفالٹ قدروں پر ری سیٹ کرنا چاہتے ہیں؟';

  @override
  String get resetToDefaults => 'ڈیفالٹس پر ری سیٹ کریں';

  @override
  String get failedToUpdateSharedSettings =>
      'شیئر کردہ ترتیبات کو اپ ڈیٹ کرنے میں ناکامی';

  @override
  String get settingsChangeRequestsSentToGroupAdmins =>
      'ترتیبات میں تبدیلی کی درخواستیں گروپ ایڈمنز کو بھیجی گئیں';

  @override
  String get sharedSettingsUpdatedSuccessfully =>
      'شیئر کردہ ترتیبات کامیابی سے اپ ڈیٹ ہو گئیں';

  @override
  String get youHaveLeftTheGroup => 'آپ گروپ چھوڑ چکے ہیں';

  @override
  String get failedToSendLeaveNotificationError =>
      'گروپ چھوڑنے کا نوٹیفکیشن بھیجنے میں ناکامی: \$error';

  @override
  String get leftTheGroup => 'گروپ چھوڑ دیا';

  @override
  String get leave => 'چھوڑیں';

  @override
  String get areYouSureYouWantToLeaveTheGroup =>
      'کیا آپ واقعی گروپ چھوڑنا چاہتے ہیں؟';

  @override
  String get leaveGroup => 'گروپ چھوڑیں';

  @override
  String get asTheOnlyAdminYouCannotLeaveTheGroupPleaseAppointANewAdminFirst =>
      'بطور واحد ایڈمن، آپ گروپ نہیں چھوڑ سکتے۔ براہ کرم پہلے نیا ایڈمن مقرر کریں۔';

  @override
  String get muteMessages => 'پیغامات خاموش کریں';

  @override
  String get muteVideoCalls => 'ویڈیو کالز خاموش کریں';

  @override
  String get muteVoiceCalls => 'وائس کالز خاموش کریں';

  @override
  String get select => 'منتخب کریں';

  @override
  String get customGroupSettings => 'کسٹم گروپ ترتیبات';

  @override
  String get manage => 'انتظام کریں';

  @override
  String get clearMessagesOffScreen => 'پیغامات صاف کریں (اسکرین سے باہر)';

  @override
  String get sendGroupInvitation => 'گروپ کی دعوت بھیجیں';

  @override
  String get allowLinks => 'لنکس کی اجازت دیں';

  @override
  String get allowVideoCalls => 'ویڈیو کالز کی اجازت دیں';

  @override
  String get allowAudioCalls => 'آڈیو کالز کی اجازت دیں';

  @override
  String get allowMessages => 'پیغامات کی اجازت دیں';

  @override
  String get isNowAnAdmin => 'اب ایک ایڈمن ہے';

  @override
  String get anAdmin => 'ایک ایڈمن؟';

  @override
  String get made => 'بنایا';

  @override
  String get makeAdmin => 'ایڈمن بنائیں';

  @override
  String get areYouSureYouWantToMake => 'کیا آپ واقعی بنانا چاہتے ہیں';

  @override
  String get hasBeenRemovedFromTheGroup => 'گروپ سے ہٹا دیا گیا ہے';

  @override
  String get removed => 'ہٹا دیا گیا';

  @override
  String get fromGroup => 'گروپ سے';

  @override
  String get remove => 'ہٹائیں';

  @override
  String get areYouSureYouWantToRemove => 'کیا آپ واقعی ہٹانا چاہتے ہیں';

  @override
  String get fromTheGroup => 'گروپ سے؟';

  @override
  String get removeMember => 'رکن کو ہٹائیں';

  @override
  String get reportGroup => 'گروپ رپورٹ کریں';

  @override
  String get viewAll => 'سب دیکھیں';

  @override
  String get searchMembers => 'اراکین تلاش کریں';

  @override
  String get addMembers => 'اراکین شامل کریں';

  @override
  String get members => 'اراکین';

  @override
  String get mediaLinksAndDocs => 'میڈیا، لنکس اور دستاویزات';

  @override
  String get cannotStartVideoCallNoInternetConnection =>
      'ویڈیو کال شروع نہیں ہو سکتی: انٹرنیٹ کنکشن نہیں ہے';

  @override
  String get audio => 'آڈیو';

  @override
  String get cannotStartVoiceCallNoInternetConnection =>
      'وائس کال شروع نہیں ہو سکتی: انٹرنیٹ کنکشن نہیں ہے';

  @override
  String get addMember => 'رکن شامل کریں';

  @override
  String get onlyAdminsCanAddMembers => 'صرف ایڈمنز اراکین شامل کر سکتے ہیں';

  @override
  String get noDescription => 'کوئی وضاحت نہیں';

  @override
  String get editGroupProfile => 'گروپ پروفائل میں ترمیم کریں';

  @override
  String get groupInfo => 'گروپ کی معلومات';

  @override
  String get failedToLeaveGroup => 'گروپ چھوڑنے میں ناکامی';

  @override
  String get youHaveDeclinedTheGroupInvitation =>
      'آپ نے گروپ کی دعوت مسترد کر دی ہے';

  @override
  String get error => 'خرابی';

  @override
  String get messageNotFoundOrMayHaveBeenDeleted =>
      'پیغام نہیں ملا یا حذف کر دیا گیا ہو سکتا ہے';

  @override
  String get onlyGroupAdminsCanEditTheGroupProfile =>
      'صرف گروپ ایڈمنز گروپ پروفائل میں ترمیم کر سکتے ہیں';

  @override
  String get saving => 'محفوظ کیا جا رہا ہے...';

  @override
  String get saveChanges => 'تبدیلیاں محفوظ کریں';

  @override
  String get enterGroupDescriptionOptional =>
      'گروپ کی وضاحت درج کریں (اختیاری)';

  @override
  String get groupDescription => 'گروپ کی وضاحت';

  @override
  String get enterGroupName => 'گروپ کا نام درج کریں';

  @override
  String get groupName => 'گروپ کا نام';

  @override
  String get removeCoverPhoto => 'کور فوٹو ہٹائیں';

  @override
  String get removeGroupPhoto => 'گروپ فوٹو ہٹائیں';

  @override
  String get failedToTakePhoto => 'تصویر لینے میں ناکامی';

  @override
  String get takeCoverPhoto => 'کور فوٹو لیں';

  @override
  String get takeGroupPhoto => 'گروپ فوٹو لیں';

  @override
  String get chooseCoverPhoto => 'کور فوٹو منتخب کریں';

  @override
  String get chooseGroupPhoto => 'گروپ فوٹو منتخب کریں';

  @override
  String get failedToUpdateGroupProfile =>
      'گروپ پروفائل اپ ڈیٹ کرنے میں ناکامی';

  @override
  String get groupProfileUpdatedSuccessfully =>
      'گروپ پروفائل کامیابی سے اپ ڈیٹ ہو گیا';

  @override
  String get onlyAdminsCanEditGroupProfile =>
      'صرف ایڈمنز گروپ پروفائل میں ترمیم کر سکتے ہیں';

  @override
  String get failedToPickCoverImage => 'کور امیج منتخب کرنے میں ناکامی';

  @override
  String get failedToPickGroupImage => 'گروپ امیج منتخب کرنے میں ناکامی';

  @override
  String get addSelectedMembers => 'منتخب اراکین شامل کریں';

  @override
  String get failedToAddMembers => 'اراکین شامل کرنے میں ناکامی';

  @override
  String get failedToInviteMember => 'رکن کو مدعو کرنے میں ناکامی';

  @override
  String get successfullyInvitedMembers => 'اراکین کو کامیابی سے مدعو کیا گیا';

  @override
  String get pleaseSelectAtLeastOneContactToInvite =>
      'براہ کرم دعوت دینے کے لیے کم از کم ایک رابطہ منتخب کریں';

  @override
  String get errorLoadingContacts => 'رابطے لوڈ کرنے میں خرابی';

  @override
  String get noContactsAvailableToAdd =>
      'شامل کرنے کے لیے کوئی رابطے دستیاب نہیں';

  @override
  String get noContactsFoundFor => 'اس کے لیے کوئی رابطے نہیں ملے ';

  @override
  String get selected => 'منتخب کیا گیا';

  @override
  String get searchContactsToInvite => 'مدعو کرنے کے لیے رابطے تلاش کریں';

  @override
  String get errorFetchingGroups => 'گروپس حاصل کرنے میں خرابی';

  @override
  String get noGroupsFound => 'کوئی گروپس نہیں ملے';

  @override
  String get createNewGroup => 'نیا گروپ بنائیں';

  @override
  String get yourGroups => 'آپ کے گروپس';

  @override
  String get manageGroups => 'گروپس کا انتظام کریں';

  @override
  String get createGroup => 'گروپ بنائیں';

  @override
  String get failedToCreateGroup => 'گروپ بنانے میں ناکامی';

  @override
  String get groupCreatedAndInvitationsSentSuccessfully =>
      'گروپ بنایا گیا اور دعوت نامے کامیابی سے بھیجے گئے';

  @override
  String get searchForContactsToInvite => 'مدعو کرنے کے لیے رابطے تلاش کریں';

  @override
  String get noContactsFound => 'کوئی رابطے نہیں ملے';

  @override
  String get groupDescriptionOptional => 'گروپ کی وضاحت (اختیاری)';

  @override
  String get addPhoto => 'فوٹو شامل کریں';

  @override
  String get removePhoto => 'فوٹو ہٹائیں';

  @override
  String get takePhoto => 'فوٹو لیں';

  @override
  String get chooseFromGallery => 'گیلری سے منتخب کریں';

  @override
  String get failedToPickImage => 'امیج منتخب کرنے میں ناکامی';

  @override
  String get requestSentSuccessfully => 'درخواست کامیابی سے بھیجی گئی';

  @override
  String get failedToSendRequest => 'درخواست بھیجنے میں ناکامی';

  @override
  String get send => 'بھیجیں';

  @override
  String get addAMessageOptional => 'پیغام شامل کریں (اختیاری)';

  @override
  String get sendRequest => 'درخواست بھیجیں';

  @override
  String get request => 'درخواست';

  @override
  String get requested => 'درخواست بھیجی گئی';

  @override
  String get message => 'پیغام';

  @override
  String get blocked => 'بلاک کیا گیا';

  @override
  String get accept => 'قبول کریں';

  @override
  String get failedToAcceptRequest => 'درخواست قبول کرنے میں ناکامی';

  @override
  String get requestHasBeenAccepted => 'درخواست قبول کر لی گئی ہے';

  @override
  String get reject => 'مسترد کریں';

  @override
  String get failedToRejectRequest => 'درخواست مسترد کرنے میں ناکامی';

  @override
  String get requestHasBeenRejected => 'درخواست مسترد کر دی گئی ہے';

  @override
  String get videoCall => 'ویڈیو کال';

  @override
  String get voiceChat => 'وائس چیٹ';

  @override
  String get areYouSureYouWantToDeleteThisContact =>
      'کیا آپ واقعی اس رابطے کو حذف کرنا چاہتے ہیں؟';

  @override
  String get deleteContact => 'رابطہ حذف کریں';

  @override
  String get failedToBlockContact => 'رابطہ بلاک کرنے میں ناکامی';

  @override
  String get contactHasBeenBlocked => 'رابطہ بلاک کر دیا گیا ہے';

  @override
  String get areYouSureYouWantToBlockThisContact =>
      'کیا آپ واقعی اس رابطے کو بلاک کرنا چاہتے ہیں؟';

  @override
  String get block => 'بلاک کریں';

  @override
  String get blockContact => 'رابطہ بلاک کریں';

  @override
  String get you => 'آپ';

  @override
  String get add => 'شامل کریں';

  @override
  String get invite => 'مدعو کریں';

  @override
  String get activeOnly => 'صرف فعال';

  @override
  String get sentRequest => 'درخواست بھیجی گئی';

  @override
  String get noContactsIn => 'میں کوئی رابطے نہیں ہیں ';

  @override
  String get list => 'فہرست';

  @override
  String get selectACustomListToViewContacts =>
      'رابطے دیکھنے کے لیے ایک کسٹم فہرست منتخب کریں';

  @override
  String get contactListUpdatedSuccessfully =>
      'رابطوں کی فہرست کامیابی سے اپ ڈیٹ ہو گئی';

  @override
  String get failedToDeleteContact => 'رابطہ حذف کرنے میں ناکامی';

  @override
  String get sendMessageToThatList => 'اس فہرست پر پیغام بھیجیں';

  @override
  String get errorLoadingContactsFromList =>
      'فہرست سے رابطے لوڈ کرنے میں خرابی';

  @override
  String get loadingContacts => 'رابطے لوڈ ہو رہے ہیں...';

  @override
  String get failedToSendMessage => 'پیغام بھیجنے میں ناکامی';

  @override
  String get messageSentSuccessfullyToAllContactsInTheList =>
      'پیغام فہرست میں موجود تمام رابطوں کو کامیابی سے بھیجا گیا';

  @override
  String get noContactsFoundInTheSelectedList =>
      'منتخب فہرست میں کوئی رابطے نہیں ملے';

  @override
  String get pleaseEnterAMessage => 'براہ کرم ایک پیغام درج کریں';

  @override
  String get pleaseSelectACustomListFirst =>
      'براہ کرم پہلے ایک کسٹم فہرست منتخب کریں';

  @override
  String get errorLoadingCustomLists => 'کسٹم فہرستیں لوڈ کرنے میں خرابی';

  @override
  String get tapToCreateACustomList => '+ پر ٹیپ کریں تاکہ کسٹم فہرست بنائیں';

  @override
  String get usernamePhoneEmail => 'یوزرنیم/فون/ای میل';

  @override
  String get customContactLists => 'کسٹم رابطہ فہرستیں';

  @override
  String get listNameAlreadyExists => 'فہرست کا نام پہلے سے موجود ہے';

  @override
  String get addContacts => 'رابطے شامل کریں';

  @override
  String get contactsAddedSuccessfully => 'رابطے کامیابی سے شامل کیے گئے';

  @override
  String get failedToAddContacts => 'رابطے شامل کرنے میں ناکامی';

  @override
  String get contactListSavedSuccessfully =>
      'رابطوں کی فہرست کامیابی سے محفوظ ہو گئی';

  @override
  String get failedToSaveContactList => 'رابطوں کی فہرست محفوظ کرنے میں ناکامی';

  @override
  String get pleaseSelectAtLeastOneContact =>
      'براہ کرم کم از کم ایک رابطہ منتخب کریں';

  @override
  String get pleaseEnterAValidListName =>
      'براہ کرم ایک درست فہرست کا نام درج کریں';

  @override
  String get searchForContacts => 'رابطے تلاش کریں';

  @override
  String get allContactsAreAlreadyInThisList =>
      'تمام رابطے پہلے سے اس فہرست میں موجود ہیں';

  @override
  String get emailUsernamePhone => 'ای میل/یوزرنیم/فون';

  @override
  String get createCustomList => 'کسٹم فہرست بنائیں';

  @override
  String get addContactsToChat => 'چیٹ میں رابطے شامل کریں';

  @override
  String get nameUsernamePhone => 'نام/یوزرنیم/فون';

  @override
  String get manageContacts => 'رابطوں کا انتظام کریں';

  @override
  String get unblock => 'ان بلاک کریں';

  @override
  String get errorLoadingBlockedContacts =>
      'بلاک کردہ رابطے لوڈ کرنے میں خرابی';

  @override
  String get unblockedSuccessfully => 'کامیابی سے ان بلاک کر دیا گیا';

  @override
  String get youDonTHaveAnyBlockedContacts =>
      'آپ کے پاس کوئی بلاک کردہ رابطے نہیں ہیں';

  @override
  String get blockedContacts => 'بلاک کردہ رابطے';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get failedToLoadVideo => 'ویڈیو لوڈ کرنے میں ناکامی';

  @override
  String get errorLoadingVideo => 'ویڈیو لوڈ کرنے میں خرابی';

  @override
  String get open => 'کھلا';

  @override
  String get closed => 'بند';

  @override
  String get ticket => 'ٹکٹ';

  @override
  String get noTutorialsAvailable => 'کوئی ٹیوٹوریل دستیاب نہیں';

  @override
  String get noTutorialsMatchYourSearch =>
      'آپ کی تلاش سے کوئی ٹیوٹوریل مطابقت نہیں رکھتا';

  @override
  String get search => 'تلاش کریں';

  @override
  String get tutorials => 'ٹیوٹوریلز';

  @override
  String get unsupportedTutorialType => 'غیر معاون ٹیوٹوریل قسم';

  @override
  String get thisTutorialHasNoContentAvailable =>
      'اس ٹیوٹوریل میں کوئی مواد دستیاب نہیں ہے';

  @override
  String get failedToLoadTutorials => 'ٹیوٹوریلز لوڈ کرنے میں ناکامی';

  @override
  String get failedToLoad => 'لوڈ کرنے میں ناکامی';

  @override
  String get noRequestsYet => 'ابھی تک کوئی درخواست نہیں';

  @override
  String get requestList => 'درخواستوں کی فہرست';

  @override
  String get submitting => 'جمع کرایا جا رہا ہے...';

  @override
  String get submitATicket => 'ایک ٹکٹ جمع کرائیں';

  @override
  String get attachment => 'منسلکہ';

  @override
  String get maximum1000Characters => 'زیادہ سے زیادہ 1000 حروف';

  @override
  String get minimum30Characters => 'کم از کم 30 حروف';

  @override
  String get messageIsRequired => 'پیغام ضروری ہے';

  @override
  String get maximum100Characters => 'زیادہ سے زیادہ 100 حروف';

  @override
  String get minimum10Characters => 'کم از کم 10 حروف';

  @override
  String get subjectIsRequired => 'عنوان ضروری ہے';

  @override
  String get subject => 'موضوع';

  @override
  String get subCategory => 'ذیلی زمرہ';

  @override
  String get category => 'زمرہ';

  @override
  String get submitANewRequest => 'نئی درخواست جمع کروائیں';

  @override
  String get supportRequest => 'سپورٹ درخواست';

  @override
  String get failedToSubmit => 'جمع کرانے میں ناکام';

  @override
  String get ticketSubmitted => 'ٹکٹ جمع ہو گیا';

  @override
  String get failedToUpload => 'اپ لوڈ کرنے میں ناکام';

  @override
  String get messageMustBeAtLeast30Characters =>
      'پیغام کم از کم 30 حروف کا ہونا چاہیے';

  @override
  String get subjectMustBeAtLeast10Characters =>
      'موضوع کم از کم 10 حروف کا ہونا چاہیے';

  @override
  String get subjectAndMessageAreRequired => 'موضوع اور پیغام درکار ہیں';

  @override
  String get pleaseSelectCategoryAndSubCategory =>
      'براہ کرم زمرہ اور ذیلی زمرہ منتخب کریں';

  @override
  String get noAttachments => 'کوئی اٹیچمنٹ نہیں';

  @override
  String get addAttachment => 'اٹیچمنٹ شامل کریں';

  @override
  String get uploadComplete => 'اپ لوڈ مکمل';

  @override
  String get attachments => 'اٹیچمنٹس';

  @override
  String get updated => ' (اپ ڈیٹ شدہ)';

  @override
  String get created => 'تخلیق شدہ';

  @override
  String get status => 'اسٹیٹس:';

  @override
  String get requestNotFound => 'درخواست نہیں ملی';

  @override
  String get noFaqsFound => 'کوئی عمومی سوالات نہیں ملے';

  @override
  String get frequentlyAskedQuestions => 'عمومی سوالات';

  @override
  String get faqs => 'عمومی سوالات';

  @override
  String get errorUpdatingRealTimeStatus =>
      'حقیقی وقت کی حالت اپ ڈیٹ کرنے میں خرابی';

  @override
  String get logout => 'لاگ آؤٹ';

  @override
  String get inviteEarnPoints => 'دعوت دیں اور پوائنٹس حاصل کریں';

  @override
  String get storage => 'اسٹوریج';

  @override
  String get language => 'زبان';

  @override
  String get selectLanguage => 'زبان منتخب کریں';

  @override
  String get languageDescription =>
      'ایپ کے انٹرفیس کے لیے اپنی پسندیدہ زبان منتخب کریں';

  @override
  String get languageChangedTo => 'زبان تبدیل کر دی گئی';

  @override
  String get multiFactorAuthentication => 'کثیر سطحی توثیق';

  @override
  String get security => 'سیکیورٹی';

  @override
  String get chats => 'چیٹس';

  @override
  String get settings => 'سیٹنگز';

  @override
  String get paymentMethods => 'ادائیگی کے طریقے';

  @override
  String get withdrawalMethods => 'رقم نکالنے کے طریقے';

  @override
  String get helpSupport => 'مدد اور سپورٹ';

  @override
  String get activeContacts => 'فعال روابط';

  @override
  String get addContact => 'رابطہ شامل کریں';

  @override
  String get starredMessages => 'ستارے والے پیغامات';

  @override
  String get subscriptionManagement => 'سبسکرپشن مینجمنٹ';

  @override
  String get unknown => 'نامعلوم';

  @override
  String get unknownGroup => 'نامعلوم گروپ';

  @override
  String get groupChatNotFoundLocally => 'گروپ چیٹ مقامی طور پر نہیں ملی';

  @override
  String get newL => 'نیا';

  @override
  String get hey => 'ہیلو!';

  @override
  String get ninetyNine => '99+';

  @override
  String get startChattingFrequentInteractions =>
      'چیٹنگ شروع کریں۔ بار بار ہونے والے تعاملات';

  @override
  String get willBeShownHere => 'یہاں دکھائے جائیں گے۔';

  @override
  String get searchError => 'تلاش میں خرابی';

  @override
  String get groupMessages => 'گروپ پیغامات';

  @override
  String get messages => 'پیغامات';

  @override
  String get groups => 'گروپس';

  @override
  String get noResults => 'کوئی نتیجہ نہیں';

  @override
  String get searchContactsGroups => 'روابط یا گروپس تلاش کریں';

  @override
  String get rewards => 'انعامات';

  @override
  String get yourPoints => 'آپ کے پوائنٹس: ';

  @override
  String get viewContests => 'مقابلے دیکھیں';

  @override
  String get contests => 'مقابلے';

  @override
  String get joinOrCreateGroups => 'گروپس میں شامل ہوں یا نیا گروپ بنائیں';

  @override
  String get startAChat => 'چیٹ شروع کریں';

  @override
  String get frequentInteractions => 'بار بار تعاملات';

  @override
  String get viewAllUsage => 'تمام استعمال دیکھیں';

  @override
  String get usage => 'استعمال';

  @override
  String get chatGroupsContacts => 'چیٹ، گروپس، روابط';

  @override
  String get winningPrice => 'جیت کی قیمت:';

  @override
  String get winnerName => 'فاتح کا نام:';

  @override
  String get resultPending => 'نتیجہ زیر التوا';

  @override
  String get noResult => 'کوئی نتیجہ نہیں';

  @override
  String get viewResult => 'نتیجہ دیکھیں';

  @override
  String get endDate => 'اختتامی تاریخ:';

  @override
  String get startDate => 'آغاز کی تاریخ:';

  @override
  String get pleaseWaiteYourAccountIsNotApprovedYet =>
      'براہ کرم انتظار کریں، آپ کا اکاؤنٹ ابھی منظور نہیں ہوا';

  @override
  String get youHaveBeenBannedPleaseContactCustomerSupport =>
      'آپ پر پابندی لگا دی گئی ہے، براہ کرم کسٹمر سپورٹ سے رابطہ کریں';

  @override
  String get join => 'شامل ہوں';

  @override
  String get prizePool => 'انعامی رقم:';

  @override
  String get numberOfParticipant => 'شرکاء کی تعداد:';

  @override
  String get registrationEnd => 'رجسٹریشن اختتام:';

  @override
  String get registrationStartTime => 'رجسٹریشن آغاز:';

  @override
  String get entryPrice => 'داخلہ فیس:';

  @override
  String get winningPrize => 'جیتنے کا انعام:';

  @override
  String get totalWinner => 'کل فاتحین:';

  @override
  String get totalParticipants => 'کل شرکاء:';

  @override
  String get winingPrize => 'جیت کا انعام:';

  @override
  String get disclaimerByParticipatingInContestYouAgreeToTermsOfServiceUseAndPrivacyPolicy =>
      'ڈسکلیمر: \"مقابلے میں حصہ لے کر آپ سروس کے شرائط اور پرائیویسی پالیسی سے اتفاق کرتے ہیں\"';

  @override
  String get youDonTHaveEnoughPoints => 'آپ کے پاس کافی پوائنٹس نہیں ہیں';

  @override
  String get enterNow => 'ابھی شامل ہوں';

  @override
  String get numberOfEntries => 'اندراجات کی تعداد:';

  @override
  String get availablePoints => 'دستیاب پوائنٹس';

  @override
  String get updateContestProfile => 'مقابلے کا پروفائل اپ ڈیٹ کریں';

  @override
  String get pleaseVerifyYourEmail => 'براہ کرم اپنا ای میل تصدیق کریں';

  @override
  String get pleaseSelectProfileImage => 'براہ کرم پروفائل تصویر منتخب کریں';

  @override
  String get saveProfile => 'پروفائل محفوظ کریں';

  @override
  String get updatePhoto => 'تصویر اپ ڈیٹ کریں';

  @override
  String get uploadPhoto => 'تصویر اپ لوڈ کریں';

  @override
  String get contestProfile => 'مقابلے کا پروفائل';

  @override
  String get noContestFound => 'کوئی مقابلہ نہیں ملا';

  @override
  String get noPreviousResultsFound => 'پچھلے نتائج نہیں ملے';

  @override
  String get previousResults => 'پچھلے نتائج';

  @override
  String get contest => 'مقابلہ';

  @override
  String get searchContest => 'مقابلہ تلاش کریں';

  @override
  String get upcoming => 'آنے والے';

  @override
  String get rankings => 'درجے بندی';

  @override
  String get upcomingEvents => 'آنے والے ایونٹس';

  @override
  String get group => 'گروپ';

  @override
  String get from => 'سے: ';

  @override
  String get failedToSaveFilterOrder => 'فلٹر ترتیب محفوظ کرنے میں ناکام';

  @override
  String get allow => 'اجازت دیں';

  @override
  String get cameraAccess => 'کیمرہ تک رسائی';

  @override
  String get chattickNeedsCameraAccessToTakePhotosAndVideosForSharingWithYourContactsAndMakingVideoCalls =>
      'چیٹ ٹک کو آپ کے روابط کے ساتھ تصاویر اور ویڈیوز شیئر کرنے اور ویڈیو کال کرنے کے لیے کیمرہ تک رسائی درکار ہے۔';

  @override
  String get microphoneAccess => 'مائیکروفون تک رسائی';

  @override
  String get chattickNeedsMicrophoneAccessToRecordVoiceMessagesAndMakeVoiceVideoCallsWithYourContacts =>
      'چیٹ ٹک کو آواز کے پیغامات ریکارڈ کرنے اور ویڈیو/وائس کالز کے لیے مائیکروفون تک رسائی درکار ہے۔';

  @override
  String get notificationAccess => 'نوٹیفکیشن تک رسائی';

  @override
  String get chattickNeedsNotificationAccessToAlertYouAboutIncomingCallsAndMessagesWhenTheAppIsNotActive =>
      'چیٹ ٹک کو غیر فعال حالت میں آنے والی کالز اور پیغامات کی اطلاع دینے کے لیے نوٹیفکیشن تک رسائی درکار ہے۔';

  @override
  String get thisFeatureRequiresCameraAccessToTakePhotosAndVideos =>
      'اس فیچر کے لیے کیمرہ تک رسائی درکار ہے۔';

  @override
  String get thisFeatureRequiresMicrophoneAccessToRecordAudio =>
      'اس فیچر کے لیے مائیکروفون تک رسائی درکار ہے۔';

  @override
  String get thisFeatureRequiresNotificationAccessToAlertYou =>
      'اس فیچر کے لیے نوٹیفکیشن تک رسائی درکار ہے۔';

  @override
  String get permissionRequired => 'اجازت درکار ہے';

  @override
  String get thisFeatureRequiresAdditionalPermissionsToWorkProperly =>
      'اس فیچر کے درست کام کے لیے اضافی اجازتیں درکار ہیں۔';

  @override
  String get callError => 'کال میں خرابی';

  @override
  String get pleaseTryAgainLater => 'براہ کرم بعد میں دوبارہ کوشش کریں';

  @override
  String get noNotificationsYet => 'ابھی تک کوئی نوٹیفکیشن نہیں';

  @override
  String get youWillSeeNotificationsHereWhenYouReceiveThem =>
      'جب آپ کو نوٹیفکیشن موصول ہوں گے، وہ یہاں دکھائے جائیں گے';

  @override
  String get home => 'ہوم';

  @override
  String get calls => 'کالز';

  @override
  String get account => 'اکاؤنٹ';

  @override
  String get totalMinutes => 'کل منٹ';

  @override
  String get welcomeToChattick => 'چیٹ ٹک میں خوش آمدید';

  @override
  String get privateSecureAdFreeNstayConnectedWithPeaceOfMindNoDataSellingNoAdsJustSecureMessaging =>
      'نجی۔ محفوظ۔ بغیر اشتہارات کے۔\\nاطمینان کے ساتھ جڑے رہیں — کوئی ڈیٹا فروخت نہیں، کوئی اشتہار نہیں، صرف محفوظ پیغام رسانی۔';

  @override
  String get login => 'لاگ ان';

  @override
  String get signUp => 'سائن اپ';

  @override
  String get seePlans => 'منصوبے دیکھیں';

  @override
  String get startChattingWithConfidence => 'اعتماد کے ساتھ چیٹنگ شروع کریں!';

  @override
  String get fillTheFollowingDetailsToLogin =>
      'لاگ ان کے لیے درج ذیل تفصیلات بھریں';

  @override
  String get rememberMe => 'مجھے یاد رکھیں';

  @override
  String get forgotPassword => 'پاس ورڈ بھول گئے؟';

  @override
  String get orLoginWith => 'یا لاگ ان کریں ذریعے';

  @override
  String get donTHaveAnAccount => 'اکاؤنٹ نہیں ہے؟ ';

  @override
  String get registerNow => 'ابھی رجسٹر کریں';

  @override
  String get touchFingerprint => 'فنگر پرنٹ چھوئیں';

  @override
  String get renewSubscription => 'سبسکرپشن تجدید کریں';

  @override
  String get youNeedToRenewYourPaymentsToContinueUsingTheApp =>
      'ایپ کے استعمال کو جاری رکھنے کے لیے آپ کو ادائیگیوں کی تجدید کرنی ہوگی۔';

  @override
  String get subscribe => 'سبسکرائب کریں';

  @override
  String get pleaseEnterYourEmailAddressPhoneUsernameToResetYourPassword =>
      'اپنا ای میل پتہ/فون/صارف نام درج کریں تاکہ پاس ورڈ ری سیٹ کیا جا سکے۔';

  @override
  String get sendResetLink => 'ری سیٹ لنک بھیجیں';

  @override
  String get passwordUpdatedSuccessfully => 'پاس ورڈ کامیابی سے اپ ڈیٹ ہو گیا';

  @override
  String get failedToVerifyOtp => 'OTP کی تصدیق میں ناکامی';

  @override
  String get pleaseEnterAValidPhoneNumber => 'براہ کرم درست فون نمبر درج کریں';

  @override
  String get thisPhoneNumberIsNotAssociatedWithYourAccount =>
      'یہ فون نمبر آپ کے اکاؤنٹ سے منسلک نہیں ہے۔';

  @override
  String get sessionExpiredPleaseStartThePasswordResetProcessAgain =>
      'سیشن ختم ہو گیا۔ براہ کرم پاس ورڈ ری سیٹ کا عمل دوبارہ شروع کریں۔';

  @override
  String get otpSentSuccessfully => 'OTP کامیابی سے بھیج دیا گیا';

  @override
  String get beforeRequestingANewOtp => 'نیا OTP مانگنے سے پہلے';

  @override
  String get updatePassword => 'پاس ورڈ اپ ڈیٹ کریں';

  @override
  String get verifyNumber => 'نمبر کی تصدیق کریں';

  @override
  String get yourEmailAddressIsNotVerifiedPleaseEnterYourRegisteredPhoneNumberToVerifyYourAccountAndResetYourPassword =>
      'آپ کا ای میل تصدیق شدہ نہیں ہے۔ براہ کرم اپنا رجسٹر شدہ فون نمبر درج کریں تاکہ اکاؤنٹ کی تصدیق اور پاس ورڈ ری سیٹ کیا جا سکے۔';

  @override
  String get enterThePhoneNumberEndingWith =>
      'فون نمبر درج کریں جو **** پر ختم ہوتا ہے ';

  @override
  String get searchCountry => 'ملک تلاش کریں';

  @override
  String get phoneNumber => 'فون نمبر';

  @override
  String get enterVerificationCode => 'تصدیقی کوڈ درج کریں';

  @override
  String get weSentAOneTimeCodeToYourRegisteredNumber =>
      'ہم نے آپ کے رجسٹر شدہ نمبر پر ایک وقتی کوڈ بھیجا ہے۔';

  @override
  String get changeNumber => 'نمبر تبدیل کریں؟';

  @override
  String get youCanRequestANewOtp => 'آپ نیا OTP مانگ سکتے ہیں';

  @override
  String get requestNewOtp => 'نیا OTP درخواست کریں';

  @override
  String get passwordDoesNotMatch => 'پاس ورڈ میل نہیں کھاتا';

  @override
  String get confirmPassword => 'پاس ورڈ کی تصدیق کریں';

  @override
  String get enableTwoFactorAuthentication => 'دو سطحی توثیق فعال کریں';

  @override
  String get twoFactorAuthenticationAddsAnExtraLayerOfSecurityToYourAccount =>
      'دو سطحی توثیق آپ کے اکاؤنٹ میں اضافی سیکیورٹی فراہم کرتی ہے۔';

  @override
  String get yourEmailMustBeVerifiedToEnableMfa =>
      'MFA فعال کرنے کے لیے آپ کا ای میل تصدیق شدہ ہونا چاہیے۔';

  @override
  String get enable => 'فعال کریں';

  @override
  String get disableTwoFactorAuthentication => 'دو سطحی توثیق غیر فعال کریں';

  @override
  String get areYouSureYouWantToDisableTwoFactorAuthentication =>
      'کیا آپ واقعی دو سطحی توثیق غیر فعال کرنا چاہتے ہیں؟';

  @override
  String get thisWillMakeYourAccountLessSecure =>
      'اس سے آپ کا اکاؤنٹ کم محفوظ ہو جائے گا۔';

  @override
  String get disable => 'غیر فعال کریں';

  @override
  String get enterThe6DigitCodeSentToYourPhone =>
      'اپنے فون پر بھیجا گیا 6 ہندسوں کا کوڈ درج کریں۔';

  @override
  String get smsCode => 'SMS کوڈ';

  @override
  String get verify => 'تصدیق کریں';

  @override
  String get twoFactorAuthenticationEnabledSuccessfully =>
      'دو سطحی توثیق کامیابی سے فعال ہو گئی';

  @override
  String get reAuthenticateToDisableMfa =>
      'MFA غیر فعال کرنے کے لیے دوبارہ تصدیق کریں';

  @override
  String get forSecurityPleaseEnterYourPasswordToDisableTwoFactorAuthentication =>
      'سیکیورٹی کے لیے، دو سطحی توثیق غیر فعال کرنے کے لیے اپنا پاس ورڈ درج کریں۔';

  @override
  String get twoFactorAuthenticationDisabledSuccessfully =>
      'دو سطحی توثیق کامیابی سے غیر فعال ہو گئی';

  @override
  String get mfaVerificationFailed => 'MFA کی تصدیق ناکام رہی';

  @override
  String get enterSmsCode => 'SMS کوڈ درج کریں';

  @override
  String get aVerificationCodeWasSentToYourPhoneEndingIn =>
      'ایک تصدیقی کوڈ آپ کے فون پر بھیجا گیا جو ختم ہوتا ہے ';

  @override
  String get enterTheCodeToContinue => 'جاری رکھنے کے لیے کوڈ درج کریں۔';

  @override
  String get errorCompletingMfaReauthSecondFactorRequiredToDisableMfa =>
      'MFA ری تصدیق مکمل کرنے میں خرابی: غیر فعال کرنے کے لیے دوسرا فیکٹر درکار ہے۔';

  @override
  String get failedToVerifyCode => 'کوڈ کی تصدیق میں ناکامی';

  @override
  String get refreshMfaStatus => 'MFA اسٹیٹس ریفریش کریں';

  @override
  String get checkingMfaStatus => 'MFA اسٹیٹس چیک کیا جا رہا ہے...';

  @override
  String get yourAccountIsProtectedWithSmsVerification =>
      'آپ کا اکاؤنٹ SMS تصدیق کے ساتھ محفوظ ہے۔';

  @override
  String get emailVerificationRequired => 'ای میل تصدیق درکار ہے';

  @override
  String get youMustVerifyYourEmailAddressBeforeEnablingTwoFactorAuthentication =>
      'دو سطحی توثیق فعال کرنے سے پہلے آپ کو ای میل ایڈریس کی تصدیق کرنا ہوگی۔';

  @override
  String get aboutTwoFactorAuthentication => 'دو سطحی توثیق کے بارے میں';

  @override
  String get enhancedSecurity => 'بہتر سیکیورٹی';

  @override
  String get addsAnExtraLayerOfProtectionToYourAccountBeyondJustYourPassword =>
      'یہ صرف پاس ورڈ سے زیادہ، آپ کے اکاؤنٹ کے لیے اضافی تحفظ فراہم کرتی ہے۔';

  @override
  String get smsVerification => 'SMS تصدیق';

  @override
  String get receiveVerificationCodesViaSmsToYourRegisteredPhoneNumber =>
      'اپنے رجسٹر شدہ فون نمبر پر SMS کے ذریعے تصدیقی کوڈ حاصل کریں۔';

  @override
  String get secureLogin => 'محفوظ لاگ ان';

  @override
  String get requiredForLoginAfterEnteringYourPasswordCorrectly =>
      'صحیح پاس ورڈ داخل کرنے کے بعد لاگ ان کے لیے درکار ہے۔';

  @override
  String get twoFactorAuthenticationSignificantlyImprovesYourAccountSecurity =>
      'دو سطحی توثیق آپ کے اکاؤنٹ کی سیکیورٹی میں نمایاں اضافہ کرتی ہے۔';

  @override
  String get verifyYourIdentity => 'اپنی شناخت کی تصدیق کریں';

  @override
  String get weSentAVerificationCodeToYourRegisteredPhoneNumberEndingWith =>
      'ہم نے آپ کے رجسٹرڈ فون نمبر کے آخری ہندسوں پر ایک تصدیقی کوڈ بھیجا ہے';

  @override
  String get sendingVerificationCode => 'تصدیقی کوڈ بھیجا جا رہا ہے...';

  @override
  String get thisExtraSecurityStepHelpsProtectYourAccountFromUnauthorizedAccess =>
      'یہ اضافی حفاظتی مرحلہ آپ کے اکاؤنٹ کو غیر مجاز رسائی سے محفوظ رکھتا ہے۔';

  @override
  String get profileSetup => 'پروفائل سیٹ اپ';

  @override
  String get phone => 'فون';

  @override
  String get profileCreatedSuccessfully => 'پروفائل کامیابی سے بنا دیا گیا!';

  @override
  String get usernameAlreadyTaken => 'صارف نام پہلے سے استعمال میں ہے';

  @override
  String get phoneNumberAlreadyRegistered => 'فون نمبر پہلے سے رجسٹرڈ ہے';

  @override
  String get verificationCodeSentToYourNumber =>
      'تصدیقی کوڈ آپ کے نمبر پر بھیجا گیا ہے';

  @override
  String get failedToSendOtp => 'OTP بھیجنے میں ناکامی';

  @override
  String get createAccount => 'اکاؤنٹ بنائیں';

  @override
  String get usernameIsRequired => 'صارف نام درکار ہے';

  @override
  String get usernameMustBeAtLeast4Characters =>
      'صارف نام کم از کم 4 حروف کا ہونا چاہیے';

  @override
  String get pleaseAcceptTheTermsAndConditions =>
      'براہ کرم شرائط و ضوابط قبول کریں';

  @override
  String get yourAccountIsCreatedSelectAPlanToSubscribeAndSetupProfile =>
      'آپ کا اکاؤنٹ بن گیا ہے۔ سبسکرائب کرنے کے لیے ایک پلان منتخب کریں اور پروفائل سیٹ اپ کریں';

  @override
  String get selectedPlan => 'منتخب کردہ پلان';

  @override
  String get changePlan => 'پلان تبدیل کریں';

  @override
  String get manageAccount => 'اکاؤنٹ منظم کریں';

  @override
  String get noUserDataAvailable => 'کوئی صارف ڈیٹا دستیاب نہیں ہے۔';

  @override
  String get subscriptionDetails => 'سبسکرپشن کی تفصیلات';

  @override
  String get activePlan => 'فعال پلان';

  @override
  String get freePlan => 'مفت پلان';

  @override
  String get expiryIn => 'ختم ہونے میں:';

  @override
  String get activatedOn => 'فعال کیا گیا:';

  @override
  String get managePlans => 'پلانز منظم کریں';

  @override
  String get clearCallLog => 'کال لاگ صاف کریں';

  @override
  String get areYouSureYouWantToClearAllCallLogsThisActionCannotBeUndone =>
      'کیا آپ واقعی تمام کال لاگز صاف کرنا چاہتے ہیں؟ یہ عمل واپس نہیں لیا جا سکتا۔';

  @override
  String get clear => 'صاف کریں';

  @override
  String get callLogsClearedSuccessfully =>
      'کال لاگز کامیابی سے صاف کر دیے گئے';

  @override
  String get clearAllLogs => 'تمام لاگز صاف کریں';

  @override
  String get recentLog => 'حالیہ لاگ';

  @override
  String get noHistoryFound => 'کوئی ہسٹری نہیں ملی';

  @override
  String get cannotStartCallGroupNotFound =>
      'کال شروع نہیں ہو سکتی: گروپ نہیں ملا';

  @override
  String get failedToLoadCallLogs => 'کال لاگز لوڈ کرنے میں ناکامی';

  @override
  String get videoOff => 'ویڈیو بند';

  @override
  String get youVideoOff => 'آپ (ویڈیو بند)';

  @override
  String get calling => 'کال کی جا رہی ہے...';

  @override
  String get incomingGroupCall => 'ان کمنگ گروپ کال';

  @override
  String get ringing => 'رِنگ ہو رہی ہے...';

  @override
  String get callEnded => 'کال ختم ہو گئی';

  @override
  String get connecting => 'کنیکٹ کیا جا رہا ہے...';

  @override
  String get participants => 'شرکاء';

  @override
  String get incomingCall => 'ان کمنگ کال...';

  @override
  String get voiceCall => 'آواز کی کال';

  @override
  String get errorAnsweringCall => 'کال وصول کرنے میں خرابی';

  @override
  String get incomingGroupVideoCall => 'ان کمنگ گروپ ویڈیو کال';

  @override
  String get and => 'اور';

  @override
  String get others => 'دیگر';

  @override
  String get errorJoiningCall => 'کال میں شامل ہونے میں خرابی';

  @override
  String get waitingFor => 'انتظار برائے';

  @override
  String get participant => 'شرکت کنندہ';

  @override
  String get incomingVideoCall => 'ان کمنگ ویڈیو کال...';

  @override
  String get callDeclined => 'کال مسترد کر دی گئی';

  @override
  String get callFailed => 'کال ناکام ہوگئی';

  @override
  String get hasBeenInvitedToTheCall => 'کو کال میں مدعو کیا گیا ہے';

  @override
  String get failedToAddParticipant => 'شرکت کنندہ شامل کرنے میں ناکامی';

  @override
  String get addParticipant => 'شرکت کنندہ شامل کریں';

  @override
  String get searchContacts => 'رابطے تلاش کریں...';

  @override
  String get connected => 'منسلک';

  @override
  String get missedCall => 'چھوٹی ہوئی کال';

  @override
  String get messagesClearedOnOffScreen =>
      'اسکرین سے باہر پیغامات صاف کر دیے گئے';

  @override
  String get userNoAvailableForChat => 'صارف چیٹ کے لیے دستیاب نہیں';

  @override
  String get setNickname => 'عرفیت مقرر کریں';

  @override
  String get video => 'ویڈیو';

  @override
  String get pinnedMessages => 'پن کیے گئے پیغامات';

  @override
  String get viewAllPinnedMessages => 'تمام پن کیے گئے پیغامات دیکھیں';

  @override
  String get contactRequestMustBeAcceptedBeforeSendingGifts =>
      'تحفے بھیجنے سے پہلے رابطہ کی درخواست قبول کی جانی چاہیے';

  @override
  String get sendAGift => 'تحفہ بھیجیں';

  @override
  String get unavailable => 'دستیاب نہیں';

  @override
  String get errorLoadingData => 'ڈیٹا لوڈ کرنے میں خرابی';

  @override
  String get customNickname => 'حسبِ منشا عرفیت';

  @override
  String get enterNickname => 'عرفیت درج کریں';

  @override
  String get shareSettings => 'شیئرنگ سیٹنگز';

  @override
  String get allSettings => 'تمام سیٹنگز';

  @override
  String get sharedSettingsWillBeAvailableAfterContactRequestAcceptance =>
      'شیئر شدہ سیٹنگز رابطہ کی درخواست منظور ہونے کے بعد دستیاب ہوں گی';

  @override
  String get coverMessages => 'پیغامات چھپائیں';

  @override
  String get chatSettings => 'چیٹ سیٹنگز';

  @override
  String get deleteUnseenMessages => 'نہ دیکھے گئے پیغامات حذف کریں';

  @override
  String get lockChat => 'چیٹ لاک کریں';

  @override
  String get sharedGifts => 'شیئر شدہ تحائف';

  @override
  String get delete => 'حذف کریں';

  @override
  String get pointsEarnedTillNow => 'اب تک حاصل کردہ پوائنٹس';

  @override
  String get contactRequestMustBeAcceptedBeforeChangingSharedSettings =>
      'شیئر شدہ سیٹنگز میں تبدیلی سے پہلے رابطہ کی درخواست منظور کی جانی چاہیے';

  @override
  String get settingsChangeRequestSentToContact =>
      'سیٹنگز تبدیلی کی درخواست رابطے کو بھیج دی گئی';

  @override
  String get noChangesDetected => 'کوئی تبدیلی نہیں ملی';

  @override
  String get failedToSendSettingsChangeRequest =>
      'سیٹنگز تبدیلی کی درخواست بھیجنے میں ناکامی';

  @override
  String get requestSharedSettings => 'شیئر شدہ سیٹنگز کی درخواست کریں';

  @override
  String get requestChangesToSharedSettings =>
      'شیئر شدہ سیٹنگز میں تبدیلی کی درخواست کریں';

  @override
  String get messageCleanup => 'پیغام کی صفائی';

  @override
  String get wipeMessagesAfter => 'اتنے بعد پیغامات حذف کریں';

  @override
  String get allowTakingScreenshotsOfThisChat =>
      'اس چیٹ کے اسکرین شاٹس لینے کی اجازت دیں';

  @override
  String get allowCopyingMessagesFromThisChat =>
      'اس چیٹ کے پیغامات کاپی کرنے کی اجازت دیں';

  @override
  String get allowForwardingMessagesFromThisChat =>
      'اس چیٹ کے پیغامات آگے بھیجنے کی اجازت دیں';

  @override
  String get allowSharingMessagesFromThisChat =>
      'اس چیٹ کے پیغامات شیئر کرنے کی اجازت دیں';

  @override
  String get allowExportingMessagesFromThisChat =>
      'اس چیٹ کے پیغامات ایکسپورٹ کرنے کی اجازت دیں';

  @override
  String get showMessageDeliveryStatus => 'پیغام کی ترسیل کی حالت دکھائیں';

  @override
  String get mediaContent => 'میڈیا اور مواد';

  @override
  String get allowSavingMediaFromThisChatToGallery =>
      'اس چیٹ سے میڈیا گیلری میں محفوظ کرنے کی اجازت دیں';

  @override
  String get allowCoveringSensitiveMessages =>
      'حساس پیغامات کو چھپانے کی اجازت دیں';

  @override
  String get automaticallyClearMessagesWhenAppGoesToBackground =>
      'جب ایپ بیک گراؤنڈ میں جائے تو خودکار طور پر پیغامات صاف کریں';

  @override
  String get sendingRequest => 'درخواست بھیجی جا رہی ہے...';

  @override
  String get selectWallpaper => 'وال پیپر منتخب کریں';

  @override
  String get wallpaperDeletedSuccessfully =>
      'وال پیپر کامیابی سے حذف کر دیا گیا';

  @override
  String get andReplacedWithNextAvailableWallpaper =>
      'اور اگلا دستیاب وال پیپر لگا دیا گیا';

  @override
  String get andRevertedToDefault => 'اور ڈیفالٹ پر واپس کر دیا گیا';

  @override
  String get failedToDeleteWallpaper => 'وال پیپر حذف کرنے میں ناکامی';

  @override
  String get viewProfile => 'پروفائل دیکھیں';

  @override
  String get sendRequestAgain => 'درخواست دوبارہ بھیجیں';

  @override
  String get waitUntil => 'انتظار کریں جب تک ';

  @override
  String get acceptsYourRequest => 'آپ کی درخواست قبول کرتا ہے';

  @override
  String get userIsNotAvailable => 'صارف دستیاب نہیں ہے';

  @override
  String get wantsToSendYouAMessageWouldYouLikeTo =>
      'آپ کو پیغام بھیجنا چاہتا ہے۔ کیا آپ اجازت دینا چاہتے ہیں؟';

  @override
  String get requestHasBeenSentAgain => 'درخواست دوبارہ بھیج دی گئی ہے';

  @override
  String get failedToSendRequestAgain => 'درخواست دوبارہ بھیجنے میں ناکامی';

  @override
  String get hasRejectedYourRequestToSendAMessage =>
      'نے آپ کی پیغام بھیجنے کی درخواست مسترد کر دی ہے۔';

  @override
  String get youVeBeenInvitedToJoinThisGroupWouldYouLikeToJoin =>
      'آپ کو اس گروپ میں شامل ہونے کی دعوت دی گئی ہے۔ کیا آپ شامل ہونا چاہیں گے؟';

  @override
  String get groupIsMuted => 'گروپ خاموش ہے';

  @override
  String get youLeftThisGroup => 'آپ نے یہ گروپ چھوڑ دیا ہے';

  @override
  String get noGiftsAvailable => 'کوئی تحفے دستیاب نہیں۔';

  @override
  String get failedToSendGift => 'تحفہ بھیجنے میں ناکامی';

  @override
  String get giftHasBeenSent => 'تحفہ بھیج دیا گیا ہے';

  @override
  String get noMedia => 'کوئی میڈیا نہیں';

  @override
  String get photosVideosAndAudioWillAppearHere =>
      'تصاویر، ویڈیوز اور آڈیو یہاں ظاہر ہوں گے';

  @override
  String get noGifts => 'No Gifts';

  @override
  String get giftsSharedInThisChatWillAppearHere =>
      'Gifts shared in this chat will appear here';

  @override
  String get noDocuments => 'کوئی دستاویزات نہیں';

  @override
  String get documentsSharedInThisChatWillAppearHere =>
      'اس چیٹ میں شیئر کی گئی دستاویزات یہاں ظاہر ہوں گی';

  @override
  String get document => 'دستاویز';

  @override
  String get noLinks => 'کوئی لنکس نہیں';

  @override
  String get linksSharedInThisChatWillAppearHere =>
      'اس چیٹ میں شیئر کیے گئے لنکس یہاں ظاہر ہوں گے';

  @override
  String get messageInfo => 'پیغام کی معلومات';

  @override
  String get deliveryStatus => 'ترسیل کی حالت';

  @override
  String get sent => 'بھیجا گیا';

  @override
  String get delivered => 'پہنچایا گیا';

  @override
  String get read => 'پڑھا گیا';

  @override
  String get failed => 'ناکام';

  @override
  String get groupDeliveryStatus => 'گروپ ترسیل کی حالت';

  @override
  String get readBy => 'پڑھا گیا از';

  @override
  String get deliveredTo => 'پہنچایا گیا کو';

  @override
  String get sentTo => 'بھیجا گیا کو';

  @override
  String get time => 'وقت';

  @override
  String get basicGroupStatus => 'بنیادی گروپ حیثیت';

  @override
  String get overallStatus => 'مجموعی حیثیت';

  @override
  String get memberStatuses => 'اراکین کی حیثیت:';

  @override
  String get photo => 'تصویر';

  @override
  String get today => 'آج';

  @override
  String get yesterday => 'کل';

  @override
  String get messageUnpinned => 'پیغام اَن پن کر دیا گیا';

  @override
  String get errorUnpinningMessage => 'پیغام اَن پن کرنے میں خرابی';

  @override
  String get unpinMessage => 'پیغام اَن پن کریں';

  @override
  String get areYouSureYouWantToUnpinThisMessage =>
      'کیا آپ واقعی اس پیغام کو اَن پن کرنا چاہتے ہیں؟';

  @override
  String get unpin => 'اَن پن کریں';

  @override
  String get unpinAllMessages => 'تمام پیغامات اَن پن کریں';

  @override
  String get areYouSureYouWantToUnpinAllMessages =>
      'کیا آپ واقعی تمام پیغامات اَن پن کرنا چاہتے ہیں؟';

  @override
  String get unpinAll => 'سب اَن پن کریں';

  @override
  String get errorLoadingPinnedMessages =>
      'پن کیے گئے پیغامات لوڈ کرنے میں خرابی';

  @override
  String get noPinnedMessages => 'کوئی پن کیے گئے پیغامات نہیں';

  @override
  String get longPressOnAMessageAndSelectPinToPinItHere =>
      'کسی پیغام کو دبا کر رکھیں اور \'پن\' منتخب کریں تاکہ وہ یہاں ظاہر ہو';

  @override
  String get pinned => 'پن کیا گیا';

  @override
  String get allMessagesUnpinned => 'تمام پیغامات اَن پن کر دیے گئے';

  @override
  String get errorUnpinningMessages => 'پیغامات اَن پن کرنے میں خرابی';

  @override
  String get messageUnstarred => 'پیغام اَن اسٹار کر دیا گیا';

  @override
  String get errorUnstarringMessage => 'پیغام اَن اسٹار کرنے میں خرابی';

  @override
  String get unstarMessage => 'پیغام اَن اسٹار کریں';

  @override
  String get areYouSureYouWantToUnstarThisMessage =>
      'کیا آپ واقعی اس پیغام کو اَن اسٹار کرنا چاہتے ہیں؟';

  @override
  String get unstar => 'اَن اسٹار کریں';

  @override
  String get unstarAll => 'سب اَن اسٹار کریں';

  @override
  String get errorLoadingStarredMessages =>
      'اسٹار کیے گئے پیغامات لوڈ کرنے میں خرابی';

  @override
  String get noStarredMessages => 'کوئی اسٹار کیے گئے پیغامات نہیں';

  @override
  String get longPressOnAMessageAndSelectStarToSaveItHere =>
      'کسی پیغام کو دبا کر رکھیں اور \'اسٹار\' منتخب کریں تاکہ وہ یہاں محفوظ ہو';

  @override
  String get starred => 'اسٹار کیا گیا';

  @override
  String get groupChat => 'گروپ چیٹ';

  @override
  String get unstarAllMessages => 'تمام پیغامات اَن اسٹار کریں';

  @override
  String get areYouSureYouWantToUnstarAllMessagesThisActionCannotBeUndone =>
      'کیا آپ واقعی تمام پیغامات اَن اسٹار کرنا چاہتے ہیں؟ یہ عمل واپس نہیں لیا جا سکتا۔';

  @override
  String get allMessagesUnstarred => 'تمام پیغامات اَن اسٹار کر دیے گئے';

  @override
  String get errorUnstarringMessages => 'پیغامات اَن اسٹار کرنے میں خرابی';

  @override
  String get doNotDisturb => 'پریشان نہ کریں';

  @override
  String get lastSeen => 'آخری بار دیکھا گیا';

  @override
  String get typeHere => 'یہاں لکھیں...';

  @override
  String get sendGift => 'تحفہ بھیجیں';

  @override
  String get pleaseLongPressToRecordVoiceNote =>
      'براہ کرم وائس نوٹ ریکارڈ کرنے کے لیے طویل دبائیں';

  @override
  String get wipeMessagesRequestSent =>
      'پیغامات حذف کرنے کی درخواست بھیج دی گئی';

  @override
  String get failedToLoadContactsAndGroups =>
      'رابطے اور گروپ لوڈ کرنے میں ناکامی';

  @override
  String get contactNotFound => 'رابطہ نہیں ملا';

  @override
  String get groupNotFound => 'گروپ نہیں ملا';

  @override
  String get failedToForwardMessage => 'پیغام آگے بھیجنے میں ناکامی';

  @override
  String get messageForwarded => 'پیغام آگے بھیج دیا گیا';

  @override
  String get forwardTo => 'آگے بھیجیں';

  @override
  String get searchContactsAndGroups => 'رابطے اور گروپ تلاش کریں';

  @override
  String get noContactsOrGroupsFound => 'کوئی رابطے یا گروپ نہیں ملے';

  @override
  String get noResultsFound => 'کوئی نتائج نہیں ملے';

  @override
  String get changedFollowingSettings => 'درج ذیل سیٹنگز تبدیل کیں';

  @override
  String get gift => 'تحفہ';

  @override
  String get messagePinned => 'پیغام پن کر دیا گیا';

  @override
  String get messageStarred => 'پیغام اسٹار کر دیا گیا';

  @override
  String get copy => 'کاپی کریں';

  @override
  String get pin => 'پن کریں';

  @override
  String get reply => 'جواب دیں';

  @override
  String get forward => 'آگے بھیجیں';

  @override
  String get star => 'اسٹار کریں';

  @override
  String get deleteForMe => 'میرے لیے حذف کریں';

  @override
  String get messageCopied => 'پیغام کاپی ہو گیا';

  @override
  String get deleteMessage => 'پیغام حذف کریں';

  @override
  String get thisMessageWillBeDeletedFromYourChatOnly =>
      'یہ پیغام صرف آپ کی چیٹ سے حذف کیا جائے گا۔';

  @override
  String get messageDeleted => 'پیغام حذف ہو گیا';

  @override
  String get failedToDeleteMessage => 'پیغام حذف کرنے میں ناکامی';

  @override
  String get deliveryStatusIsDisabledForThisChat =>
      'اس چیٹ کے لیے ترسیل کی حالت غیر فعال ہے';

  @override
  String get youDontHavePermissionToPinMessages =>
      'آپ کو پیغامات پن کرنے کی اجازت نہیں';

  @override
  String get removeThisMessageFromYourChatOnly =>
      'یہ پیغام صرف اپنی چیٹ سے ہٹا دیں';

  @override
  String get deleteForEveryone => 'سب کے لیے حذف کریں؟';

  @override
  String get removeThisMessageForAllGroupMembers =>
      'یہ پیغام تمام گروپ اراکین کے لیے ہٹا دیں';

  @override
  String get removeThisMessageForBothYouAndRecipient =>
      'یہ پیغام آپ اور وصول کنندہ دونوں کے لیے ہٹا دیں';

  @override
  String get thisMessageWillBeDeletedForAllGroupMembersThisActionCannotBeUndone =>
      'یہ پیغام تمام گروپ اراکین کے لیے حذف کر دیا جائے گا۔ یہ عمل واپس نہیں لیا جا سکتا۔';

  @override
  String get messageDeletedForEveryone => 'پیغام سب کے لیے حذف کر دیا گیا';

  @override
  String get failedToDeleteMessageForEveryone =>
      'پیغام سب کے لیے حذف کرنے میں ناکامی';

  @override
  String get thisMessageWillBeDeletedForBothYouAndTheRecipientThisActionCannotBeUndone =>
      'یہ پیغام آپ اور وصول کنندہ دونوں کے لیے حذف کر دیا جائے گا۔ یہ عمل واپس نہیں لیا جا سکتا۔';

  @override
  String get contactInformationNotAvailable => 'رابطے کی معلومات دستیاب نہیں';

  @override
  String get reactions => 'ردعمل';

  @override
  String get choosePhotos => 'تصاویر منتخب کریں';

  @override
  String get cameraPermissionIsRequiredToTakePhotosInIos =>
      'iOS میں تصاویر لینے کے لیے کیمرہ اجازت درکار ہے';

  @override
  String get cameraPermissionIsRequiredToTakePhotos =>
      'تصاویر لینے کے لیے کیمرہ اجازت درکار ہے';

  @override
  String get chooseVideo => 'ویڈیو منتخب کریں';

  @override
  String get recordVideo => 'ویڈیو ریکارڈ کریں';

  @override
  String get cameraPermissionIsRequiredToRecordVideos =>
      'ویڈیو ریکارڈ کرنے کے لیے کیمرہ اجازت درکار ہے';

  @override
  String get searchChatsMessages => 'چیٹس اور پیغامات تلاش کریں';

  @override
  String get typeToSearchChatsOrMessages =>
      'چیٹس یا پیغامات تلاش کرنے کے لیے لکھیں';

  @override
  String get noChatsFound => 'کوئی چیٹس نہیں ملیں';

  @override
  String get errorLoadingConversations => 'مکالمات لوڈ کرنے میں خرابی';

  @override
  String get createNewFilter => 'نیا فلٹر بنائیں';

  @override
  String get customFilter => 'حسبِ منشا فلٹر';

  @override
  String get createAFilterWithSpecificChats => 'مخصوص چیٹس کے ساتھ فلٹر بنائیں';

  @override
  String get fromContactList => 'رابطہ فہرست سے';

  @override
  String get createFilterFromExistingContactList =>
      'موجودہ رابطہ فہرست سے فلٹر بنائیں';

  @override
  String get reorderFilters => 'فلٹرز کی ترتیب بدلیں';

  @override
  String get changeTheOrderOfYourCustomFilters =>
      'اپنے حسبِ منشا فلٹرز کی ترتیب تبدیل کریں';

  @override
  String get editFilter => 'فلٹر میں ترمیم کریں';

  @override
  String get deleteFilter => 'فلٹر حذف کریں';

  @override
  String get areYouSureYouWantToDelete => 'کیا آپ واقعی حذف کرنا چاہتے ہیں؟';

  @override
  String get selectPlan => 'پلان منتخب کریں';

  @override
  String get referralProgram => 'ریفریل پروگرام';

  @override
  String get referralCodeCopied => 'ریفریل کوڈ کاپی کر لیا گیا!';

  @override
  String get youCanAttachUpTo => 'آپ زیادہ سے زیادہ منسلک کر سکتے ہیں';

  @override
  String get saveOrder => 'ترتیب محفوظ کریں';

  @override
  String get errorNavigatingToChat => 'چیٹ پر جانے میں خرابی';

  @override
  String get filterOrderSavedSuccessfully =>
      'فلٹر کی ترتیب کامیابی سے محفوظ کر لی گئی';

  @override
  String get noConversationsFound => 'کوئی مکالمات نہیں ملے';

  @override
  String get pleaseLogIn => 'براہ کرم لاگ ان کریں';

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
  String get hdidView => 'دیکھیں';

  @override
  String get hdidNotSet => 'سیٹ نہیں';

  @override
  String get hdidVerifyDialogTitle => 'پاس ورڈ کی تصدیق کریں';

  @override
  String get hdidVerifyDialogBody =>
      'HDID ظاہر کرنے کے لیے اپنا پاس ورڈ درج کریں';

  @override
  String get hdidPasswordHint => 'پاس ورڈ';

  @override
  String get hdidEnterPasswordValidation => 'پاس ورڈ درج کریں';
}
