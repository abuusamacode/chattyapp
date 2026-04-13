import 'package:flutter/material.dart';

class LoadingIndicatorDialog {
  final BuildContext context;
  LoadingIndicatorDialog(this.context);

  void show() {
    // Show progress indicator
    showDialog(
      barrierDismissible: false,
        context: context,
        builder: (context) {
          return Center(
            child: CircularProgressIndicator.adaptive(),
          );
        });
  }

  void hide() {
    // Hide progress indicator
    try {
      final navigator = Navigator.of(context, rootNavigator: false);
      if (navigator.canPop()) {
        navigator.pop();
      }
    } catch (_) {
      // Silently ignore if context is no longer valid
    }
  }
}
