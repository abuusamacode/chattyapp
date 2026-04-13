import 'package:chattik/screens/auth/auth_gate.dart';
import 'package:chattik/screens/auth/login/forgot_password/update_password_by_phone.dart';
import 'package:chattik/screens/auth/mfa/mfa_settings_screen.dart';
import 'package:chattik/screens/auth/mfa/mfa_verification_screen.dart';
import 'package:chattik/screens/dashboard/calls/voice_call_screen.dart';
import 'package:chattik/screens/drawer/Rearwards_and_Withdrawals/rearwards_and_withdrawals_screen.dart';
import 'package:chattik/screens/drawer/referral/referral_dashboard_screen.dart';
import 'package:chattik/screens/drawer/manage_contacts/add_contacts_screen.dart';
import 'package:chattik/screens/drawer/manage_contacts/custom_contacts/add_custom_contact_screen.dart';
import 'package:chattik/screens/drawer/manage_contacts/blocked_contacts_screen.dart';
import 'package:chattik/screens/drawer/manage_contacts/custom_contacts/custom_contact_lists_screen.dart';
import 'package:chattik/screens/drawer/manage_contacts/manage_contacts_screen.dart';
import 'package:chattik/screens/drawer/manage_groups/manage_groups_screen.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/my_profile/edit_profile_screen.dart';
import 'package:chattik/screens/drawer/my_profile/my_profile_screen.dart';
import 'package:chattik/screens/drawer/payment_methods/payment_methods_screen.dart';
import 'package:chattik/screens/drawer/settings/contact_lookup_settings_screen.dart';
import 'package:chattik/screens/drawer/settings/manage_chat_screen.dart';
import 'package:chattik/screens/drawer/settings/system_visibility_screen.dart';
import 'package:chattik/screens/drawer/security/change_password_screen.dart';
import 'package:chattik/screens/drawer/security/logout_all_sessions_screen.dart';
import 'package:chattik/screens/notifications/notifications_screen.dart';
import 'package:chattik/screens/storage_settings/storage_management/storage_management_screen.dart';
import 'package:chattik/screens/settings/language/language_selection_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../screens/auth/auth_screen.dart';
import '../../screens/auth/login/forgot_password/forgot_password_screen.dart';
import '../../screens/auth/login/login_screen.dart';
import '../../screens/auth/signUp/profile_setup/profile_setup_screen.dart';
import '../../screens/auth/signUp/verification/verification_screen.dart';
import '../../screens/drawer/manage_groups/create_group_screen.dart';
import '../../screens/drawer/manage_groups/screens/edit_group_profile_screen.dart';
import '../../screens/drawer/manage_groups/screens/add_members_screen.dart';
import '../../screens/payments/subscription/plan_comparison_screen.dart';
import '../../screens/payments/subscription/subscription_plan_screen.dart';
import '../../screens/dashboard/calls/video_call_screen.dart';
import '../../screens/dashboard/main_screens_handler.dart';
import '../../screens/drawer/help_and_support/FAQs_screen.dart';
import '../../screens/drawer/help_and_support/support_request_screen.dart';
import '../../screens/drawer/help_and_support/bug_feature_request_screen.dart';
import '../../screens/drawer/help_and_support/tutorials_screen.dart';
import '../../screens/drawer/theme/theme_change_screen.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import 'app_routes.dart';

