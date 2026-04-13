import 'package:flutter/material.dart';

class AppDecorations {
  BoxDecoration getContainerBoxDecoration({
    required BuildContext buildContext,
    Color? color,
    Color? borderColor,
    double radius = 12,
}) {
    final colorScheme = Theme.of(buildContext).colorScheme;
    return BoxDecoration(
      color: color?? colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor?? colorScheme.outline,
      ),
    );
  }
}