import 'package:flutter/material.dart';

import 'covered_overlay.dart';

/// A small wrapper that manages inline reveal state for text messages and
/// delegates media taps to a provided callback. For media messages we do not
/// reveal inline — we call [onMediaTap] so the caller can open a dedicated
/// viewer. For text messages tapping toggles between covered and revealed.
class Revealable extends StatefulWidget {
  final String messageId;
  final Widget child; // revealed widget
  final Widget
      coveredChild; // widget shown when covered (usually same child wrapped)
  final bool initiallyRevealed;
  final bool isMedia;
  final Future<void> Function()? onMediaTap;

  const Revealable({
    super.key,
    required this.messageId,
    required this.child,
    required this.coveredChild,
    this.initiallyRevealed = false,
    this.isMedia = false,
    this.onMediaTap,
  });

  @override
  State<Revealable> createState() => _RevealableState();
}

class _RevealableState extends State<Revealable> {
  late bool _revealed;

  @override
  void initState() {
    super.initState();
    _revealed = widget.initiallyRevealed;
  }

  @override
  void didUpdateWidget(covariant Revealable oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the parent changes the intended initial state (for example when a
    // message snapshot is added/updated), make sure the reveal state follows
    // the new intent. This keeps the UI consistent when messages are updated
    // after first build.
    if (oldWidget.initiallyRevealed != widget.initiallyRevealed) {
      _revealed = widget.initiallyRevealed;
    }
  }

  void _toggleReveal() {
    setState(() => _revealed = !_revealed);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isMedia) {
      // For media, show coveredChild when not revealed. Tapping coveredChild
      // calls onMediaTap (which should navigate to a full-screen viewer).
      if (_revealed) return widget.child;
      return CoveredOverlay(
        isMedia: true,
        onTap: () {
          if (widget.onMediaTap != null) widget.onMediaTap!();
          // We intentionally do NOT toggle _revealed for media to keep the list compact.
        },
        child: widget.coveredChild,
      );
    }

    // For text, tapping covered toggles reveal; tapping revealed toggles back.
    if (_revealed) {
      return GestureDetector(
        onTap: _toggleReveal,
        child: widget.child,
      );
    }

    return CoveredOverlay(
      isMedia: false,
      onTap: _toggleReveal,
      child: widget.coveredChild,
    );
  }
}
