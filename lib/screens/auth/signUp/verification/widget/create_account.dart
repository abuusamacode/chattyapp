import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/app_data/validator/validator.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/auth/signUp/service/profile_setup_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CreateAccount extends StatelessWidget {
  final bool value;
  final String? Function(String?)? usernameValidator;
  final Function(bool?)? onChanged;
  final TextEditingController emailController;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final TextEditingController nameController;
  final TextEditingController? referralCodeController; // delete 9data

  const CreateAccount({
    super.key,
    required this.emailController,
    required this.usernameController,
    required this.passwordController,
    required this.value,
    this.onChanged,
    this.usernameValidator,
    required this.nameController,
    this.referralCodeController, // delete 9data
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomFormField(
          validator: Validator().nameValidator,
          controller: nameController,
          keyboardType: TextInputType.name,
          hintText: "Full Name",
        ),
        SizedBox(height: 12.h),
        StreamBuilder<bool>(
          stream: ProfileSetupService().isEmailTakenStream(
            emailController.text,
            AuthService().getCurrentUser()?.phoneNumber ?? "",
          ),
          builder: (context, snapshot) {
            final isTaken = snapshot.data == true;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomFormField(
                  validator: (value) {
                    final error = Validator().emailValidator(value);
                    if (error != null) return error;
                    if (isTaken) return "Email already in use";
                    return null;
                  },
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  hintText: "Email",
                ),
              ],
            );
          },
        ),
        SizedBox(height: 12.h),
        CustomFormField(
          validator: usernameValidator,
          keyboardType: TextInputType.name,
          controller: usernameController,
          hintText: "Username",
        ),
        SizedBox(height: 13.h),
        CustomFormField(
          validator: Validator().passwordValidator,
          keyboardType: TextInputType.visiblePassword,
          controller: passwordController,
          hintText: "Password",
          showSuffixIcon: true,
          obscureText: true,
        ),
        SizedBox(height: 13.h),
        CustomFormField(
          validator: (value) {
            if (value != passwordController.text.trim()) {
              return "Password does not match";
            }
            return null;
          },
          keyboardType: TextInputType.visiblePassword,
          hintText: "Confirm Password",
          showSuffixIcon: true,
          obscureText: true,
        ),
        SizedBox(height: 30.h),
        // delete 9data
        if (referralCodeController != null) ...[
          SizedBox(height: 10.h),
          CustomFormField(
            controller: referralCodeController,
            keyboardType: TextInputType.text,
            hintText: "Referral Code (Optional)",
            validator: (value) {
              // Optional field - only validate if not empty
              if (value == null || value.trim().isEmpty) {
                return null;
              }
              // Basic validation: alphanumeric, 4-20 characters
              if (value.length < 4) {
                return "Referral code must be at least 4 characters";
              }
              if (value.length > 20) {
                return "Referral code must be less than 20 characters";
              }
              if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(value)) {
                return "Referral code can only contain letters, numbers, - and _";
              }
              return null;
            },
          ),
        ],
        Row(
          children: [
            Checkbox(
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              side: BorderSide(
                color: colorScheme.primary,
                width: 1.5,
              ),
              activeColor: colorScheme.primary,
              value: value,
              onChanged: onChanged,
            ),
            SizedBox(width: 5.w),
            Expanded(
              child: RichText(
                text: TextSpan(
                  text: 'By checking this checkbox, you agree to our ',
                  style: textTheme.bodySmall?.copyWith(fontSize: 14.sp),
                  children: [
                    TextSpan(
                      text: 'Terms of Use, Privacy Statement.',
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 14.sp,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
