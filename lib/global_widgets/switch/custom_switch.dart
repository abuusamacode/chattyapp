import 'package:flutter/material.dart';
class CustomSwitch extends StatelessWidget {
  final bool value;
  final Function()? onTap;
  const CustomSwitch({super.key, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        width: 37,
        height: 19,
        decoration: BoxDecoration(
          color: value ? colorScheme.primary : colorScheme.secondaryFixed,
          borderRadius: BorderRadius.circular(9.5),
        ),
        child: AnimatedAlign(
          duration: Duration(milliseconds: 300),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: EdgeInsets.all(2),
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: colorScheme.onSurface.withValues(alpha: 0.2),
                  blurRadius: 4,
                  spreadRadius: 0,
                  offset: Offset(0, 0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
