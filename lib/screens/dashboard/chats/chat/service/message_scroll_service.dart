import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../model/base_message.dart';

/// Service class that provides message scrolling functionality
class MessageScrollService {
  static const double _messageHeightEstimate = 80.0;
  static const Duration _scrollDuration = Duration(milliseconds: 500);
  static const Duration _highlightDuration = Duration(seconds: 2);

  /// Find the index of a message in the list by messageId
  static int? findMessageIndex(List<BaseMessage> messages, String messageId) {
    for (int i = 0; i < messages.length; i++) {
      if (messages[i].messageId == messageId) {
        return i;
      }
    }
    return null;
  }

  /// Calculate scroll position for a given message index
  static double calculateScrollPosition({
    required int messageIndex,
    required int totalMessages,
    required double viewportHeight,
  }) {
    // Estimate the position based on message index
    final estimatedPosition = messageIndex * _messageHeightEstimate;

    // Center the message in the viewport if possible
    final centeredPosition = estimatedPosition - (viewportHeight / 2);

    return centeredPosition.clamp(0.0, double.infinity);
  }

  /// Scroll to a specific message with animation
  static Future<bool> scrollToMessage({
    required ScrollController scrollController,
    required List<BaseMessage> messages,
    required String messageId,
    VoidCallback? onMessageFound,
    VoidCallback? onMessageNotFound,
  }) async {
    if (!scrollController.hasClients) {
      onMessageNotFound?.call();
      return false;
    }

    // Find the message index
    final messageIndex = findMessageIndex(messages, messageId);

    if (messageIndex == null) {
      onMessageNotFound?.call();
      return false;
    }

    // Calculate scroll position
    final viewportHeight = scrollController.position.viewportDimension;
    final scrollPosition = calculateScrollPosition(
      messageIndex: messageIndex,
      totalMessages: messages.length,
      viewportHeight: viewportHeight,
    );

    // Perform the scroll animation
    try {
      await scrollController.animateTo(
        scrollPosition,
        duration: _scrollDuration,
        curve: Curves.easeInOut,
      );

      onMessageFound?.call();
      return true;
    } catch (e) {
      print('Error scrolling to message: $e');
      onMessageNotFound?.call();
      return false;
    }
  }

  /// Create a highlight overlay widget for messages
  static Widget createHighlightOverlay({
    required BuildContext context,
    required VoidCallback onAnimationComplete,
  }) {
    return _MessageHighlightOverlay(
      onAnimationComplete: onAnimationComplete,
    );
  }
}

/// Mixin that provides scroll-to-message functionality for chat screens
mixin MessageScrollMixin {
  /// Abstract properties that implementing classes must provide
  ScrollController get messageScrollController;
  List<BaseMessage> get allMessages;
  void triggerRebuild();

  String? _highlightedMessageId;

  /// Check if a message is currently highlighted
  bool isMessageHighlighted(String messageId) {
    return _highlightedMessageId == messageId;
  }

  /// Show feedback when message is not found - implement in mixing class
  void showMessageNotFoundFeedback();

  /// Scroll to a specific message by messageId
  Future<void> scrollToMessage(String messageId) async {
    final success = await MessageScrollService.scrollToMessage(
      scrollController: messageScrollController,
      messages: allMessages,
      messageId: messageId,
      onMessageFound: () {
        // Highlight the message
        _highlightedMessageId = messageId;
        triggerRebuild();

        // Remove highlight after a delay
        Timer(MessageScrollService._highlightDuration, () {
          _highlightedMessageId = null;
          triggerRebuild();
        });
      },
      onMessageNotFound: () {
        showMessageNotFoundFeedback();
      },
    );

    if (!success) {
      print('Failed to scroll to message: $messageId');
    }
  }
}

/// Private widget for creating highlight animations
class _MessageHighlightOverlay extends StatefulWidget {
  final VoidCallback onAnimationComplete;

  const _MessageHighlightOverlay({
    required this.onAnimationComplete,
  });

  @override
  State<_MessageHighlightOverlay> createState() =>
      _MessageHighlightOverlayState();
}

class _MessageHighlightOverlayState extends State<_MessageHighlightOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: MessageScrollService._highlightDuration,
      vsync: this,
    );

    _opacityAnimation = Tween<double>(
      begin: 0.3,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    // Start animation
    _animationController.forward();

    // Call completion callback when animation ends
    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationComplete();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _opacityAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(_opacityAnimation.value),
            borderRadius: BorderRadius.circular(12.r),
          ),
        );
      },
    );
  }
}
