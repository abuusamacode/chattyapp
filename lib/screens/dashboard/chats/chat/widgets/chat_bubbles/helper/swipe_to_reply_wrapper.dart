import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A wrapper widget that adds WhatsApp-style swipe-to-reply animation
/// Swipes from left to right to trigger reply action
class SwipeToReplyWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback onReply;
  final bool isFromMe;

  const SwipeToReplyWrapper({
    super.key,
    required this.child,
    required this.onReply,
    this.isFromMe = false,
  });

  @override
  State<SwipeToReplyWrapper> createState() => _SwipeToReplyWrapperState();
}

class _SwipeToReplyWrapperState extends State<SwipeToReplyWrapper>
    with SingleTickerProviderStateMixin {
  double _dragOffset = 0.0;
  static const double _maxDragDistance = 80.0;
  static const double _replyTriggerThreshold = 60.0;

  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _animation = Tween<double>(begin: 0.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    )..addListener(() {
        setState(() {
          _dragOffset = _animation.value;
        });
      });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    setState(() {
      // Only allow left-to-right swipe (positive delta)
      if (details.delta.dx > 0) {
        _dragOffset =
            (_dragOffset + details.delta.dx).clamp(0.0, _maxDragDistance);
      } else if (details.delta.dx < 0 && _dragOffset > 0) {
        // Allow dragging back
        _dragOffset =
            (_dragOffset + details.delta.dx).clamp(0.0, _maxDragDistance);
      }
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    // Check if drag exceeded threshold to trigger reply
    if (_dragOffset >= _replyTriggerThreshold) {
      widget.onReply();
    }

    // Animate back to original position
    _animation = Tween<double>(
      begin: _dragOffset,
      end: 0.0,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Calculate icon opacity and scale based on drag offset
    final iconOpacity = (_dragOffset / _replyTriggerThreshold).clamp(0.0, 1.0);
    final iconScale = 0.5 + (iconOpacity * 0.5); // Scale from 0.5 to 1.0

    return GestureDetector(
      onHorizontalDragUpdate: _onHorizontalDragUpdate,
      onHorizontalDragEnd: _onHorizontalDragEnd,
      child: Stack(
        alignment:
            widget.isFromMe ? Alignment.centerRight : Alignment.centerLeft,
        children: [
          // Reply icon that appears behind the message
          if (_dragOffset > 0)
            Positioned(
              left: widget.isFromMe ? null : 10.w,
              right: widget.isFromMe ? 10.w : null,
              child: Opacity(
                opacity: iconOpacity,
                child: Transform.scale(
                  scale: iconScale,
                  child: Icon(
                    Icons.reply_rounded,
                    color: colorScheme.primary,
                    size: 24.sp,
                  ),
                ),
              ),
            ),
          // The actual message that slides
          Transform.translate(
            offset: Offset(_dragOffset, 0),
            child: widget.child,
          ),
        ],
      ),
    );
  }
}
