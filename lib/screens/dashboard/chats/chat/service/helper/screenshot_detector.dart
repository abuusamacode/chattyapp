import 'package:flutter/services.dart';

class ScreenshotDetector {
  static const MethodChannel _channel =
      MethodChannel('com.chattick.app/screenshot');

  static void startListening(void Function() onScreenshot) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'screenshotTaken') {
        onScreenshot();
      }
    });
  }

  /// Stop listening for screenshot events
  /// This removes the method call handler to prevent further callbacks
  static void stopListening() {
    _channel.setMethodCallHandler(null);
  }
}
