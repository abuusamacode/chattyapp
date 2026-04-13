// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get dismiss => 'Ignorer';

  @override
  String get experiencingNetworkIssuesSomeFeaturesMayBeUnavailable =>
      'Problèmes de réseau rencontrés. Certaines fonctionnalités peuvent être indisponibles.';

  @override
  String get storageManagement => 'Gestion du stockage';

  @override
  String get cleanUpTemporaryFilesAndCache =>
      'Nettoyer les fichiers temporaires et le cache';

  @override
  String get lastRun => 'Dernière exécution :';

  @override
  String get lastCleanup => 'Dernier nettoyage';

  @override
  String get orphanedFiles => 'Fichiers orphelins';

  @override
  String get filesNotReferencedInDatabase =>
      'Fichiers non référencés dans la base de données';

  @override
  String get networkCacheAndExpiredFiles => 'Cache réseau et fichiers expirés';

  @override
  String get expiredCache => 'Cache expiré';

  @override
  String get thumbnailsOlderThan30Days => 'Miniatures de plus de 30 jours';

  @override
  String get oldThumbnails => 'Anciennes miniatures';

  @override
  String get filesOlderThan24Hours => 'Fichiers de plus de 24 heures';

  @override
  String get temporaryFiles => 'Fichiers temporaires';

  @override
  String get cleanupCategories => 'Catégories de nettoyage';

  @override
  String get backgroundTasksMayBeDisabledInDeviceSettingsPleaseEnableBackgroundAppRefreshForAutomaticCleanup =>
      'Les tâches en arrière-plan peuvent être désactivées dans les paramètres de l\'appareil. Activez l’actualisation en arrière-plan pour le nettoyage automatique.';

  @override
  String get enabled => 'Activé';

  @override
  String get disabled => 'Désactivé';

  @override
  String get backgroundCleanup => 'Nettoyage en arrière-plan';

  @override
  String get automaticDailyCleanupRunsInTheBackgroundToKeepYourStorageOptimized =>
      'Le nettoyage automatique quotidien s’exécute en arrière-plan pour garder votre stockage optimisé.';

  @override
  String get automaticCleanup => 'Nettoyage automatique';

  @override
  String get nothingToClean => 'Rien à nettoyer';

  @override
  String get cleanNow => 'Nettoyer maintenant';

  @override
  String get manuallyCleanUpTemporaryFilesOldThumbnailsExpiredCacheAndOrphanedFiles =>
      'Nettoyer manuellement les fichiers temporaires, anciennes miniatures, cache expiré et fichiers orphelins.';

  @override
  String get manualCleanup => 'Nettoyage manuel';

  @override
  String get loadingStorageInformation =>
      'Chargement des informations de stockage...';

  @override
  String get totalCleanable => 'Total nettoyable :';

  @override
  String get cacheFiles => 'Fichiers cache';

  @override
  String get storageOverview => 'Aperçu du stockage';

  @override
  String get justNow => 'À l’instant';

  @override
  String get day => 'jour';

  @override
  String get ago => 'il y a';

  @override
  String get hour => 'heure';

  @override
  String get minute => 'minute';

  @override
  String get cancel => 'Annuler';

  @override
  String get online => 'En ligne';

  @override
  String get returnedFromStripe => 'Retourné de Stripe';

  @override
  String get cleanupFailed => 'Échec du nettoyage';

  @override
  String get month => '/mois';

  @override
  String get startingAt => 'À partir de ';

  @override
  String get upgradeAt => 'Mettre à niveau à ';

  @override
  String get downgradeAt => 'Rétrograder à ';

  @override
  String get currentlyActive => 'Actuellement actif';

  @override
  String get tierFreemium => 'Freemium';

  @override
  String get tierStandard => 'Standard';

  @override
  String get tierPremium => 'Premium';

  @override
  String get monthlyLabel => 'Mensuel';

  @override
  String get yearlyLabel => 'Annuel';

  @override
  String get monthlyPeriod => 'Mensuel';

  @override
  String get annualPeriod => 'Annuel';

  @override
  String noProductsAvailableFor(Object title) {
    return 'Aucun produit disponible pour $title';
  }

  @override
  String get stayFlexibleWithAOneMonthCommitment =>
      'Restez flexible avec un engagement d’un mois';

  @override
  String get daysFreeTrialThen => 'jours d’essai gratuit puis';

  @override
  String get monthlyYouCanCancelAnytime =>
      'mensuel. Vous pouvez annuler à tout moment';

  @override
  String get paymentsWillProcessesAfterThisStep =>
      'Les paiements seront traités après cette étape.';

  @override
  String get confirm => 'Confirmer';

  @override
  String get subscriptionPlan => 'Plan d’abonnement';

  @override
  String get unableToLoadPlansPleaseTryAgainLater =>
      'Impossible de charger les plans. Réessayez plus tard.';

  @override
  String get paymentComplete => 'Paiement terminé';

  @override
  String get setupProfile => 'Configurer le profil';

  @override
  String get goToHome => 'Aller à l’accueil';

  @override
  String get failedToSubscribe => 'Échec de l’abonnement';

  @override
  String get noSubscriptionTiersAvailable =>
      'Aucun niveau d’abonnement disponible.';

  @override
  String get comparePlan => 'Comparer le plan';

  @override
  String get loginOrSignupToSubscribeToAnyPlan =>
      'Connectez-vous ou inscrivez-vous pour vous abonner à un plan';

  @override
  String get noActiveSubscriptionFoundToRestore =>
      'Aucun abonnement actif trouvé à restaurer.';

  @override
  String get restoredPurchases => 'Achats restaurés';

  @override
  String get restoreFailed => 'Échec de la restauration';

  @override
  String get restore => 'Restaurer';

  @override
  String get chooseBillingPeriod => 'Choisir la période de facturation';

  @override
  String get purchaseFailedPleaseTryAgain =>
      'Achat échoué. Veuillez réessayer.';

  @override
  String get yearlyPricingPlansSave20 => 'Plans annuels - Économisez 20 % 🎉';

  @override
  String get monthlyPricingPlansBestValueWithStandard =>
      'Plans mensuels - Meilleur rapport qualité-prix 🔥';

  @override
  String get unlimited => 'Illimité';

  @override
  String get receiveOnly => 'Réception uniquement';

  @override
  String get sendReceiveHighValue => 'Envoyer et recevoir (valeur élevée)';

  @override
  String get sendReceiveMediumValue => 'Envoyer et recevoir (valeur moyenne)';

  @override
  String get fullCustomization => 'Personnalisation complète';

  @override
  String get limitedOptions => 'Options limitées';

  @override
  String get notAvailable => 'Non disponible';

  @override
  String get notSpecified => 'Non spécifié';

  @override
  String get prioritySupport => 'Support prioritaire';

  @override
  String get limitedPrioritySupport => 'Support prioritaire limité';

  @override
  String get standardSupport => 'Support standard';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get allContests => 'Tous les concours';

  @override
  String get dailyWeekly => 'Quotidien et hebdomadaire';

  @override
  String get dailyLowPrizes => 'Quotidien (petits prix)';

  @override
  String get noSubscriptionDataAvailableConnectToTheInternetToSync =>
      'Aucune donnée d’abonnement disponible. Connectez-vous à Internet pour synchroniser.';

  @override
  String get included => 'Inclus';

  @override
  String get endToEndEncryption => 'Chiffrement de bout en bout';

  @override
  String get noAdsDataSharing => 'Pas de publicité ni de partage de données';

  @override
  String get themesStickers => 'Thèmes et autocollants';

  @override
  String get groupChats => 'Discussions de groupe';

  @override
  String get voiceVideoCalls => 'Appels vocaux et vidéo';

  @override
  String get cloudBackup => 'Sauvegarde cloud';

  @override
  String get exclusiveRewards => 'Récompenses exclusives';

  @override
  String get features => 'Fonctionnalités';

  @override
  String get price => 'Prix';

  @override
  String get yearlyPrice => 'Prix annuel';

  @override
  String get nA => 'N/D';

  @override
  String get fileUploadNlimit => 'Limite de téléchargement\\nde fichiers';

  @override
  String get messagesNmonth => 'Messages /\\nmois';

  @override
  String get callMinutesNmonth => 'Minutes d’appel /\\nmois';

  @override
  String get videoMinutesNmonth => 'Minutes vidéo /\\nmois';

  @override
  String get downloadQuota => 'Quota de téléchargement';

  @override
  String get storageNquota => 'Quota de\\nstockage';

  @override
  String get devicesAllowed => 'Appareils autorisés';

  @override
  String get monthlyReferrals => 'Parrainages mensuels';

  @override
  String get contestAccess => 'Accès aux concours';

  @override
  String get monthlyEarningsCap => 'Plafond mensuel de gains';

  @override
  String get withdrawalPolicy => 'Politique de retrait';

  @override
  String get giftAccess => 'Accès aux cadeaux';

  @override
  String get customization => 'Personnalisation';

  @override
  String get supportLevel => 'Niveau de support';

  @override
  String get earlyAccess => 'Accès anticipé';

  @override
  String get get => 'Obtenir';

  @override
  String get buyNow => 'Acheter maintenant';

  @override
  String get buyPoints => 'Acheter des points';

  @override
  String get unableToLoadPointsPleaseTryAgainLater =>
      'Impossible de charger les points. Réessayez plus tard.';

  @override
  String get points => 'Points';

  @override
  String get noPointsPackagesAvailable => 'Aucun forfait de points disponible';

  @override
  String get purchase => 'Achat';

  @override
  String get tfor => 'pour';

  @override
  String get chatsThatTickYourPrivacyAndSecurityConcerns =>
      'Discussions respectant vos préoccupations de confidentialité et de sécurité';

  @override
  String get purchased => 'Acheté';

  @override
  String get getStarted => 'Commencer';

  @override
  String get next => 'Suivant';

  @override
  String get skip => 'Ignorer';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllAsRead => 'Tout marquer comme lu';

  @override
  String get clearAll => 'Tout effacer';

  @override
  String get youAreAllSet => 'Tout est prêt';

  @override
  String get errorLoadingNotifications =>
      'Erreur lors du chargement des notifications';

  @override
  String get colorScheme => 'Schéma de couleurs';

  @override
  String get darkTheme => 'Thème sombre';

  @override
  String get lightTheme => 'Thème clair';

  @override
  String get followSystemTheme => 'Suivre le thème du système';

  @override
  String get systemDefault => 'Valeur par défaut du système';

  @override
  String get themeMode => 'Mode de thème';

  @override
  String get themes => 'Thèmes';

  @override
  String get createNewList => '+ Créer une nouvelle liste';

  @override
  String get contacts => 'Contacts';

  @override
  String get createContactList => 'Créer une liste de contacts';

  @override
  String get listName => 'Nom de la liste';

  @override
  String get enterListName => 'Entrez le nom de la liste';

  @override
  String get youCanAddContactsToThisListLaterFromYourContactsPage =>
      'Vous pouvez ajouter des contacts à cette liste plus tard depuis votre page de contacts.';

  @override
  String get create => 'Créer';

  @override
  String get pleaseEnterAListName => 'Veuillez entrer un nom de liste';

  @override
  String get aListWithThisNameAlreadyExists =>
      'Une liste portant ce nom existe déjà';

  @override
  String get contactList => 'Liste de contacts';

  @override
  String get createdSuccessfully => 'créée avec succès';

  @override
  String get failedToCreateContactList =>
      'Échec de la création de la liste de contacts';

  @override
  String get chooseWhichContactListsCanSeeYourStatusOthersWillSeeYouAsInvisible =>
      'Choisissez quelles listes de contacts peuvent voir votre statut. Les autres vous verront comme invisible.';

  @override
  String get applyStatus => 'Appliquer le statut';

  @override
  String get statusUpdatedSuccessfully => 'Statut mis à jour avec succès';

  @override
  String get failedToUpdateStatus => 'Échec de la mise à jour du statut';

  @override
  String get minutesAgo => 'il y a quelques minutes';

  @override
  String get hoursAgo => 'il y a quelques heures';

  @override
  String get visibilityStatus => 'Statut de visibilité';

  @override
  String get currentStatus => 'Statut actuel';

  @override
  String get visibleTo => 'Visible pour';

  @override
  String get lastUpdated => 'Dernière mise à jour';

  @override
  String get selectStatus => 'Sélectionner le statut';

  @override
  String get automaticallyUpdatesBasedOnYourActivity =>
      'Se met automatiquement à jour selon votre activité';

  @override
  String get othersWillSeeYouAsBusy => 'Les autres vous verront comme occupé';

  @override
  String get othersWillSeeYouAsOffline =>
      'Les autres vous verront comme hors ligne';

  @override
  String get createList => 'Créer une liste';

  @override
  String get listA => 'Liste A';

  @override
  String get myContacts => 'Mes contacts';

  @override
  String get systemGeneratedVisibility => 'Visibilité générée par le système';

  @override
  String get yourAutomaticVisibilityBasedOneUse =>
      'Votre visibilité automatique basée sur l’utilisation';

  @override
  String get offline => 'Hors ligne';

  @override
  String get away => 'Absent';

  @override
  String get failedToUpdateFontSize =>
      'Échec de la mise à jour de la taille de police';

  @override
  String get fontSizeUpdatedForAllChats =>
      'Taille de police mise à jour pour toutes les discussions';

  @override
  String get fontSize => 'Taille de police';

  @override
  String get wallpaper => 'Fond d’écran';

  @override
  String get failedToUpdateWallpaper =>
      'Échec de la mise à jour du fond d’écran';

  @override
  String get wallpaperUpdatedForAllChats =>
      'Fond d’écran mis à jour pour toutes les discussions';

  @override
  String get manageChats => 'Gérer les discussions';

  @override
  String get friendsOfFriends => 'Amis des amis';

  @override
  String get allUsers => 'Tous les utilisateurs';

  @override
  String get failedToUpdateSetting => 'Échec de la mise à jour du paramètre';

  @override
  String get contactRequestSettingUpdated =>
      'Paramètre de demande de contact mis à jour';

  @override
  String get loading => 'Chargement...';

  @override
  String get allowContactRequestsFrom => 'Autoriser les demandes de contact de';

  @override
  String get failedToLoadPhoneSetting =>
      'Échec du chargement du paramètre de téléphone';

  @override
  String get failedToUpdatePhoneLookupSetting =>
      'Échec de la mise à jour du paramètre de recherche téléphonique';

  @override
  String get phoneLookupSettingUpdated =>
      'Paramètre de recherche téléphonique mis à jour';

  @override
  String get withPhone => 'Avec téléphone';

  @override
  String get failedToLoadEmailSetting =>
      'Échec du chargement du paramètre d’e-mail';

  @override
  String get failedToUpdateEmailLookupSetting =>
      'Échec de la mise à jour du paramètre de recherche d’e-mail';

  @override
  String get emailLookupSettingUpdated =>
      'Paramètre de recherche d’e-mail mis à jour';

  @override
  String get withEmail => 'Avec e-mail';

  @override
  String get peopleCanFindYouWith => 'Les gens peuvent vous trouver avec';

  @override
  String get contactLookupSettings => 'Paramètres de recherche de contacts';

  @override
  String get processing => 'Traitement...';

  @override
  String get logoutAllSessions => 'Déconnexion de toutes les sessions';

  @override
  String get thisActionCannotBeUndoneMakeSureYouHaveAccessToYourLoginCredentialsBeforeProceeding =>
      'Cette action est irréversible. Assurez-vous d’avoir accès à vos identifiants avant de continuer.';

  @override
  String get importantNotice => 'Avis important';

  @override
  String get theLogoutTakesEffectImmediatelyAcrossAllYourDevices =>
      'La déconnexion prend effet immédiatement sur tous vos appareils.';

  @override
  String get immediateEffect => 'Effet immédiat';

  @override
  String get reAuthenticationRequired => 'Ré-authentification requise';

  @override
  String get youWillNeedToLogInAgainOnAnyDeviceYouWantToUse =>
      'Vous devrez vous reconnecter sur chaque appareil que vous souhaitez utiliser.';

  @override
  String get allActiveAuthenticationTokensWillBeInvalidatedAndCannotBeUsedAgain =>
      'Tous les jetons d’authentification actifs seront invalidés et ne pourront plus être utilisés.';

  @override
  String get sessionSecurity => 'Sécurité de session';

  @override
  String get youWillBeSignedOutFromAllDevicesIncludingPhonesTabletsAndComputers =>
      'Vous serez déconnecté de tous les appareils, y compris les téléphones, tablettes et ordinateurs.';

  @override
  String get allDevicesLoggedOut => 'Tous les appareils déconnectés';

  @override
  String get whatHappensWhenYouLogoutAllSessions =>
      'Que se passe-t-il lorsque vous vous déconnectez de toutes les sessions';

  @override
  String get localSessionWillBeTerminatedWithEnhancedSecurityMeasures =>
      'La session locale sera terminée avec des mesures de sécurité renforcées.';

  @override
  String get allSessionsWillBeTerminatedAcrossAllDevicesUsingFirebaseSOfficialSessionManagement =>
      'Toutes les sessions seront terminées sur tous les appareils via la gestion officielle des sessions Firebase.';

  @override
  String get enhancedLocalSecurity => 'Sécurité locale renforcée';

  @override
  String get maximumSecurityAvailable => 'Sécurité maximale disponible';

  @override
  String get thisActionWillLogYouOutFromAllDevicesWhereYouReCurrentlySignedInIncludingThisOneAllActiveSessionsWillBeTerminatedImmediately =>
      'Cette action vous déconnectera de tous les appareils où vous êtes connecté, y compris celui-ci. Toutes les sessions actives seront immédiatement terminées.';

  @override
  String get terminateAllActiveSessions =>
      'Terminer toutes les sessions actives';

  @override
  String get logoutFromAllDevices => 'Se déconnecter de tous les appareils';

  @override
  String get logoutOfAllSessions => 'Se déconnecter de toutes les sessions';

  @override
  String get successfullyLoggedOutWithEnhancedLocalSecurityMeasures =>
      'Déconnexion réussie avec mesures de sécurité locales renforcées';

  @override
  String get usingEnhancedLocalSecurityMeasuresCloudFunctionNotAvailable =>
      'Utilisation des mesures de sécurité locales renforcées (fonction cloud non disponible)';

  @override
  String get successfullyLoggedOutFromAllSessionsAcrossAllDevices =>
      'Déconnexion réussie de toutes les sessions sur tous les appareils';

  @override
  String get logoutAll => 'Tout déconnecter';

  @override
  String get thisActionCannotBeUndone => 'Cette action est irréversible';

  @override
  String get thisWillTerminateAllActiveSessionsAcrossAllYourDevicesIncludingThisOneYouWillNeedToLogInAgainOnAllDevices =>
      'Cela mettra fin à toutes les sessions actives sur vos appareils, y compris celui-ci. Vous devrez vous reconnecter sur tous les appareils.';

  @override
  String get areYouSureYouWantToLogOutFromAllDevices =>
      'Êtes-vous sûr de vouloir vous déconnecter de tous les appareils ?';

  @override
  String get logoutFromAllSessions => 'Se déconnecter de toutes les sessions';

  @override
  String get youRecentlyLoggedOutFromAllSessions =>
      'Vous vous êtes récemment déconnecté de toutes les sessions';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get verifyPassword => 'Vérifier le mot de passe';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get pleaseConfirmYourNewPassword =>
      'Veuillez confirmer votre nouveau mot de passe';

  @override
  String get confirmNewPassword => 'Confirmer le nouveau mot de passe';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get enterYourNewPassword => 'Entrez votre nouveau mot de passe';

  @override
  String get resendCode => 'Renvoyer le code';

  @override
  String get youCanRequestANewCode => 'Vous pouvez demander un nouveau code';

  @override
  String get codeSentTo => 'Code envoyé à';

  @override
  String get enterTheVerificationCodeSentToYourPhone =>
      'Entrez le code de vérification envoyé sur votre téléphone';

  @override
  String get twoFactorAuthentication => 'Authentification à deux facteurs';

  @override
  String get currentPasswordIsRequired => 'Le mot de passe actuel est requis';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get pleaseEnterYourCurrentPasswordToContinue =>
      'Veuillez entrer votre mot de passe actuel pour continuer';

  @override
  String get ok => 'OK';

  @override
  String get yourPasswordHasBeenChangedSuccessfully =>
      'Votre mot de passe a été changé avec succès !';

  @override
  String get success => 'Succès';

  @override
  String get unexpectedMfaRequirementPleaseTryAgain =>
      'Exigence MFA inattendue. Veuillez réessayer.';

  @override
  String get pleaseWait => 'Veuillez patienter ';

  @override
  String get beforeRequestingANewCode => 'avant de demander un nouveau code';

  @override
  String get mfaVerificationSuccessful => 'Vérification MFA réussie';

  @override
  String get pleaseRequestANewCode => 'Veuillez demander un nouveau code';

  @override
  String get verificationCodeSentToYourPhone =>
      'Code de vérification envoyé à votre téléphone';

  @override
  String get done => 'Terminé';

  @override
  String get wohooYourMoneyIsOnTheWay => 'Hourra ! Votre argent est en route';

  @override
  String get withdrawRequested => 'Retrait demandé !';

  @override
  String get insufficientWithdrawablePoints => 'Points retirables insuffisants';

  @override
  String get maximumWithdrawalAmountIs => 'Le montant maximal de retrait est';

  @override
  String get perTransaction => 'par transaction';

  @override
  String get youNeedAtLeast => 'Vous avez besoin d’au moins';

  @override
  String get pointsToWithdraw => 'points à retirer';

  @override
  String get minimumWithdrawThresholdIs => 'Le seuil minimum de retrait est';

  @override
  String get pleaseEnterValidPointsToWithdraw =>
      'Veuillez entrer un nombre de points valide à retirer';

  @override
  String get withdrawNow => 'Retirer maintenant';

  @override
  String get remainingEarned => 'Restant (Gagné) :';

  @override
  String get pointsToMoneyRate => 'Taux points/argent :';

  @override
  String get youWillReceive => 'Vous recevrez';

  @override
  String get withdrawPoints => 'Points à retirer :';

  @override
  String get maxFrequency => 'Fréquence maximale :';

  @override
  String get maxPerWithdrawal => 'Maximum par retrait :';

  @override
  String get minThreshold => 'Seuil minimum :';

  @override
  String get yourWithdrawalPolicy => 'Votre politique de retrait :';

  @override
  String get availableEarned => 'Disponible (Gagné) :';

  @override
  String get stripeHostsYourPayoutDetailsUseTheButtonAboveToUpdateBankAccountAddressOrIdentityDocuments =>
      'Stripe héberge vos informations de paiement. Utilisez le bouton ci-dessus pour mettre à jour votre compte bancaire, adresse ou documents d’identité.';

  @override
  String get changePayoutDetails => 'Modifier les détails de paiement';

  @override
  String get setUpWithStripe => 'Configurer avec Stripe';

  @override
  String get requirementsDue => 'Exigences dues';

  @override
  String get incomplete => 'Incomplet';

  @override
  String get detailsSubmitted => 'Détails soumis';

  @override
  String get payoutsEnabled => 'Paiements activés';

  @override
  String get stripeConnectAccount => 'Compte Stripe Connect';

  @override
  String get withdrawTo => 'Retirer vers';

  @override
  String get noWithdrawalsYet => 'Aucun retrait pour le moment.';

  @override
  String get noRewardHistoryFound => 'Aucun historique de récompenses trouvé.';

  @override
  String get title => 'Titre';

  @override
  String get withdrawalsHistory => 'Historique des retraits';

  @override
  String get rewardsHistory => 'Historique des récompenses';

  @override
  String get purchasedNonWithdrawable => 'Acheté (Non retirable)';

  @override
  String get earnedWithdrawable => 'Gagné (Retirable)';

  @override
  String get totalPoints => 'Total de points :';

  @override
  String get withdraw => 'Retirer';

  @override
  String get rearwardsWithdrawals => 'Récompenses et retraits';

  @override
  String get payoutFailed => 'Échec du paiement';

  @override
  String get withdrawalNotAllowed => 'Retrait non autorisé';

  @override
  String get failedToOpenUpdateLink =>
      'Échec de l’ouverture du lien de mise à jour';

  @override
  String get unableToOpenStripeOnboarding =>
      'Impossible d’ouvrir l’inscription Stripe';

  @override
  String get manageYourPayoutDetailsOnStripe =>
      'Gérer vos détails de paiement sur Stripe';

  @override
  String get setUpPayoutsWithStripe => 'Configurer les paiements avec Stripe';

  @override
  String get connectYourAccountWithStripeToSecurelyReceivePayoutsWeUseStripeConnectExpress =>
      'Connectez votre compte à Stripe pour recevoir vos paiements en toute sécurité. Nous utilisons Stripe Connect Express.';

  @override
  String get setUpStripeToReceivePayouts =>
      'Configurer Stripe pour recevoir les paiements';

  @override
  String get continueOnboarding => 'Continuer l’inscription';

  @override
  String get refresh => 'Actualiser';

  @override
  String get payoutMethod => 'Méthode de paiement';

  @override
  String get failedToStartOnboarding => 'Échec du démarrage de l’inscription';

  @override
  String get unableToOpenLink => 'Impossible d’ouvrir le lien';

  @override
  String get failedToLoadStripeStatus => 'Échec du chargement du statut Stripe';

  @override
  String get participated => 'A participé';

  @override
  String get worldRank => 'Classement mondial';

  @override
  String get contestWin => 'Victoire de concours';

  @override
  String get pointsTillDate => 'Points à ce jour';

  @override
  String get verified => 'Vérifié';

  @override
  String get verifyNowRefresh => 'Vérifier maintenant / Actualiser';

  @override
  String get email => 'Email';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get addBio => 'Ajouter une bio';

  @override
  String get bio => 'Bio';

  @override
  String get addAddress => 'Ajouter une adresse';

  @override
  String get address => 'Adresse';

  @override
  String get noGenderSelected => 'Aucun genre sélectionné';

  @override
  String get gender => 'Genre';

  @override
  String get ddMmYyyy => 'JJ/MM/AAAA';

  @override
  String get dob => 'Date de naissance';

  @override
  String get username => 'Nom d’utilisateur';

  @override
  String get myProfile => 'Mon profil';

  @override
  String get save => 'Enregistrer';

  @override
  String get preferNoToSay => 'Préfère ne pas dire';

  @override
  String get female => 'Femme';

  @override
  String get male => 'Homme';

  @override
  String get emailAddress => 'Adresse e-mail';

  @override
  String get fullName => 'Nom complet';

  @override
  String get tooManyRequestsPleaseTryAgainLater =>
      'Trop de requêtes. Veuillez réessayer plus tard.';

  @override
  String get userAccountNotFound => 'Compte utilisateur non trouvé';

  @override
  String get pleaseTryAgainRecentLoginRequiredForSecurity =>
      'Veuillez réessayer. Une connexion récente est requise pour des raisons de sécurité.';

  @override
  String get invalidEmailAddress => 'Adresse e-mail invalide';

  @override
  String get emailAlreadyInUseByAnotherAccount =>
      'Adresse e-mail déjà utilisée par un autre compte';

  @override
  String get errorUpdatingProfile => 'Erreur lors de la mise à jour du profil';

  @override
  String get emailUpdateCancelled => 'Mise à jour de l’e-mail annulée';

  @override
  String get password => 'Mot de passe';

  @override
  String get forSecurityReasonsPleaseEnterYourPasswordToUpdateYourEmailAddress =>
      'Pour des raisons de sécurité, veuillez entrer votre mot de passe pour mettre à jour votre adresse e-mail.';

  @override
  String get reauthenticationRequired => 'Réauthentification requise';

  @override
  String get failedToSaveProfile => 'Échec de l’enregistrement du profil';

  @override
  String get profileUpdatedSuccessfully => 'Profil mis à jour avec succès';

  @override
  String get errorSelectingImage => 'Erreur lors de la sélection de l’image';

  @override
  String get failedToUploadWallpaper =>
      'Échec du téléchargement du fond d’écran';

  @override
  String get wallpaperUploadedSuccessfully =>
      'Fond d’écran téléchargé avec succès';

  @override
  String get failedToLoadWallpapers => 'Échec du chargement des fonds d’écran';

  @override
  String get noDefaultWallpapersAvailable =>
      'Aucun fond d’écran par défaut disponible';

  @override
  String get defaultWallpapers => 'Fonds d’écran par défaut';

  @override
  String get recentWallpapers => 'Fonds d’écran récents';

  @override
  String get joinMeOnChattickSecurePrivateMessaging =>
      'Rejoignez-moi sur Chattick - messagerie sécurisée et privée !';

  @override
  String get yourReferralCode => 'Votre code de parrainage';

  @override
  String get copyCode => 'Copier le code';

  @override
  String get shareLink => 'Partager le lien';

  @override
  String get totalEarnings => 'Gains totaux';

  @override
  String get referrals => 'Parrainages';

  @override
  String get howItWorks => 'Comment ça marche';

  @override
  String get shareYourLink => 'Partagez votre lien';

  @override
  String get sendYourUniqueReferralLinkToFriends =>
      'Envoyez votre lien de parrainage unique à vos amis';

  @override
  String get theySignUp => 'Ils s’inscrivent';

  @override
  String get yourFriendsDownloadAndRegisterUsingYourLink =>
      'Vos amis téléchargent et s’inscrivent en utilisant votre lien';

  @override
  String get earnRewards => 'Gagnez des récompenses';

  @override
  String get getRewardedWhenYourFriendsMakePurchases =>
      'Soyez récompensé lorsque vos amis effectuent des achats';

  @override
  String get noReferralsYet => 'Aucun parrainage pour le moment';

  @override
  String get shareYourReferralLinkToStartEarning =>
      'Partagez votre lien de parrainage pour commencer à gagner !';

  @override
  String get yourReferrals => 'Vos parrainages';

  @override
  String get unknownDate => 'Date inconnue';

  @override
  String get joined => 'Rejoint';

  @override
  String get earned => 'gagné';

  @override
  String get failedToLoadStats => 'Échec du chargement des statistiques';

  @override
  String get uploadFromGallery => 'Téléverser depuis la galerie';

  @override
  String get wallpaperOptions => 'Options de fond d’écran';

  @override
  String get noWallpaperSelected => 'Aucun fond d’écran sélectionné';

  @override
  String get selectGroupWallpaper => 'Sélectionner le fond d’écran du groupe';

  @override
  String get clearMessagesOnScreenOff =>
      'Effacer les messages lorsque l’écran est éteint';

  @override
  String get deleteUnsentMessages => 'Supprimer les messages non envoyés';

  @override
  String get deleteSeenMessages => 'Supprimer les messages lus';

  @override
  String get messageDisappearing => 'Disparition des messages';

  @override
  String get sendInvitations => 'Envoyer des invitations';

  @override
  String get shareLinks => 'Partager des liens';

  @override
  String get fileSharing => 'Partage de fichiers';

  @override
  String get videoCalls => 'Appels vidéo';

  @override
  String get audioCalls => 'Appels audio';

  @override
  String get sendMessages => 'Envoyer des messages';

  @override
  String get configureGroupMemberPermissions =>
      'Configurer les permissions des membres du groupe';

  @override
  String get groupPermissions => 'Permissions du groupe';

  @override
  String get recording => 'Enregistrement...';

  @override
  String get onlyAdminsCanStartVoiceCalls =>
      'Seuls les administrateurs peuvent lancer des appels vocaux';

  @override
  String get cannotStartVoiceCallNoNetworkConnection =>
      'Impossible de lancer un appel vocal : pas de connexion réseau';

  @override
  String get onlyAdminsCanStartVideoCalls =>
      'Seuls les administrateurs peuvent lancer des appels vidéo';

  @override
  String get cannotStartVideoCallNoNetworkConnection =>
      'Impossible de lancer un appel vidéo : pas de connexion réseau';

  @override
  String get acceptedGroupSettings => 'paramètres de groupe acceptés';

  @override
  String get rejectedGroupSettings => 'paramètres de groupe rejetés';

  @override
  String get screenshots => 'Captures d’écran';

  @override
  String get messageCopy => 'Copie de message';

  @override
  String get messageForwarding => 'Transfert de message';

  @override
  String get messageSharing => 'Partage de message';

  @override
  String get messageExport => 'Exportation de message';

  @override
  String get messageDeliveryStatus => 'Statut de livraison du message';

  @override
  String get saveMediaToGallery => 'Enregistrer le média dans la galerie';

  @override
  String get wantsToChangeGroupSetting =>
      'souhaite modifier le paramètre du groupe';

  @override
  String get wantToChangeFollowingGroupSettings =>
      'souhaite modifier les paramètres de groupe suivants';

  @override
  String get groupMembersMembercount => '\'Membres du groupe :\' \$memberCount';

  @override
  String get groupMembers => 'Membres du groupe :';

  @override
  String get updateSettings => 'Mettre à jour les paramètres';

  @override
  String get requestChanges => 'Demander des modifications';

  @override
  String get updating => 'Mise à jour...';

  @override
  String get sendingRequests => 'Envoi des demandes...';

  @override
  String get allowSavingMediaFromThisGroupChatToGallery =>
      'Autoriser l’enregistrement des médias de ce groupe dans la galerie';

  @override
  String get showMessageDeliveryStatusInThisGroupChat =>
      'Afficher le statut de livraison des messages dans ce groupe';

  @override
  String get allowExportingMessagesFromThisGroupChat =>
      'Autoriser l’exportation des messages de ce groupe';

  @override
  String get allowSharingMessagesFromThisGroupChat =>
      'Autoriser le partage des messages de ce groupe';

  @override
  String get allowForwardingMessagesFromThisGroupChat =>
      'Autoriser le transfert des messages de ce groupe';

  @override
  String get allowCopyingMessagesFromThisGroupChat =>
      'Autoriser la copie des messages de ce groupe';

  @override
  String get allowTakingScreenshotsOfThisGroupChat =>
      'Autoriser les captures d’écran de ce groupe';

  @override
  String get privacySecurity => 'Confidentialité et sécurité';

  @override
  String get youCanRequestChangesToTheseSettingsGroupAdminsWillReviewAndApproveYourRequests =>
      'Vous pouvez demander des modifications à ces paramètres. Les administrateurs du groupe examineront et approuveront vos demandes.';

  @override
  String get admin => 'Administrateur';

  @override
  String get member => 'Membre';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get groupSharedSettings => 'Paramètres partagés du groupe';

  @override
  String get areYouSureYouWantToResetAllSharedSettingsToTheirDefaultValues =>
      'Êtes-vous sûr de vouloir réinitialiser tous les paramètres partagés à leurs valeurs par défaut ?';

  @override
  String get resetToDefaults => 'Réinitialiser par défaut';

  @override
  String get failedToUpdateSharedSettings =>
      'Échec de la mise à jour des paramètres partagés';

  @override
  String get settingsChangeRequestsSentToGroupAdmins =>
      'Demandes de modification des paramètres envoyées aux administrateurs du groupe';

  @override
  String get sharedSettingsUpdatedSuccessfully =>
      'Paramètres partagés mis à jour avec succès';

  @override
  String get youHaveLeftTheGroup => 'Vous avez quitté le groupe';

  @override
  String get failedToSendLeaveNotificationError =>
      'Échec de l’envoi de la notification de départ : \$error';

  @override
  String get leftTheGroup => 'a quitté le groupe';

  @override
  String get leave => 'Quitter';

  @override
  String get areYouSureYouWantToLeaveTheGroup =>
      'Êtes-vous sûr de vouloir quitter le groupe ?';

  @override
  String get leaveGroup => 'Quitter le groupe';

  @override
  String get asTheOnlyAdminYouCannotLeaveTheGroupPleaseAppointANewAdminFirst =>
      'En tant qu’unique administrateur, vous ne pouvez pas quitter le groupe. Veuillez d’abord nommer un nouvel administrateur.';

  @override
  String get muteMessages => 'Mettre les messages en sourdine';

  @override
  String get muteVideoCalls => 'Mettre les appels vidéo en sourdine';

  @override
  String get muteVoiceCalls => 'Mettre les appels vocaux en sourdine';

  @override
  String get select => 'Sélectionner';

  @override
  String get customGroupSettings => 'Paramètres personnalisés du groupe';

  @override
  String get manage => 'Gérer';

  @override
  String get clearMessagesOffScreen => 'Effacer les messages (hors écran)';

  @override
  String get sendGroupInvitation => 'Envoyer une invitation de groupe';

  @override
  String get allowLinks => 'Autoriser les liens';

  @override
  String get allowVideoCalls => 'Autoriser les appels vidéo';

  @override
  String get allowAudioCalls => 'Autoriser les appels audio';

  @override
  String get allowMessages => 'Autoriser les messages';

  @override
  String get isNowAnAdmin => 'est maintenant administrateur';

  @override
  String get anAdmin => 'un administrateur ?';

  @override
  String get made => 'fait';

  @override
  String get makeAdmin => 'Nommer administrateur';

  @override
  String get areYouSureYouWantToMake => 'Êtes-vous sûr de vouloir nommer';

  @override
  String get hasBeenRemovedFromTheGroup => 'a été retiré du groupe';

  @override
  String get removed => 'retiré';

  @override
  String get fromGroup => 'du groupe';

  @override
  String get remove => 'Supprimer';

  @override
  String get areYouSureYouWantToRemove => 'Êtes-vous sûr de vouloir supprimer';

  @override
  String get fromTheGroup => 'du groupe ?';

  @override
  String get removeMember => 'Supprimer le membre';

  @override
  String get reportGroup => 'Signaler le groupe';

  @override
  String get viewAll => 'Voir tout';

  @override
  String get searchMembers => 'Rechercher des membres';

  @override
  String get addMembers => 'Ajouter des membres';

  @override
  String get members => 'Membres';

  @override
  String get mediaLinksAndDocs => 'Médias, liens et documents';

  @override
  String get cannotStartVideoCallNoInternetConnection =>
      'Impossible de démarrer l\'appel vidéo : pas de connexion Internet';

  @override
  String get audio => 'Audio';

  @override
  String get cannotStartVoiceCallNoInternetConnection =>
      'Impossible de démarrer l\'appel vocal : pas de connexion Internet';

  @override
  String get addMember => 'Ajouter un membre';

  @override
  String get onlyAdminsCanAddMembers =>
      'Seuls les administrateurs peuvent ajouter des membres';

  @override
  String get noDescription => 'Aucune description';

  @override
  String get editGroupProfile => 'Modifier le profil du groupe';

  @override
  String get groupInfo => 'Informations sur le groupe';

  @override
  String get failedToLeaveGroup => 'Échec de la sortie du groupe';

  @override
  String get youHaveDeclinedTheGroupInvitation =>
      'Vous avez refusé l\'invitation au groupe';

  @override
  String get error => 'Erreur';

  @override
  String get messageNotFoundOrMayHaveBeenDeleted =>
      'Message introuvable ou peut avoir été supprimé';

  @override
  String get onlyGroupAdminsCanEditTheGroupProfile =>
      'Seuls les administrateurs du groupe peuvent modifier le profil du groupe';

  @override
  String get saving => 'Enregistrement...';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get enterGroupDescriptionOptional =>
      'Saisir la description du groupe (facultatif)';

  @override
  String get groupDescription => 'Description du groupe';

  @override
  String get enterGroupName => 'Saisir le nom du groupe';

  @override
  String get groupName => 'Nom du groupe';

  @override
  String get removeCoverPhoto => 'Supprimer la photo de couverture';

  @override
  String get removeGroupPhoto => 'Supprimer la photo du groupe';

  @override
  String get failedToTakePhoto => 'Échec de la prise de photo';

  @override
  String get takeCoverPhoto => 'Prendre une photo de couverture';

  @override
  String get takeGroupPhoto => 'Prendre une photo de groupe';

  @override
  String get chooseCoverPhoto => 'Choisir une photo de couverture';

  @override
  String get chooseGroupPhoto => 'Choisir une photo de groupe';

  @override
  String get failedToUpdateGroupProfile =>
      'Échec de la mise à jour du profil du groupe';

  @override
  String get groupProfileUpdatedSuccessfully =>
      'Profil du groupe mis à jour avec succès';

  @override
  String get onlyAdminsCanEditGroupProfile =>
      'Seuls les administrateurs peuvent modifier le profil du groupe';

  @override
  String get failedToPickCoverImage =>
      'Échec de la sélection de l\'image de couverture';

  @override
  String get failedToPickGroupImage =>
      'Échec de la sélection de l\'image du groupe';

  @override
  String get addSelectedMembers => 'Ajouter les membres sélectionnés';

  @override
  String get failedToAddMembers => 'Échec de l\'ajout des membres';

  @override
  String get failedToInviteMember => 'Échec de l\'invitation du membre';

  @override
  String get successfullyInvitedMembers => 'Membres invités avec succès';

  @override
  String get pleaseSelectAtLeastOneContactToInvite =>
      'Veuillez sélectionner au moins un contact à inviter';

  @override
  String get errorLoadingContacts => 'Erreur lors du chargement des contacts';

  @override
  String get noContactsAvailableToAdd => 'Aucun contact disponible à ajouter';

  @override
  String get noContactsFoundFor => 'Aucun contact trouvé pour ';

  @override
  String get selected => 'sélectionné';

  @override
  String get searchContactsToInvite => 'Rechercher des contacts à inviter';

  @override
  String get errorFetchingGroups =>
      'Erreur lors de la récupération des groupes';

  @override
  String get noGroupsFound => 'Aucun groupe trouvé';

  @override
  String get createNewGroup => 'Créer un nouveau groupe';

  @override
  String get yourGroups => 'Vos groupes';

  @override
  String get manageGroups => 'Gérer les groupes';

  @override
  String get createGroup => 'Créer un groupe';

  @override
  String get failedToCreateGroup => 'Échec de la création du groupe';

  @override
  String get groupCreatedAndInvitationsSentSuccessfully =>
      'Groupe créé et invitations envoyées avec succès';

  @override
  String get searchForContactsToInvite => 'Rechercher des contacts à inviter';

  @override
  String get noContactsFound => 'Aucun contact trouvé';

  @override
  String get groupDescriptionOptional => 'Description du groupe (facultatif)';

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get removePhoto => 'Supprimer la photo';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromGallery => 'Choisir depuis la galerie';

  @override
  String get failedToPickImage => 'Échec de la sélection de l\'image';

  @override
  String get requestSentSuccessfully => 'Demande envoyée avec succès';

  @override
  String get failedToSendRequest => 'Échec de l\'envoi de la demande';

  @override
  String get send => 'Envoyer';

  @override
  String get addAMessageOptional => 'Ajouter un message (facultatif)';

  @override
  String get sendRequest => 'Envoyer la demande';

  @override
  String get request => 'Demande';

  @override
  String get requested => 'Demandé';

  @override
  String get message => 'Message';

  @override
  String get blocked => 'Bloqué';

  @override
  String get accept => 'Accepter';

  @override
  String get failedToAcceptRequest => 'Échec de l\'acceptation de la demande';

  @override
  String get requestHasBeenAccepted => 'La demande a été acceptée';

  @override
  String get reject => 'Rejeter';

  @override
  String get failedToRejectRequest => 'Échec du rejet de la demande';

  @override
  String get requestHasBeenRejected => 'La demande a été rejetée';

  @override
  String get videoCall => 'Appel vidéo';

  @override
  String get voiceChat => 'Chat vocal';

  @override
  String get areYouSureYouWantToDeleteThisContact =>
      'Êtes-vous sûr de vouloir supprimer ce contact';

  @override
  String get deleteContact => 'Supprimer le contact';

  @override
  String get failedToBlockContact => 'Échec du blocage du contact';

  @override
  String get contactHasBeenBlocked => 'Le contact a été bloqué';

  @override
  String get areYouSureYouWantToBlockThisContact =>
      'Êtes-vous sûr de vouloir bloquer ce contact';

  @override
  String get block => 'Bloquer';

  @override
  String get blockContact => 'Bloquer le contact';

  @override
  String get you => 'Vous';

  @override
  String get add => 'Ajouter';

  @override
  String get invite => 'Inviter';

  @override
  String get activeOnly => 'Actif uniquement';

  @override
  String get sentRequest => 'Demande envoyée';

  @override
  String get noContactsIn => 'Aucun contact dans ';

  @override
  String get list => 'liste';

  @override
  String get selectACustomListToViewContacts =>
      'Sélectionnez une liste personnalisée pour afficher les contacts';

  @override
  String get contactListUpdatedSuccessfully =>
      'Liste de contacts mise à jour avec succès';

  @override
  String get failedToDeleteContact => 'Échec de la suppression du contact';

  @override
  String get sendMessageToThatList => 'Envoyer un message à cette liste';

  @override
  String get errorLoadingContactsFromList =>
      'Erreur lors du chargement des contacts depuis la liste';

  @override
  String get loadingContacts => 'Chargement des contacts...';

  @override
  String get failedToSendMessage => 'Échec de l\'envoi du message';

  @override
  String get messageSentSuccessfullyToAllContactsInTheList =>
      'Message envoyé avec succès à tous les contacts de la liste';

  @override
  String get noContactsFoundInTheSelectedList =>
      'Aucun contact trouvé dans la liste sélectionnée';

  @override
  String get pleaseEnterAMessage => 'Veuillez saisir un message';

  @override
  String get pleaseSelectACustomListFirst =>
      'Veuillez d\'abord sélectionner une liste personnalisée';

  @override
  String get errorLoadingCustomLists =>
      'Erreur lors du chargement des listes personnalisées';

  @override
  String get tapToCreateACustomList =>
      'Appuyez sur + pour créer une liste personnalisée';

  @override
  String get usernamePhoneEmail => 'Nom d\'utilisateur/Téléphone/Email';

  @override
  String get customContactLists => 'Listes de contacts personnalisées';

  @override
  String get listNameAlreadyExists => 'Le nom de la liste existe déjà';

  @override
  String get addContacts => 'Ajouter des contacts';

  @override
  String get contactsAddedSuccessfully => 'Contacts ajoutés avec succès';

  @override
  String get failedToAddContacts => 'Échec de l\'ajout des contacts';

  @override
  String get contactListSavedSuccessfully =>
      'Liste de contacts enregistrée avec succès';

  @override
  String get failedToSaveContactList =>
      'Échec de l\'enregistrement de la liste de contacts';

  @override
  String get pleaseSelectAtLeastOneContact =>
      'Veuillez sélectionner au moins un contact';

  @override
  String get pleaseEnterAValidListName =>
      'Veuillez saisir un nom de liste valide';

  @override
  String get searchForContacts => 'Rechercher des contacts';

  @override
  String get allContactsAreAlreadyInThisList =>
      'Tous les contacts sont déjà dans cette liste';

  @override
  String get emailUsernamePhone => 'Email/Nom d\'utilisateur/Téléphone';

  @override
  String get createCustomList => 'Créer une liste personnalisée';

  @override
  String get addContactsToChat => 'Ajouter des contacts au chat';

  @override
  String get nameUsernamePhone => 'Nom/Nom d\'utilisateur/Téléphone';

  @override
  String get manageContacts => 'Gérer les contacts';

  @override
  String get unblock => 'Débloquer';

  @override
  String get errorLoadingBlockedContacts =>
      'Erreur lors du chargement des contacts bloqués';

  @override
  String get unblockedSuccessfully => 'Débloqué avec succès';

  @override
  String get youDonTHaveAnyBlockedContacts =>
      'Vous n\'avez aucun contact bloqué';

  @override
  String get blockedContacts => 'Contacts bloqués';

  @override
  String get retry => 'Réessayer';

  @override
  String get failedToLoadVideo => 'Échec du chargement de la vidéo';

  @override
  String get errorLoadingVideo => 'Erreur lors du chargement de la vidéo';

  @override
  String get open => 'Ouvert';

  @override
  String get closed => 'Fermé';

  @override
  String get ticket => 'Ticket';

  @override
  String get noTutorialsAvailable => 'Aucun tutoriel disponible';

  @override
  String get noTutorialsMatchYourSearch =>
      'Aucun tutoriel ne correspond à votre recherche';

  @override
  String get search => 'Rechercher';

  @override
  String get tutorials => 'Tutoriels';

  @override
  String get unsupportedTutorialType => 'Type de tutoriel non pris en charge';

  @override
  String get thisTutorialHasNoContentAvailable =>
      'Ce tutoriel n\'a aucun contenu disponible';

  @override
  String get failedToLoadTutorials => 'Échec du chargement des tutoriels';

  @override
  String get failedToLoad => 'Échec du chargement';

  @override
  String get noRequestsYet => 'Aucune demande pour l\'instant';

  @override
  String get requestList => 'Liste des demandes';

  @override
  String get submitting => 'Soumission...';

  @override
  String get submitATicket => 'Soumettre un ticket';

  @override
  String get attachment => 'Pièce jointe';

  @override
  String get maximum1000Characters => 'Maximum 1000 caractères';

  @override
  String get minimum30Characters => 'Minimum 30 caractères';

  @override
  String get messageIsRequired => 'Message requis';

  @override
  String get maximum100Characters => 'Maximum 100 caractères';

  @override
  String get minimum10Characters => 'Minimum 10 characters';

  @override
  String get subjectIsRequired => 'Le sujet est requis';

  @override
  String get subject => 'Sujet';

  @override
  String get subCategory => 'Sous-catégorie';

  @override
  String get category => 'Catégorie';

  @override
  String get submitANewRequest => 'Soumettre une nouvelle demande';

  @override
  String get supportRequest => 'Demande d\'assistance';

  @override
  String get failedToSubmit => 'Échec de l\'envoi';

  @override
  String get ticketSubmitted => 'Ticket soumis';

  @override
  String get failedToUpload => 'Échec du téléchargement';

  @override
  String get messageMustBeAtLeast30Characters =>
      'Le message doit comporter au moins 30 caractères';

  @override
  String get subjectMustBeAtLeast10Characters =>
      'Le sujet doit comporter au moins 10 caractères';

  @override
  String get subjectAndMessageAreRequired =>
      'Le sujet et le message sont requis';

  @override
  String get pleaseSelectCategoryAndSubCategory =>
      'Veuillez sélectionner la catégorie et la sous-catégorie';

  @override
  String get noAttachments => 'Aucune pièce jointe';

  @override
  String get addAttachment => 'Ajouter une pièce jointe';

  @override
  String get uploadComplete => 'Téléchargement terminé';

  @override
  String get attachments => 'Pièces jointes';

  @override
  String get updated => ' (Mis à jour)';

  @override
  String get created => 'Créé';

  @override
  String get status => 'Statut :';

  @override
  String get requestNotFound => 'Demande non trouvée';

  @override
  String get noFaqsFound => 'Aucune FAQ trouvée';

  @override
  String get frequentlyAskedQuestions => 'Questions fréquemment posées';

  @override
  String get faqs => 'FAQs';

  @override
  String get errorUpdatingRealTimeStatus =>
      'Erreur lors de la mise à jour du statut en temps réel';

  @override
  String get logout => 'Déconnexion';

  @override
  String get inviteEarnPoints => 'Invitez et gagnez des points';

  @override
  String get storage => 'Stockage';

  @override
  String get language => 'Langue';

  @override
  String get selectLanguage => 'Sélectionner la langue';

  @override
  String get languageDescription =>
      'Choisissez votre langue préférée pour l’interface de l’application';

  @override
  String get languageChangedTo => 'Langue changée en';

  @override
  String get multiFactorAuthentication => 'Authentification multifacteur';

  @override
  String get security => 'Sécurité';

  @override
  String get chats => 'Discussions';

  @override
  String get settings => 'Paramètres';

  @override
  String get paymentMethods => 'Méthodes de paiement';

  @override
  String get withdrawalMethods => 'Méthodes de retrait';

  @override
  String get helpSupport => 'Aide et support';

  @override
  String get activeContacts => 'Contacts actifs';

  @override
  String get addContact => 'Ajouter un contact';

  @override
  String get starredMessages => 'Messages favoris';

  @override
  String get subscriptionManagement => 'Gestion des abonnements';

  @override
  String get unknown => 'Inconnu';

  @override
  String get unknownGroup => 'Groupe inconnu';

  @override
  String get groupChatNotFoundLocally =>
      'Discussion de groupe introuvable localement';

  @override
  String get newL => 'Nouveau';

  @override
  String get hey => 'Salut !';

  @override
  String get ninetyNine => '99+';

  @override
  String get startChattingFrequentInteractions =>
      'Commencez à discuter. Les interactions fréquentes';

  @override
  String get willBeShownHere => 'seront affichées ici.';

  @override
  String get searchError => 'Erreur de recherche';

  @override
  String get groupMessages => 'Messages de groupe';

  @override
  String get messages => 'Messages';

  @override
  String get groups => 'Groupes';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String get searchContactsGroups => 'Rechercher des contacts, groupes';

  @override
  String get rewards => 'Récompenses';

  @override
  String get yourPoints => 'Vos points : ';

  @override
  String get viewContests => 'Voir les concours';

  @override
  String get contests => 'Concours';

  @override
  String get joinOrCreateGroups => 'Rejoindre ou créer des groupes';

  @override
  String get startAChat => 'Commencer une discussion';

  @override
  String get frequentInteractions => 'Interactions fréquentes';

  @override
  String get viewAllUsage => 'Voir toute l’utilisation';

  @override
  String get usage => 'Utilisation';

  @override
  String get chatGroupsContacts => 'Discussions, Groupes, Contacts';

  @override
  String get winningPrice => 'Prix gagnant :';

  @override
  String get winnerName => 'Nom du gagnant :';

  @override
  String get resultPending => 'Résultat en attente';

  @override
  String get noResult => 'Aucun résultat';

  @override
  String get viewResult => 'Voir le résultat';

  @override
  String get endDate => 'Date de fin :';

  @override
  String get startDate => 'Date de début :';

  @override
  String get pleaseWaiteYourAccountIsNotApprovedYet =>
      'Veuillez patienter, votre compte n’a pas encore été approuvé';

  @override
  String get youHaveBeenBannedPleaseContactCustomerSupport =>
      'Vous avez été banni, veuillez contacter le support client';

  @override
  String get join => 'Rejoindre';

  @override
  String get prizePool => 'Cagnotte :';

  @override
  String get numberOfParticipant => 'Nombre de participants :';

  @override
  String get registrationEnd => 'Fin de l’inscription :';

  @override
  String get registrationStartTime => 'Début de l’inscription :';

  @override
  String get entryPrice => 'Prix d’entrée :';

  @override
  String get winningPrize => 'Prix gagnant :';

  @override
  String get totalWinner => 'Nombre total de gagnants :';

  @override
  String get totalParticipants => 'Participants totaux :';

  @override
  String get winingPrize => 'Prix gagnant :';

  @override
  String get disclaimerByParticipatingInContestYouAgreeToTermsOfServiceUseAndPrivacyPolicy =>
      'Avertissement : « En participant au concours, vous acceptez les conditions d’utilisation et la politique de confidentialité »';

  @override
  String get youDonTHaveEnoughPoints => 'Vous n’avez pas assez de points';

  @override
  String get enterNow => 'Participer maintenant';

  @override
  String get numberOfEntries => 'Nombre d’entrées :';

  @override
  String get availablePoints => 'Points disponibles';

  @override
  String get updateContestProfile => 'Mettre à jour le profil du concours';

  @override
  String get pleaseVerifyYourEmail => 'Veuillez vérifier votre e-mail';

  @override
  String get pleaseSelectProfileImage =>
      'Veuillez sélectionner une image de profil';

  @override
  String get saveProfile => 'Enregistrer le profil';

  @override
  String get updatePhoto => 'Mettre à jour la photo';

  @override
  String get uploadPhoto => 'Télécharger la photo';

  @override
  String get contestProfile => 'Profil du concours';

  @override
  String get noContestFound => 'Aucun concours trouvé';

  @override
  String get noPreviousResultsFound => 'Aucun résultat précédent trouvé';

  @override
  String get previousResults => 'Résultats précédents';

  @override
  String get contest => 'Concours';

  @override
  String get searchContest => 'Rechercher un concours';

  @override
  String get upcoming => 'À venir';

  @override
  String get rankings => 'Classements';

  @override
  String get upcomingEvents => 'Événements à venir';

  @override
  String get group => 'GROUPE';

  @override
  String get from => 'De : ';

  @override
  String get failedToSaveFilterOrder =>
      'Échec de l’enregistrement de l’ordre du filtre';

  @override
  String get allow => 'Autoriser';

  @override
  String get cameraAccess => 'Accès à la caméra';

  @override
  String get chattickNeedsCameraAccessToTakePhotosAndVideosForSharingWithYourContactsAndMakingVideoCalls =>
      'ChatTick a besoin d’un accès à la caméra pour prendre des photos et vidéos à partager avec vos contacts et pour les appels vidéo.';

  @override
  String get microphoneAccess => 'Accès au microphone';

  @override
  String get chattickNeedsMicrophoneAccessToRecordVoiceMessagesAndMakeVoiceVideoCallsWithYourContacts =>
      'ChatTick a besoin d’un accès au microphone pour enregistrer des messages vocaux et effectuer des appels vocaux/vidéo avec vos contacts.';

  @override
  String get notificationAccess => 'Accès aux notifications';

  @override
  String get chattickNeedsNotificationAccessToAlertYouAboutIncomingCallsAndMessagesWhenTheAppIsNotActive =>
      'ChatTick a besoin d’un accès aux notifications pour vous alerter des appels et messages entrants lorsque l’application n’est pas active.';

  @override
  String get thisFeatureRequiresCameraAccessToTakePhotosAndVideos =>
      'Cette fonctionnalité nécessite un accès à la caméra pour prendre des photos et vidéos.';

  @override
  String get thisFeatureRequiresMicrophoneAccessToRecordAudio =>
      'Cette fonctionnalité nécessite un accès au microphone pour enregistrer l’audio.';

  @override
  String get thisFeatureRequiresNotificationAccessToAlertYou =>
      'Cette fonctionnalité nécessite un accès aux notifications pour vous alerter.';

  @override
  String get permissionRequired => 'Autorisation requise';

  @override
  String get thisFeatureRequiresAdditionalPermissionsToWorkProperly =>
      'Cette fonctionnalité nécessite des autorisations supplémentaires pour fonctionner correctement.';

  @override
  String get callError => 'Erreur d’appel';

  @override
  String get pleaseTryAgainLater => 'Veuillez réessayer plus tard';

  @override
  String get noNotificationsYet => 'Aucune notification pour le moment';

  @override
  String get youWillSeeNotificationsHereWhenYouReceiveThem =>
      'Vous verrez les notifications ici lorsque vous les recevrez';

  @override
  String get home => 'Accueil';

  @override
  String get calls => 'Appels';

  @override
  String get account => 'Compte';

  @override
  String get totalMinutes => 'TOTAL MINUTES';

  @override
  String get welcomeToChattick => 'Bienvenue sur ChatTick';

  @override
  String get privateSecureAdFreeNstayConnectedWithPeaceOfMindNoDataSellingNoAdsJustSecureMessaging =>
      'Privé. Sécurisé. Sans publicité.\\nRestez connecté en toute tranquillité — pas de revente de données, pas de publicités, juste une messagerie sécurisée.';

  @override
  String get login => 'Connexion';

  @override
  String get signUp => 'S’inscrire';

  @override
  String get seePlans => 'Voir les offres';

  @override
  String get startChattingWithConfidence =>
      'Commencez à discuter en toute confiance !';

  @override
  String get fillTheFollowingDetailsToLogin =>
      'Remplissez les détails suivants pour vous connecter';

  @override
  String get rememberMe => 'Se souvenir de moi';

  @override
  String get forgotPassword => 'Mot de passe oublié';

  @override
  String get orLoginWith => 'Ou connectez-vous avec';

  @override
  String get donTHaveAnAccount => 'Vous n’avez pas de compte ? ';

  @override
  String get registerNow => 'Inscrivez-vous maintenant';

  @override
  String get touchFingerprint => 'Toucher l’empreinte digitale';

  @override
  String get renewSubscription => 'Renouveler l’abonnement';

  @override
  String get youNeedToRenewYourPaymentsToContinueUsingTheApp =>
      'Vous devez renouveler vos paiements pour continuer à utiliser l’application.';

  @override
  String get subscribe => 'S’abonner';

  @override
  String get pleaseEnterYourEmailAddressPhoneUsernameToResetYourPassword =>
      'Veuillez entrer votre e-mail/téléphone/nom d’utilisateur pour réinitialiser votre mot de passe.';

  @override
  String get sendResetLink => 'Envoyer le lien de réinitialisation';

  @override
  String get passwordUpdatedSuccessfully =>
      'Mot de passe mis à jour avec succès';

  @override
  String get failedToVerifyOtp => 'Échec de la vérification du code OTP';

  @override
  String get pleaseEnterAValidPhoneNumber =>
      'Veuillez entrer un numéro de téléphone valide';

  @override
  String get thisPhoneNumberIsNotAssociatedWithYourAccount =>
      'Ce numéro de téléphone n’est pas associé à votre compte.';

  @override
  String get sessionExpiredPleaseStartThePasswordResetProcessAgain =>
      'Session expirée. Veuillez recommencer la réinitialisation du mot de passe.';

  @override
  String get otpSentSuccessfully => 'Code OTP envoyé avec succès';

  @override
  String get beforeRequestingANewOtp => 'avant de demander un nouveau code OTP';

  @override
  String get updatePassword => 'Mettre à jour le mot de passe';

  @override
  String get verifyNumber => 'Vérifier le numéro';

  @override
  String get yourEmailAddressIsNotVerifiedPleaseEnterYourRegisteredPhoneNumberToVerifyYourAccountAndResetYourPassword =>
      'Votre adresse e-mail n’est pas vérifiée. Veuillez entrer votre numéro de téléphone enregistré pour vérifier votre compte et réinitialiser votre mot de passe.';

  @override
  String get enterThePhoneNumberEndingWith =>
      'Entrez le numéro de téléphone se terminant par **** ';

  @override
  String get searchCountry => 'Rechercher un pays';

  @override
  String get phoneNumber => 'Numéro de téléphone';

  @override
  String get enterVerificationCode => 'Entrer le code de vérification';

  @override
  String get weSentAOneTimeCodeToYourRegisteredNumber =>
      'Nous avons envoyé un code à usage unique à votre numéro enregistré.';

  @override
  String get changeNumber => 'Changer le numéro ?';

  @override
  String get youCanRequestANewOtp => 'Vous pouvez demander un nouveau code OTP';

  @override
  String get requestNewOtp => 'Demander un nouveau OTP';

  @override
  String get passwordDoesNotMatch => 'Le mot de passe ne correspond pas';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get enableTwoFactorAuthentication =>
      'Activer l’authentification à deux facteurs';

  @override
  String get twoFactorAuthenticationAddsAnExtraLayerOfSecurityToYourAccount =>
      'L’authentification à deux facteurs ajoute une couche de sécurité supplémentaire à votre compte.';

  @override
  String get yourEmailMustBeVerifiedToEnableMfa =>
      'Votre e-mail doit être vérifié pour activer la MFA.';

  @override
  String get enable => 'Activer';

  @override
  String get disableTwoFactorAuthentication =>
      'Désactiver l’authentification à deux facteurs';

  @override
  String get areYouSureYouWantToDisableTwoFactorAuthentication =>
      'Êtes-vous sûr de vouloir désactiver l’authentification à deux facteurs ?';

  @override
  String get thisWillMakeYourAccountLessSecure =>
      'Cela rendra votre compte moins sécurisé.';

  @override
  String get disable => 'Désactiver';

  @override
  String get enterThe6DigitCodeSentToYourPhone =>
      'Entrez le code à 6 chiffres envoyé à votre téléphone.';

  @override
  String get smsCode => 'Code SMS';

  @override
  String get verify => 'Vérifier';

  @override
  String get twoFactorAuthenticationEnabledSuccessfully =>
      'Authentification à deux facteurs activée avec succès';

  @override
  String get reAuthenticateToDisableMfa =>
      'Ré-authentifiez-vous pour désactiver la MFA';

  @override
  String get forSecurityPleaseEnterYourPasswordToDisableTwoFactorAuthentication =>
      'Pour des raisons de sécurité, veuillez entrer votre mot de passe pour désactiver l’authentification à deux facteurs.';

  @override
  String get twoFactorAuthenticationDisabledSuccessfully =>
      'Authentification à deux facteurs désactivée avec succès';

  @override
  String get mfaVerificationFailed => 'Échec de la vérification MFA';

  @override
  String get enterSmsCode => 'Entrer le code SMS';

  @override
  String get aVerificationCodeWasSentToYourPhoneEndingIn =>
      'Un code de vérification a été envoyé à votre téléphone se terminant par ';

  @override
  String get enterTheCodeToContinue => 'Entrez le code pour continuer.';

  @override
  String get errorCompletingMfaReauthSecondFactorRequiredToDisableMfa =>
      'Erreur lors de la réauthentification MFA : un deuxième facteur est requis pour la désactivation.';

  @override
  String get failedToVerifyCode => 'Échec de la vérification du code';

  @override
  String get refreshMfaStatus => 'Actualiser le statut MFA';

  @override
  String get checkingMfaStatus => 'Vérification du statut MFA...';

  @override
  String get yourAccountIsProtectedWithSmsVerification =>
      'Votre compte est protégé par la vérification SMS.';

  @override
  String get emailVerificationRequired => 'Vérification de l’e-mail requise';

  @override
  String get youMustVerifyYourEmailAddressBeforeEnablingTwoFactorAuthentication =>
      'Vous devez vérifier votre adresse e-mail avant d’activer l’authentification à deux facteurs.';

  @override
  String get aboutTwoFactorAuthentication =>
      'À propos de l’authentification à deux facteurs';

  @override
  String get enhancedSecurity => 'Sécurité renforcée';

  @override
  String get addsAnExtraLayerOfProtectionToYourAccountBeyondJustYourPassword =>
      'Ajoute une couche de protection supplémentaire à votre compte au-delà du simple mot de passe.';

  @override
  String get smsVerification => 'Vérification par SMS';

  @override
  String get receiveVerificationCodesViaSmsToYourRegisteredPhoneNumber =>
      'Recevez des codes de vérification par SMS sur votre numéro de téléphone enregistré.';

  @override
  String get secureLogin => 'Connexion sécurisée';

  @override
  String get requiredForLoginAfterEnteringYourPasswordCorrectly =>
      'Requis pour la connexion après avoir saisi correctement votre mot de passe.';

  @override
  String get twoFactorAuthenticationSignificantlyImprovesYourAccountSecurity =>
      'L’authentification à deux facteurs améliore considérablement la sécurité de votre compte.';

  @override
  String get verifyYourIdentity => 'Vérifiez votre identité';

  @override
  String get weSentAVerificationCodeToYourRegisteredPhoneNumberEndingWith =>
      'Nous avons envoyé un code de vérification à votre numéro de téléphone enregistré se terminant par';

  @override
  String get sendingVerificationCode => 'Envoi du code de vérification...';

  @override
  String get thisExtraSecurityStepHelpsProtectYourAccountFromUnauthorizedAccess =>
      'Cette étape de sécurité supplémentaire aide à protéger votre compte contre les accès non autorisés.';

  @override
  String get profileSetup => 'Configuration du profil';

  @override
  String get phone => 'Téléphone';

  @override
  String get profileCreatedSuccessfully => 'Profil créé avec succès !';

  @override
  String get usernameAlreadyTaken => 'Nom d\'utilisateur déjà pris';

  @override
  String get phoneNumberAlreadyRegistered =>
      'Numéro de téléphone déjà enregistré';

  @override
  String get verificationCodeSentToYourNumber =>
      'Code de vérification envoyé à votre numéro';

  @override
  String get failedToSendOtp => 'Échec de l\'envoi du code OTP';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get usernameIsRequired => 'Le nom d\'utilisateur est requis';

  @override
  String get usernameMustBeAtLeast4Characters =>
      'Le nom d\'utilisateur doit comporter au moins 4 caractères';

  @override
  String get pleaseAcceptTheTermsAndConditions =>
      'Veuillez accepter les termes et conditions';

  @override
  String get yourAccountIsCreatedSelectAPlanToSubscribeAndSetupProfile =>
      'Votre compte est créé. Sélectionnez un plan pour vous abonner et configurer le profil';

  @override
  String get selectedPlan => 'Plan sélectionné';

  @override
  String get changePlan => 'Changer de plan';

  @override
  String get manageAccount => 'Gérer le compte';

  @override
  String get noUserDataAvailable => 'Aucune donnée utilisateur disponible.';

  @override
  String get subscriptionDetails => 'Détails de l\'abonnement';

  @override
  String get activePlan => 'Plan actif';

  @override
  String get freePlan => 'Plan gratuit';

  @override
  String get expiryIn => 'Expire dans :';

  @override
  String get activatedOn => 'Activé le :';

  @override
  String get managePlans => 'Gérer les plans';

  @override
  String get clearCallLog => 'Effacer l\'historique des appels';

  @override
  String get areYouSureYouWantToClearAllCallLogsThisActionCannotBeUndone =>
      'Voulez-vous vraiment effacer tout l\'historique des appels ? Cette action est irréversible.';

  @override
  String get clear => 'Effacer';

  @override
  String get callLogsClearedSuccessfully =>
      'Historique des appels effacé avec succès';

  @override
  String get clearAllLogs => 'Effacer tous les journaux';

  @override
  String get recentLog => 'Historique récent';

  @override
  String get noHistoryFound => 'Aucun historique trouvé';

  @override
  String get cannotStartCallGroupNotFound =>
      'Impossible de démarrer l\'appel : groupe introuvable';

  @override
  String get failedToLoadCallLogs =>
      'Échec du chargement de l\'historique des appels';

  @override
  String get videoOff => 'Vidéo désactivée';

  @override
  String get youVideoOff => 'Vous (vidéo désactivée)';

  @override
  String get calling => 'Appel en cours...';

  @override
  String get incomingGroupCall => 'Appel de groupe entrant';

  @override
  String get ringing => 'Sonnerie...';

  @override
  String get callEnded => 'Appel terminé';

  @override
  String get connecting => 'Connexion...';

  @override
  String get participants => 'participants';

  @override
  String get incomingCall => 'Appel entrant...';

  @override
  String get voiceCall => 'Appel vocal';

  @override
  String get errorAnsweringCall => 'Erreur lors de la réponse à l\'appel';

  @override
  String get incomingGroupVideoCall => 'Appel vidéo de groupe entrant';

  @override
  String get and => 'et';

  @override
  String get others => 'autres';

  @override
  String get errorJoiningCall => 'Erreur lors de la connexion à l\'appel';

  @override
  String get waitingFor => 'En attente de';

  @override
  String get participant => 'Participant';

  @override
  String get incomingVideoCall => 'Appel vidéo entrant...';

  @override
  String get callDeclined => 'Appel refusé';

  @override
  String get callFailed => 'Échec de l\'appel';

  @override
  String get hasBeenInvitedToTheCall => 'a été invité à l\'appel';

  @override
  String get failedToAddParticipant => 'Échec de l\'ajout du participant';

  @override
  String get addParticipant => 'Ajouter un participant';

  @override
  String get searchContacts => 'Rechercher des contacts...';

  @override
  String get connected => 'Connecté';

  @override
  String get missedCall => 'Appel manqué';

  @override
  String get messagesClearedOnOffScreen =>
      'Messages effacés à la fermeture de l’écran';

  @override
  String get userNoAvailableForChat =>
      'Utilisateur non disponible pour discuter';

  @override
  String get setNickname => 'Définir un surnom';

  @override
  String get video => 'Vidéo';

  @override
  String get pinnedMessages => 'Messages épinglés';

  @override
  String get viewAllPinnedMessages => 'Voir tous les messages épinglés';

  @override
  String get contactRequestMustBeAcceptedBeforeSendingGifts =>
      'La demande de contact doit être acceptée avant d\'envoyer des cadeaux';

  @override
  String get sendAGift => 'Envoyer un cadeau';

  @override
  String get unavailable => 'Indisponible';

  @override
  String get errorLoadingData => 'Erreur lors du chargement des données';

  @override
  String get customNickname => 'Surnom personnalisé';

  @override
  String get enterNickname => 'Entrer un surnom';

  @override
  String get shareSettings => 'Partager les paramètres';

  @override
  String get allSettings => 'Tous les paramètres';

  @override
  String get sharedSettingsWillBeAvailableAfterContactRequestAcceptance =>
      'Les paramètres partagés seront disponibles après acceptation de la demande de contact';

  @override
  String get coverMessages => 'Masquer les messages';

  @override
  String get chatSettings => 'Paramètres du chat';

  @override
  String get deleteUnseenMessages => 'Supprimer les messages non lus';

  @override
  String get lockChat => 'Verrouiller le chat';

  @override
  String get sharedGifts => 'Cadeaux partagés';

  @override
  String get delete => 'Supprimer';

  @override
  String get pointsEarnedTillNow => 'Points gagnés jusqu\'à présent';

  @override
  String get contactRequestMustBeAcceptedBeforeChangingSharedSettings =>
      'La demande de contact doit être acceptée avant de modifier les paramètres partagés';

  @override
  String get settingsChangeRequestSentToContact =>
      'Demande de modification des paramètres envoyée au contact';

  @override
  String get noChangesDetected => 'Aucun changement détecté';

  @override
  String get failedToSendSettingsChangeRequest =>
      'Échec de l\'envoi de la demande de modification des paramètres';

  @override
  String get requestSharedSettings => 'Demander les paramètres partagés';

  @override
  String get requestChangesToSharedSettings =>
      'Demander des modifications des paramètres partagés';

  @override
  String get messageCleanup => 'Nettoyage des messages';

  @override
  String get wipeMessagesAfter => 'Effacer les messages après';

  @override
  String get allowTakingScreenshotsOfThisChat =>
      'Autoriser les captures d\'écran de cette discussion';

  @override
  String get allowCopyingMessagesFromThisChat =>
      'Autoriser la copie des messages de cette discussion';

  @override
  String get allowForwardingMessagesFromThisChat =>
      'Autoriser le transfert des messages de cette discussion';

  @override
  String get allowSharingMessagesFromThisChat =>
      'Autoriser le partage des messages de cette discussion';

  @override
  String get allowExportingMessagesFromThisChat =>
      'Autoriser l\'exportation des messages de cette discussion';

  @override
  String get showMessageDeliveryStatus =>
      'Afficher le statut de livraison des messages';

  @override
  String get mediaContent => 'Médias et contenu';

  @override
  String get allowSavingMediaFromThisChatToGallery =>
      'Autoriser l\'enregistrement des médias de cette discussion dans la galerie';

  @override
  String get allowCoveringSensitiveMessages =>
      'Autoriser le masquage des messages sensibles';

  @override
  String get automaticallyClearMessagesWhenAppGoesToBackground =>
      'Effacer automatiquement les messages lorsque l\'application passe en arrière-plan';

  @override
  String get sendingRequest => 'Envoi de la demande...';

  @override
  String get selectWallpaper => 'Sélectionner un fond d\'écran';

  @override
  String get wallpaperDeletedSuccessfully =>
      'Fond d\'écran supprimé avec succès';

  @override
  String get andReplacedWithNextAvailableWallpaper =>
      'et remplacé par le prochain fond d\'écran disponible';

  @override
  String get andRevertedToDefault => 'et rétabli par défaut';

  @override
  String get failedToDeleteWallpaper =>
      'Échec de la suppression du fond d\'écran';

  @override
  String get viewProfile => 'Voir le profil';

  @override
  String get sendRequestAgain => 'Envoyer à nouveau la demande';

  @override
  String get waitUntil => 'Attendre jusqu’à ';

  @override
  String get acceptsYourRequest => 'accepte votre demande';

  @override
  String get userIsNotAvailable => 'L\'utilisateur n\'est pas disponible';

  @override
  String get wantsToSendYouAMessageWouldYouLikeTo =>
      'Souhaite vous envoyer un message. Voulez-vous accepter ?';

  @override
  String get requestHasBeenSentAgain => 'La demande a été renvoyée';

  @override
  String get failedToSendRequestAgain =>
      'Échec de l\'envoi de la demande à nouveau';

  @override
  String get hasRejectedYourRequestToSendAMessage =>
      'a rejeté votre demande d\'envoi de message.';

  @override
  String get youVeBeenInvitedToJoinThisGroupWouldYouLikeToJoin =>
      'Vous avez été invité à rejoindre ce groupe. Voulez-vous le rejoindre ?';

  @override
  String get groupIsMuted => 'Groupe en mode silencieux';

  @override
  String get youLeftThisGroup => 'Vous avez quitté ce groupe';

  @override
  String get noGiftsAvailable => 'Aucun cadeau disponible.';

  @override
  String get failedToSendGift => 'Échec de l\'envoi du cadeau';

  @override
  String get giftHasBeenSent => 'Le cadeau a été envoyé';

  @override
  String get noMedia => 'Aucun média';

  @override
  String get photosVideosAndAudioWillAppearHere =>
      'Les photos, vidéos et fichiers audio apparaîtront ici';

  @override
  String get noGifts => 'No Gifts';

  @override
  String get giftsSharedInThisChatWillAppearHere =>
      'Gifts shared in this chat will appear here';

  @override
  String get noDocuments => 'Aucun document';

  @override
  String get documentsSharedInThisChatWillAppearHere =>
      'Les documents partagés dans cette discussion apparaîtront ici';

  @override
  String get document => 'Document';

  @override
  String get noLinks => 'Aucun lien';

  @override
  String get linksSharedInThisChatWillAppearHere =>
      'Les liens partagés dans cette discussion apparaîtront ici';

  @override
  String get messageInfo => 'Informations sur le message';

  @override
  String get deliveryStatus => 'Statut de livraison';

  @override
  String get sent => 'Envoyé';

  @override
  String get delivered => 'Livré';

  @override
  String get read => 'Lu';

  @override
  String get failed => 'Échoué';

  @override
  String get groupDeliveryStatus => 'Statut de livraison du groupe';

  @override
  String get readBy => 'Lu par';

  @override
  String get deliveredTo => 'Livré à';

  @override
  String get sentTo => 'Envoyé à';

  @override
  String get time => 'Heure';

  @override
  String get basicGroupStatus => 'Statut de base du groupe';

  @override
  String get overallStatus => 'Statut global';

  @override
  String get memberStatuses => 'Statuts des membres :';

  @override
  String get photo => 'Photo';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get yesterday => 'Hier';

  @override
  String get messageUnpinned => 'Message désépinglé';

  @override
  String get errorUnpinningMessage => 'Erreur lors du désépinglage du message';

  @override
  String get unpinMessage => 'Désépingler le message';

  @override
  String get areYouSureYouWantToUnpinThisMessage =>
      'Voulez-vous vraiment désépingler ce message ?';

  @override
  String get unpin => 'Désépingler';

  @override
  String get unpinAllMessages => 'Désépingler tous les messages';

  @override
  String get areYouSureYouWantToUnpinAllMessages =>
      'Voulez-vous vraiment désépingler tous les messages ?';

  @override
  String get unpinAll => 'Tout désépingler';

  @override
  String get errorLoadingPinnedMessages =>
      'Erreur lors du chargement des messages épinglés';

  @override
  String get noPinnedMessages => 'Aucun message épinglé';

  @override
  String get longPressOnAMessageAndSelectPinToPinItHere =>
      'Appuyez longuement sur un message et sélectionnez « Épingler » pour l\'ajouter ici';

  @override
  String get pinned => 'Épinglé';

  @override
  String get allMessagesUnpinned => 'Tous les messages ont été désépinglés';

  @override
  String get errorUnpinningMessages =>
      'Erreur lors du désépinglage des messages';

  @override
  String get messageUnstarred => 'Message désétoilé';

  @override
  String get errorUnstarringMessage =>
      'Erreur lors du retrait de l’étoile du message';

  @override
  String get unstarMessage => 'Retirer l’étoile du message';

  @override
  String get areYouSureYouWantToUnstarThisMessage =>
      'Voulez-vous vraiment retirer l’étoile de ce message ?';

  @override
  String get unstar => 'Retirer l’étoile';

  @override
  String get unstarAll => 'Tout désétoiler';

  @override
  String get errorLoadingStarredMessages =>
      'Erreur lors du chargement des messages étoilés';

  @override
  String get noStarredMessages => 'Aucun message étoilé';

  @override
  String get longPressOnAMessageAndSelectStarToSaveItHere =>
      'Appuyez longuement sur un message et sélectionnez « Étoile » pour le sauvegarder ici';

  @override
  String get starred => 'Étoilé';

  @override
  String get groupChat => 'Discussion de groupe';

  @override
  String get unstarAllMessages => 'Retirer l’étoile de tous les messages';

  @override
  String get areYouSureYouWantToUnstarAllMessagesThisActionCannotBeUndone =>
      'Voulez-vous vraiment retirer l’étoile de tous les messages ? Cette action est irréversible.';

  @override
  String get allMessagesUnstarred => 'Tous les messages ont été désétoilés';

  @override
  String get errorUnstarringMessages =>
      'Erreur lors du retrait des étoiles des messages';

  @override
  String get doNotDisturb => 'Ne pas déranger';

  @override
  String get lastSeen => 'Dernière connexion';

  @override
  String get typeHere => 'Écrire ici...';

  @override
  String get sendGift => 'Envoyer un cadeau';

  @override
  String get pleaseLongPressToRecordVoiceNote =>
      'Veuillez appuyer longuement pour enregistrer une note vocale';

  @override
  String get wipeMessagesRequestSent =>
      'Demande d\'effacement des messages envoyée';

  @override
  String get failedToLoadContactsAndGroups =>
      'Échec du chargement des contacts et groupes';

  @override
  String get contactNotFound => 'Contact introuvable';

  @override
  String get groupNotFound => 'Groupe introuvable';

  @override
  String get failedToForwardMessage => 'Échec du transfert du message';

  @override
  String get messageForwarded => 'Message transféré';

  @override
  String get forwardTo => 'Transférer à';

  @override
  String get searchContactsAndGroups => 'Rechercher des contacts et groupes';

  @override
  String get noContactsOrGroupsFound => 'Aucun contact ou groupe trouvé';

  @override
  String get noResultsFound => 'Aucun résultat trouvé';

  @override
  String get changedFollowingSettings => 'a modifié les paramètres suivants';

  @override
  String get gift => 'Cadeau';

  @override
  String get messagePinned => 'Message épinglé';

  @override
  String get messageStarred => 'Message étoilé';

  @override
  String get copy => 'Copier';

  @override
  String get pin => 'Épingler';

  @override
  String get reply => 'Répondre';

  @override
  String get forward => 'Transférer';

  @override
  String get star => 'Étoile';

  @override
  String get deleteForMe => 'Supprimer pour moi';

  @override
  String get messageCopied => 'Message copié';

  @override
  String get deleteMessage => 'Supprimer le message';

  @override
  String get thisMessageWillBeDeletedFromYourChatOnly =>
      'Ce message sera supprimé uniquement de votre discussion.';

  @override
  String get messageDeleted => 'Message supprimé';

  @override
  String get failedToDeleteMessage => 'Échec de la suppression du message';

  @override
  String get deliveryStatusIsDisabledForThisChat =>
      'Le statut de livraison est désactivé pour cette discussion';

  @override
  String get youDontHavePermissionToPinMessages =>
      'Vous n\'avez pas la permission d\'épingler des messages';

  @override
  String get removeThisMessageFromYourChatOnly =>
      'Supprimer ce message uniquement de votre discussion';

  @override
  String get deleteForEveryone => 'Supprimer pour tout le monde ?';

  @override
  String get removeThisMessageForAllGroupMembers =>
      'Supprimer ce message pour tous les membres du groupe';

  @override
  String get removeThisMessageForBothYouAndRecipient =>
      'Supprimer ce message pour vous et le destinataire';

  @override
  String get thisMessageWillBeDeletedForAllGroupMembersThisActionCannotBeUndone =>
      'Ce message sera supprimé pour tous les membres du groupe. Cette action est irréversible.';

  @override
  String get messageDeletedForEveryone => 'Message supprimé pour tout le monde';

  @override
  String get failedToDeleteMessageForEveryone =>
      'Échec de la suppression du message pour tout le monde';

  @override
  String get thisMessageWillBeDeletedForBothYouAndTheRecipientThisActionCannotBeUndone =>
      'Ce message sera supprimé pour vous et le destinataire. Cette action est irréversible.';

  @override
  String get contactInformationNotAvailable =>
      'Informations de contact non disponibles';

  @override
  String get reactions => 'Réactions';

  @override
  String get choosePhotos => 'Choisir des photos';

  @override
  String get cameraPermissionIsRequiredToTakePhotosInIos =>
      'L\'autorisation de la caméra est requise pour prendre des photos sur iOS';

  @override
  String get cameraPermissionIsRequiredToTakePhotos =>
      'L\'autorisation de la caméra est requise pour prendre des photos';

  @override
  String get chooseVideo => 'Choisir une vidéo';

  @override
  String get recordVideo => 'Enregistrer une vidéo';

  @override
  String get cameraPermissionIsRequiredToRecordVideos =>
      'L\'autorisation de la caméra est requise pour enregistrer des vidéos';

  @override
  String get searchChatsMessages =>
      'Rechercher dans les discussions et messages';

  @override
  String get typeToSearchChatsOrMessages =>
      'Tapez pour rechercher des discussions ou des messages';

  @override
  String get noChatsFound => 'Aucune discussion trouvée';

  @override
  String get errorLoadingConversations =>
      'Erreur lors du chargement des conversations';

  @override
  String get createNewFilter => 'Créer un nouveau filtre';

  @override
  String get customFilter => 'Filtre personnalisé';

  @override
  String get createAFilterWithSpecificChats =>
      'Créer un filtre avec des discussions spécifiques';

  @override
  String get fromContactList => 'Depuis la liste de contacts';

  @override
  String get createFilterFromExistingContactList =>
      'Créer un filtre à partir d\'une liste de contacts existante';

  @override
  String get reorderFilters => 'Réorganiser les filtres';

  @override
  String get changeTheOrderOfYourCustomFilters =>
      'Changer l\'ordre de vos filtres personnalisés';

  @override
  String get editFilter => 'Modifier le filtre';

  @override
  String get deleteFilter => 'Supprimer le filtre';

  @override
  String get areYouSureYouWantToDelete =>
      'Êtes-vous sûr de vouloir supprimer ?';

  @override
  String get selectPlan => 'Sélectionner un plan';

  @override
  String get referralProgram => 'Programme de parrainage';

  @override
  String get referralCodeCopied => 'Code de parrainage copié !';

  @override
  String get youCanAttachUpTo => 'Vous pouvez joindre jusqu’à';

  @override
  String get saveOrder => 'Enregistrer l’ordre';

  @override
  String get errorNavigatingToChat =>
      'Erreur lors de la navigation vers la discussion';

  @override
  String get filterOrderSavedSuccessfully =>
      'Ordre des filtres enregistré avec succès';

  @override
  String get noConversationsFound => 'Aucune conversation trouvée';

  @override
  String get pleaseLogIn => 'Veuillez vous connecter';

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
  String get hdidView => 'Afficher';

  @override
  String get hdidNotSet => 'Non défini';

  @override
  String get hdidVerifyDialogTitle => 'Vérifier le mot de passe';

  @override
  String get hdidVerifyDialogBody =>
      'Entrez votre mot de passe pour afficher le HDID';

  @override
  String get hdidPasswordHint => 'Mot de passe';

  @override
  String get hdidEnterPasswordValidation => 'Entrez le mot de passe';
}
