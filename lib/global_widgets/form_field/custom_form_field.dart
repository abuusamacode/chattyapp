import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';

class CustomFormField extends StatefulWidget {
  final String hintText;
  final bool showSuffixIcon;
  final Widget? suffixIcon;
  final int maxLine;
  final Function()? onTap;
  final FocusNode? focusNode;
  final Function(String)? onChanged;
  final Color? fillColor;
  final TextInputType? keyboardType;
  final bool readOnly;
  final bool autofocus;
  final bool obscureText;
  final Widget? prefixIcon;
  final bool disableOnTapOutside;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;

  const CustomFormField({
    super.key,
    required this.hintText,
    this.autofocus = false,
    this.focusNode,
    this.showSuffixIcon = false,
    this.controller,
    this.disableOnTapOutside = false,
    this.readOnly = false,
    this.maxLine = 1,
    this.suffixIcon,
    this.onTap,
    this.fillColor,
    this.obscureText = false,
    this.validator,
    this.prefixIcon,
    this.keyboardType,
    this.onChanged,
    this.inputFormatters,
  });

  @override
  CustomFormFieldState createState() => CustomFormFieldState();
}

class CustomFormFieldState extends State<CustomFormField> {
  bool _isObscured = false;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return TextFormField(
      style: textTheme.bodySmall?.copyWith(fontSize: 16.sp),
      focusNode: widget.focusNode,
      onChanged: widget.onChanged,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: widget.validator,
      onTap: widget.onTap,
      keyboardType: widget.keyboardType,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.obscureText ? 1 : widget.maxLine,
      minLines: 1,
      controller: widget.controller,
      cursorErrorColor: colorScheme.tertiary,
      cursorColor: colorScheme.tertiary,
      obscureText: _isObscured,
      inputFormatters: widget.inputFormatters,
      textInputAction:
          widget.maxLine > 1 ? TextInputAction.newline : TextInputAction.done,
      // Handle tap outside conditionally based on disableOnTapOutside
      onTapOutside: widget.disableOnTapOutside
          ? null
          : (PointerEvent event) {
              FocusScope.of(context).unfocus();
            },
      decoration: InputDecoration(
        errorStyle: textTheme.bodySmall?.copyWith(
          fontSize: 12.sp,
          color: colorScheme.error,
        ),
        hintText: widget.hintText,
        hintStyle: textTheme.bodySmall?.copyWith(
          fontSize: 16.sp,
          color: colorScheme.secondaryFixed,
        ),
        prefixIcon: widget.prefixIcon,
        suffixIcon: widget.showSuffixIcon
            ? widget.obscureText
                ? IconButton(
                    icon: Icon(
                      _isObscured
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: colorScheme.primary,
                    ),
                    onPressed: () {
                      setState(() {
                        _isObscured = !_isObscured;
                      });
                    },
                  )
                : widget.suffixIcon ??
                    Container(
                      margin: EdgeInsets.all(7.h),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        Icons.search,
                        color: colorScheme.onSurface,
                      ),
                    )
            : null,
        filled: true,
        fillColor: widget.fillColor ?? colorScheme.secondaryContainer,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: widget.maxLine > 1 ? 12.h : 16.h,
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide(
            color: colorScheme.outline,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: colorScheme.outline,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
