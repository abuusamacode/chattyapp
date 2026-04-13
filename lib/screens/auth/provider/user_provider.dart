import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../../payments/subscription/model/subscription_model.dart';

class UserNotifier extends StateNotifier<UserModel?> {
  UserNotifier() : super(null);

  void setUser(UserModel user) {
    state = user;
  }

  void updateSubscription({
    required bool subscriptionStatus,
    required SubscriptionPlanModel? subscriptionPlan,
  }) {
    if (state != null) {
      state = UserModel(
        HDID: state!.HDID,
        status: state!.status,
        username: state!.username,
        email: state!.email,
        phone: state!.phone,
        name: state!.name,
        messageCount: state?.messageCount,
        callMinutes: state?.callMinutes,
        points: state!.points,
        address: state?.address,
        bio: state?.bio,
        dob: state?.dob,
        profileImage: state?.profileImage,
        gender: state?.gender,
        createdAt: state!.createdAt,
        subscriptionStatus: subscriptionStatus,
        subscriptionPlan: subscriptionPlan,
        contactRequestPermission: state!.contactRequestPermission,
        mfaEnabled: state?.mfaEnabled ?? false,
        mfaFactors: state?.mfaFactors ?? [],
      );
    }
  }

  // Update message count
  void updateMessageCount(int messageCount) {
    if (state != null) {
      state = UserModel(
        HDID: state!.HDID,
        status: state!.status,
        username: state!.username,
        email: state!.email,
        phone: state!.phone,
        name: state!.name,
        messageCount: (state?.messageCount ?? 0) + messageCount,
        callMinutes: state?.callMinutes,
        points: state!.points,
        address: state?.address,
        bio: state?.bio,
        dob: state?.dob,
        profileImage: state?.profileImage,
        gender: state?.gender,
        createdAt: state!.createdAt,
        subscriptionStatus: state!.subscriptionStatus,
        subscriptionPlan: state!.subscriptionPlan,
        contactRequestPermission: state!.contactRequestPermission,
        mfaEnabled: state!.mfaEnabled,
        mfaFactors: state!.mfaFactors,
      );
    }
  }

  // Update call minutes
  void updateCallMinutes(int callMinutes) {
    if (state != null) {
      state = UserModel(
        HDID: state!.HDID,
        status: state!.status,
        username: state!.username,
        email: state!.email,
        phone: state!.phone,
        name: state!.name,
        messageCount: state?.messageCount,
        callMinutes: (state?.callMinutes ?? 0) + callMinutes,
        points: state!.points,
        address: state?.address,
        bio: state?.bio,
        dob: state?.dob,
        profileImage: state?.profileImage,
        gender: state?.gender,
        createdAt: state!.createdAt,
        subscriptionStatus: state!.subscriptionStatus,
        subscriptionPlan: state!.subscriptionPlan,
        contactRequestPermission: state!.contactRequestPermission,
        mfaEnabled: state!.mfaEnabled,
        mfaFactors: state!.mfaFactors,
      );
    }
  }

  // Update points
  void updatePoints({required int points}) {
    if (state != null) {
      state = UserModel(
        HDID: state!.HDID,
        status: state!.status,
        username: state!.username,
        email: state!.email,
        phone: state!.phone,
        name: state!.name,
        messageCount: state?.messageCount,
        callMinutes: state?.callMinutes,
        points: points,
        address: state?.address,
        bio: state?.bio,
        dob: state?.dob,
        profileImage: state?.profileImage,
        gender: state?.gender,
        createdAt: state!.createdAt,
        subscriptionStatus: state!.subscriptionStatus,
        subscriptionPlan: state!.subscriptionPlan,
        contactRequestPermission: state!.contactRequestPermission,
        mfaEnabled: state!.mfaEnabled,
        mfaFactors: state!.mfaFactors,
      );
    }
  }

  // Update MFA settings
  void updateMfaSettings({
    required bool mfaEnabled,
    required List<String> mfaFactors,
  }) {
    if (state != null) {
      state = UserModel(
        HDID: state!.HDID,
        status: state!.status,
        username: state!.username,
        email: state!.email,
        phone: state!.phone,
        name: state!.name,
        messageCount: state?.messageCount,
        callMinutes: state?.callMinutes,
        points: state!.points,
        address: state?.address,
        bio: state?.bio,
        dob: state?.dob,
        profileImage: state?.profileImage,
        gender: state?.gender,
        createdAt: state!.createdAt,
        subscriptionStatus: state!.subscriptionStatus,
        subscriptionPlan: state!.subscriptionPlan,
        contactRequestPermission: state!.contactRequestPermission,
        mfaEnabled: mfaEnabled,
        mfaFactors: mfaFactors,
      );
    }
  }

  // update prfile image , dob , bio and address
  void updateProfile({
    ProfileImageModel? profileImage,
    DobModel? dob,
    BioModel? bio,
    AddressModel? address,
  }) {
    if (state != null) {
      state = UserModel(
        HDID: state!.HDID,
        status: state!.status,
        username: state!.username,
        email: state!.email,
        phone: state!.phone,
        name: state!.name,
        messageCount: state?.messageCount,
        callMinutes: state?.callMinutes,
        points: state!.points,
        address: address ?? state?.address,
        bio: bio ?? state?.bio,
        dob: dob ?? state?.dob,
        profileImage: profileImage ?? state?.profileImage,
        gender: state?.gender,
        createdAt: state!.createdAt,
        subscriptionStatus: state!.subscriptionStatus,
        subscriptionPlan: state!.subscriptionPlan,
        contactRequestPermission: state!.contactRequestPermission,
        mfaEnabled: state!.mfaEnabled,
        mfaFactors: state!.mfaFactors,
      );
    }
  }

  void clearUser() {
    state = null;
  }
}

final userProvider = StateNotifierProvider<UserNotifier, UserModel?>((ref) {
  return UserNotifier();
});