Route<dynamic>? Function(RouteSettings) routes = (settings) {
  WidgetBuilder builder;
  switch (settings.name) {
    case AppRoutes.onboardingScreen:
      builder = (context) => OnboardingScreen();
      break;
    case AppRoutes.authScreen:
      builder = (context) => AuthScreen();
      break;
    case AppRoutes.authGate:
      builder = (context) => AuthGate();
      break;
    case AppRoutes.loginScreen:
      builder = (context) => LoginScreen();
      break;
    case AppRoutes.mainScreensHandler:
      builder = (context) => MainScreensHandler();
      break;
    case AppRoutes.verificationScreen:
      builder = (context) => VerificationScreen();
      break;
    case AppRoutes.forgotPassword:
      builder = (context) => ForgotPasswordScreen();
      break;
    case AppRoutes.profileSetupScreen:
      builder = (context) => ProfileSetupScreen();
      break;
    case AppRoutes.subscriptionPlanScreen:
      builder = (context) => SubscriptionPlanScreen();
      break;
    case AppRoutes.planComparisonScreen:
      builder = (context) => PlanComparisonScreen();
      break;
    case AppRoutes.tutorialsScreen:
      builder = (context) => TutorialsScreen();
      break;
    case AppRoutes.faqsScreen:
      builder = (context) => FAQsScreen();
      break;
    case AppRoutes.supportRequestScreen:
      builder = (context) => SupportRequestScreen();
      break;
    case AppRoutes.bugFeatureRequestScreen:
      builder = (context) => BugFeatureRequestScreen();
      break;
    case AppRoutes.themeChangeScreen:
      builder = (context) => ThemeChangeScreen();
      break;
    case AppRoutes.myProfileScreen:
      builder = (context) => MyProfileScreen();
      break;
    case AppRoutes.manageGroupScreen:
      builder = (context) => ManageGroupsScreen();
      break;
    case AppRoutes.manageContactsScreen:
      builder = (context) => ManageContactsScreen();
      break;
    case AppRoutes.blockedContactsScreen:
      builder = (context) => BlockedContactsScreen();
      break;
    case AppRoutes.customContactListsScreen:
      builder = (context) => CustomContactListsScreen();
      break;
    case AppRoutes.rearwardsAndWithdrawalsScreen:
      builder = (context) => RearwardsAndWithdrawalsScreen();
      break;
    case AppRoutes.referralDashboard:
      builder = (context) => const ReferralDashboardScreen();
      break;
    case AppRoutes.paymentMethodsScreen:
      builder = (context) => PaymentMethodsScreen();
      break;
    case AppRoutes.contactLookupSettingsScreen:
      builder = (context) => ContactLookupSettingsScreen();
      break;
    case AppRoutes.manageChatScreen:
      builder = (context) => ManageChatScreen();
      break;
    case AppRoutes.systemVisibilityScreen:
      builder = (context) => SystemVisibilityScreen();
      break;
    case AppRoutes.voiceCallScreen:
      builder = (context) => VoiceCallScreen();
      break;
    case AppRoutes.videoCallScreen:
      builder = (context) => VideoCallScreen();
      break;
    case AppRoutes.notificationScreen:
      builder = (context) => NotificationsScreen();
      break;
    case AppRoutes.addContactsScreen:
      builder = (context) => AddContactsScreen();
      break;
    case AppRoutes.updatePasswordByPhone:
      builder = (context) => UpdatePasswordByPhone();
      break;
    case AppRoutes.editProfileScreen:
      builder = (context) => EditProfileScreen();
      break;
    case AppRoutes.addCustomContactScreen:
      builder = (context) => AddCustomContactScreen();
      break;
    case AppRoutes.createGroupScreen:
      builder = (context) => CreateGroupScreen();
      break;
    case AppRoutes.editGroupProfileScreen:
      final args = settings.arguments as GroupChatModel?;
      builder = (context) => EditGroupProfileScreen(groupModel: args!);
      break;
    case AppRoutes.addMembersScreen:
      final args = settings.arguments as GroupChatModel?;
      builder = (context) => AddMembersScreen(groupModel: args!);
      break;
    case AppRoutes.mfaVerificationScreen:
      final args = settings.arguments as Map<String, dynamic>?;
      final exception = args?['exception'] as FirebaseAuthMultiFactorException;
      builder = (context) => MfaVerificationScreen(exception: exception);
      break;
    case AppRoutes.mfaSettingsScreen:
      builder = (context) => MfaSettingsScreen();
      break;
    case AppRoutes.changePasswordScreen:
      builder = (context) => ChangePasswordScreen();
      break;
    case AppRoutes.logoutAllSessionsScreen:
      builder = (context) => LogoutAllSessionsScreen();
      break;
    case AppRoutes.storageSettingsScreen:
      builder = (context) => const StorageManagementScreen();
      break;
    case AppRoutes.languageSelectionScreen:
      builder = (context) => const LanguageSelectionScreen();
      break;
    default:
      throw Exception(AppRoutes.invalidRoute + settings.name!);
  }
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    settings: settings,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.25, 0.0), // Starts slightly to the right
            end: Offset.zero, // Ends at the final position
          ).chain(CurveTween(curve: Curves.fastOutSlowIn)).animate(animation),
          child: child,
        ),
      );
    },
  );
};
