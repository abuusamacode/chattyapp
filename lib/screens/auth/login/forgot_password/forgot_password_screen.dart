import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/app_data/validator/validator.dart';
import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/login/service/login_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 20.h,
                ),
                Text(
                  AppLocalizations.of(context)!.forgotPassword,
                  style: textTheme.titleLarge?.copyWith(fontSize: 35.sp),
                ),
                SizedBox(
                  height: 20.h,
                ),
                Text(
                    AppLocalizations.of(context)!.pleaseEnterYourEmailAddressPhoneUsernameToResetYourPassword,
                    style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp)),
                SizedBox(
                  height: 20.h,
                ),
                CustomFormField(
                  validator: Validator().emptyValidator,
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                  hintText: AppLocalizations.of(context)!.usernamePhoneEmail,
                ),
                SizedBox(
                  height: 40.h,
                ),
                CustomMainButton(
                    buttonText: AppLocalizations.of(context)!.sendResetLink,
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        LoadingIndicatorDialog(context).show();
                        await LoginService().resetPassword(
                            identifier: _emailController.text.trim(),
                            onSuccess: (msg) {
                              LoadingIndicatorDialog(context).hide();
                              CustomSnackBar(context)
                                  .show(message: msg, isError: false);
                            },
                            onNotVerifiedEmail: () {
                              LoadingIndicatorDialog(context).hide();
                              Navigator.pushNamed(
                                  context, AppRoutes.updatePasswordByPhone,
                                  arguments: {
                                    'identifier': _emailController.text.trim()
                                  } // Pass the original identifier
                                  );
                            },
                            onFailed: (error) {
                              LoadingIndicatorDialog(context).hide();
                              CustomSnackBar(context).show(message: error);
                            });
                      }
                    }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
