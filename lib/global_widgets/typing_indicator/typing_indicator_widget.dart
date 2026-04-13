import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Animated typing indicator widget that displays "typing..." with animated dots.
///
/// This widget provides a smooth, non-flickering animation similar to WhatsApp's
/// typing indicator. It uses an AnimatedOpacity for smooth fade-in/fade-out
/// transitions to prevent jarring UI changes.
class TypingIndicatorWidget extends StatefulWidget {
  /// Optional prefix text (e.g., "John is" for group chats)
  final String? prefix;

  /// Text style for the typing indicator
  final TextStyle? textStyle;

  /// Color for the typing indicator text
  final Color? color;

  /// Whether to show the animated dots
  final bool showDots;

  /// Whether the indicator is visible (controls fade animation)
  final bool isVisible;

  const TypingIndicatorWidget({
    super.key,
    this.prefix,
    this.textStyle,
    this.color,
    this.showDots = true,
    this.isVisible = true,
  });

  @override
  State<TypingIndicatorWidget> createState() => _TypingIndicatorWidgetState();
}

class _TypingIndicatorWidgetState extends State<TypingIndicatorWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.isVisible) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(TypingIndicatorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible != oldWidget.isVisible) {
      if (widget.isVisible) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final effectiveColor = widget.color ?? colorScheme.primary;
    final effectiveStyle = widget.textStyle ??
        textTheme.bodySmall?.copyWith(
          fontSize: 12.sp,
          color: effectiveColor,
          fontStyle: FontStyle.italic,
        );

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.prefix != null) ...[
            Text(
              widget.prefix!,
              style: effectiveStyle,
            ),
            SizedBox(width: 3.w),
          ],
          Text(
            'typing',
            style: effectiveStyle,
          ),
          if (widget.showDots) ...[
            SizedBox(width: 2.w),
            TypingDotsAnimation(color: effectiveColor),
          ],
        ],
      ),
    );
  }
}

/// Animated dots that bounce in sequence (like WhatsApp's typing indicator)
class TypingDotsAnimation extends StatefulWidget {
  /// Color of the dots
  final Color color;

  /// Size of each dot
  final double dotSize;

  /// Spacing between dots
  final double spacing;

  const TypingDotsAnimation({
    super.key,
    required this.color,
    this.dotSize = 4,
    this.spacing = 2,
  });

  @override
  State<TypingDotsAnimation> createState() => _TypingDotsAnimationState();
}

class _TypingDotsAnimationState extends State<TypingDotsAnimation>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _startAnimations();
  }

  void _initAnimations() {
    _controllers = List.generate(
      3,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 400),
        vsync: this,
      ),
    );

    _animations = _controllers.map((controller) {
      return Tween<double>(begin: 0, end: -4).animate(
        CurvedAnimation(
          parent: controller,
          curve: Curves.easeInOut,
        ),
      );
    }).toList();
  }

  void _startAnimations() async {
    while (mounted) {
      for (int i = 0; i < 3; i++) {
        if (!mounted) return;
        await Future.delayed(const Duration(milliseconds: 150));
        if (!mounted) return;
        _controllers[i].forward().then((_) {
          if (mounted) {
            _controllers[i].reverse();
          }
        });
      }
      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 300));
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _animations[index],
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _animations[index].value),
              child: Container(
                margin: EdgeInsets.only(
                  left: index == 0 ? 0 : widget.spacing,
                ),
                width: widget.dotSize,
                height: widget.dotSize,
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

/// A simple typing indicator text widget for conversation tiles
/// Uses opacity animation for smooth transitions
class TypingIndicatorText extends StatelessWidget {
  /// The text to display (e.g., "typing..." or "John is typing...")
  final String text;

  /// Text style
  final TextStyle? style;

  /// Whether the indicator is visible
  final bool isVisible;

  const TypingIndicatorText({
    super.key,
    this.text = 'typing...',
    this.style,
    this.isVisible = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final effectiveStyle = style ??
        textTheme.bodySmall?.copyWith(
          fontSize: 14.sp,
          color: colorScheme.primary,
          fontStyle: FontStyle.italic,
        );

    return AnimatedOpacity(
      opacity: isVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 200),
      child: Text(
        text,
        style: effectiveStyle,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// Wrapper widget that handles the visibility logic for typing indicators
/// with smooth fade transitions
class TypingIndicatorContainer extends StatelessWidget {
  /// Whether someone is typing
  final bool isTyping;

  /// Widget to show when typing
  final Widget typingWidget;

  /// Widget to show when not typing (e.g., regular status or last message)
  final Widget normalWidget;

  const TypingIndicatorContainer({
    super.key,
    required this.isTyping,
    required this.typingWidget,
    required this.normalWidget,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 200),
      crossFadeState:
          isTyping ? CrossFadeState.showFirst : CrossFadeState.showSecond,
      firstChild: typingWidget,
      secondChild: normalWidget,
      firstCurve: Curves.easeInOut,
      secondCurve: Curves.easeInOut,
      sizeCurve: Curves.easeInOut,
    );
  }
}

/// A WhatsApp-style typing bubble that appears above the chat input field.
/// Shows animated flowing dots inside a message bubble shape.
class TypingBubble extends StatelessWidget {
  /// Whether the typing bubble is visible
  final bool isTyping;

  /// Optional profile image URL
  final String? profileImageUrl;

  /// Optional name or prefix text to display
  final String? name;

  /// Background color of the bubble
  final Color? backgroundColor;

  const TypingBubble({
    super.key,
    required this.isTyping,
    this.profileImageUrl,
    this.name,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = backgroundColor ?? colorScheme.surfaceContainerHighest;

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: AnimatedOpacity(
        opacity: isTyping ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: isTyping
            ? Padding(
                padding: EdgeInsets.only(left: 16.w, bottom: 8.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Message bubble with dots
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(18.r),
                          topRight: Radius.circular(18.r),
                          bottomRight: Radius.circular(18.r),
                          bottomLeft: Radius.circular(4.r),
                        ),
                      ),
                      child: TypingDotsAnimation(
                        color: colorScheme.primary,
                        dotSize: 8,
                        spacing: 4,
                      ),
                    ),
                  ],
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
