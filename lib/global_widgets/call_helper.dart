import 'package:chattik/screens/dashboard/calls/model/call_logs_model.dart';
import 'package:chattik/screens/dashboard/calls/video_call_screen.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class CallHelper {
  static const Uuid _uuid = Uuid();

  /// Start a video call
  static Future<void> startVideoCall({
    required BuildContext context,
    ContactUserModel? contactDetail,
    String? token,
  }) async {
    final channelName =
        'video_${contactDetail?.phone.completePhoneNo}_${_uuid.v4()}';
    final uid = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoCallScreen(
          isIncoming: false,
          contactDetail: contactDetail,
          callId: channelName,
        ),
      ),
    );
  }

  /// Start an audio call
  static Future<void> startAudioCall({
    required BuildContext context,
    ContactUserModel? contactDetail,
    String? token,
  }) async {
    final channelName =
        'audio_${contactDetail?.phone.completePhoneNo}_${_uuid.v4()}';
    final uid = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoCallScreen(
          isIncoming: false,
          contactDetail: contactDetail,
          callId: channelName,
        ),
      ),
    );
  }

  /// Join an existing call
  static Future<void> joinCall({
    required BuildContext context,
    required String channelName,
    required CallType callType,
    ContactUserModel? contactDetail,
    String? token,
  }) async {
    final uid = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoCallScreen(
          isIncoming: true,
          contactDetail: contactDetail,
          callId: channelName,
        ),
      ),
    );
  }
}
