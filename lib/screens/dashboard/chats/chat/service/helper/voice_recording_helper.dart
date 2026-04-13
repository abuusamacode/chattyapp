import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceRecordingHelper {
  static const MethodChannel _channel = MethodChannel('com.chattick.app/mic');
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  bool isRecorderInitialized = false;
  StreamSubscription? _recorderSubscription;
  Duration _recordingDuration = Duration.zero;
  Duration get recordingDuration => _recordingDuration;
  final _onProgressController = StreamController<Duration>.broadcast();
  Stream<Duration> get onProgressStream => _onProgressController.stream;
  Future<void> initRecorder({
    required Function(String error) onFailed,
  }) async {
    try {
      // Check and request permission
      bool hasPermission =
          await requestMicrophonePermission(onFailed: onFailed);
      if (!hasPermission) {
        return;
      }

      await _recorder.openRecorder();
      isRecorderInitialized = true;
    } catch (e) {
      onFailed('Failed to initialize recorder: $e');
    }
  }

  /// Check current microphone permission status
  Future<PermissionStatus> checkMicrophonePermission() async {
    return await Permission.microphone.status;
  }

  // /// Request microphone permission with proper handling

  static Future<bool> requestMicrophonePermission({
    required Function(String error) onFailed,
  }) async {
    try {
      if (Platform.isIOS) {
        // Always call native method first for reliability
        final granted = await _channel.invokeMethod<bool>('requestMic');
        if (granted == true) return true;

        onFailed(
            'Microphone permission denied. Please enable it in iOS Settings.');
        return false;
      } else {
        // For Android, just use permission_handler
        final status = await Permission.microphone.request();
        if (status.isGranted) return true;

        if (status.isPermanentlyDenied) {
          onFailed(
              'Microphone permission permanently denied. Please enable it in settings.');
          return false;
        }

        onFailed('Microphone permission denied.');
        return false;
      }
    } catch (e) {
      onFailed('Failed to request microphone permission: $e');
      return false;
    }
  }

  // Future<bool> requestMicrophonePermission({
  //   required Function(String error) onFailed,
  // }) async {
  //   try {
  //     // First check current status
  //     PermissionStatus status = await Permission.microphone.status;
  //
  //     if (status == PermissionStatus.granted) {
  //       return true;
  //     }
  //
  //     if (status == PermissionStatus.permanentlyDenied) {
  //       onFailed(
  //           'Microphone permission permanently denied. Please enable it in settings.');
  //       return false;
  //     }
  //
  //     // Request permission
  //     final result = await Permission.microphone.request();
  //
  //     switch (result) {
  //       case PermissionStatus.granted:
  //         return true;
  //       case PermissionStatus.denied:
  //         onFailed('Microphone permission denied');
  //         return false;
  //       case PermissionStatus.permanentlyDenied:
  //         onFailed(
  //             'Microphone permission permanently denied. Please enable it in settings.');
  //         return false;
  //       case PermissionStatus.restricted:
  //         onFailed('Microphone permission restricted');
  //         return false;
  //       default:
  //         onFailed('Unknown permission status');
  //         return false;
  //     }
  //   } catch (e) {
  //     onFailed('Failed to request microphone permission: $e');
  //     return false;
  //   }
  // }

  Future<void> startRecording({
    required Function(String path) onSuccess,
    required Function(String error) onFailed,
    Function(Duration duration)? onProgress,
  }) async {
    try {
      // Always check permissions before starting recording
      bool hasPermission =
          await requestMicrophonePermission(onFailed: onFailed);
      if (!hasPermission) {
        return;
      }

      if (!isRecorderInitialized) {
        await initRecorder(onFailed: onFailed);
      }

      final dir = await getTemporaryDirectory();
      String path =
          '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.aac';

      await _recorder.startRecorder(
        toFile: path,
        codec: Codec.aacMP4,
      );

      _recorderSubscription = _recorder.onProgress!.listen((event) {
        _recordingDuration = event.duration;
        _onProgressController.add(_recordingDuration);
        if (onProgress != null) {
          onProgress(_recordingDuration);
        }
      });

      onSuccess(path); // Notify successful start with file path
    } catch (e) {
      onFailed('Recording failed to start: $e');
    }
  }

  Future<void> stopRecording({
    required Function(String path) onSuccess,
    required Function(String error) onFailed,
  }) async {
    try {
      _recorderSubscription?.cancel();
      final path = await _recorder.stopRecorder();
      if (path != null) {
        onSuccess(path);
      } else {
        onFailed('Recording path is null');
      }
    } catch (e) {
      onFailed('Failed to stop recording: $e');
    }
  }

  void dispose() {
    _recorderSubscription?.cancel();
    _onProgressController.close();
    _recorder.closeRecorder();
  }
}
