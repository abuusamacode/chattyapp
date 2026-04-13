import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// TEMPORARY: Screen to link phone number to email-authenticated user
///
/// This is a temporary workaround to link a phone number to accounts
/// that were created with email authentication but lost their phone auth.
///
/// Flow:
/// 1. User signs in with email first
/// 2. Enter phone number
/// 3. Receive OTP via SMS
/// 4. Enter OTP to complete linking
/// 5. Phone is now linked to Firebase Auth user via linkWithCredential()
class TemporaryPhoneLinkingScreen extends StatefulWidget {
  const TemporaryPhoneLinkingScreen({super.key});

  @override
  State<TemporaryPhoneLinkingScreen> createState() =>
      _TemporaryPhoneLinkingScreenState();
}

class _TemporaryPhoneLinkingScreenState
    extends State<TemporaryPhoneLinkingScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool _isSignedIn = false;
  bool _showPassword = false;
  bool _showOTPStep = false;
  String? _currentUserEmail;
  String? _pendingPhoneNumber;
  String? _verificationId;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _signInWithEmail() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      CustomSnackBar(context).show(
        message: 'Please enter email and password',
        isError: true,
      );
      return;
    }

    if (!email.contains('@')) {
      CustomSnackBar(context).show(
        message: 'Please enter a valid email',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      setState(() {
        _isSignedIn = true;
        _currentUserEmail = email;
        _passwordController.clear();
      });

      CustomSnackBar(context).show(
        message: 'Signed in successfully!',
        isError: false,
      );
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Failed to sign in';

      if (e.code == 'user-not-found') {
        errorMessage = 'No account found with this email';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Incorrect password';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Invalid email format';
      } else if (e.code == 'user-disabled') {
        errorMessage = 'This account has been disabled';
      } else if (e.code == 'too-many-requests') {
        errorMessage = 'Too many login attempts. Try again later';
      }

      CustomSnackBar(context).show(
        message: errorMessage,
        isError: true,
      );
    } catch (e) {
      CustomSnackBar(context).show(
        message: 'Error: ${e.toString()}',
        isError: true,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendOTP() async {
    final phoneNumber = _phoneController.text.trim();

    if (phoneNumber.isEmpty) {
      CustomSnackBar(context).show(
        message: 'Please enter a phone number',
        isError: true,
      );
      return;
    }

    if (!phoneNumber.startsWith('+')) {
      CustomSnackBar(context).show(
        message: 'Please include country code (e.g., +92)',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    await _authService.sendOTPToLinkPhone(
      phoneNumber: phoneNumber,
      onCodeSent: (verificationId) {
        setState(() {
          _isLoading = false;
          _showOTPStep = true;
          _pendingPhoneNumber = phoneNumber;
          _verificationId = verificationId;
        });

        CustomSnackBar(context).show(
          message: 'OTP sent to $phoneNumber',
          isError: false,
        );
      },
      onError: (error) {
        setState(() => _isLoading = false);
        CustomSnackBar(context).show(
          message: 'Error: $error',
          isError: true,
        );
      },
    );
  }

  Future<void> _verifyOTPAndLink() async {
    final otp = _otpController.text.trim();

    if (otp.isEmpty || otp.length != 6) {
      CustomSnackBar(context).show(
        message: 'Please enter 6-digit OTP',
        isError: true,
      );
      return;
    }

    if (_verificationId == null) {
      CustomSnackBar(context).show(
        message: 'Verification ID expired. Please try again.',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    await _authService.linkPhoneWithOTP(
      verificationId: _verificationId!,
      smsCode: otp,
      onSuccess: () {
        setState(() => _isLoading = false);
        CustomSnackBar(context).show(
          message: 'Phone linked successfully!',
          isError: false,
        );

        // Show success dialog
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => AlertDialog(
                title: const Text('✅ Success!'),
                content: Text(
                  'Your phone number has been successfully linked to your Firebase Auth account.\n\n'
                  'Email: $_currentUserEmail\n'
                  'Phone: $_pendingPhoneNumber\n\n'
                  'You can now sign in using either email or phone.',
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: const Text('Done'),
                  ),
                ],
              ),
            );
          }
        });
      },
      onError: (error) {
        setState(() => _isLoading = false);
        CustomSnackBar(context).show(
          message: 'Verification failed: $error',
          isError: true,
        );
      },
    );
  }

  void _signOut() async {
    await _auth.signOut();
    setState(() {
      _isSignedIn = false;
      _showOTPStep = false;
      _currentUserEmail = null;
      _pendingPhoneNumber = null;
      _verificationId = null;
      _emailController.clear();
      _phoneController.clear();
      _otpController.clear();
    });
  }

  void _backToPhoneEntry() {
    setState(() {
      _showOTPStep = false;
      _otpController.clear();
      _verificationId = null;
    });
  }

  Widget _buildOTPForm(TextTheme textTheme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Step 3 header
        Text(
          'Step 3: Verify Your Phone',
          style: textTheme.titleMedium,
        ),
        SizedBox(height: 8.h),
        Text(
          'Enter the 6-digit OTP sent to $_pendingPhoneNumber',
          style: textTheme.bodySmall,
        ),
        SizedBox(height: 24.h),

        // OTP field
        Text('OTP Code', style: textTheme.labelLarge),
        SizedBox(height: 8.h),
        TextField(
          controller: _otpController,
          enabled: !_isLoading,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: '000000',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            prefixIcon: const Icon(Icons.security),
            counterText: '',
          ),
          style: textTheme.headlineSmall,
        ),
        SizedBox(height: 32.h),

        // Verify button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _verifyOTPAndLink,
            icon: _isLoading
                ? SizedBox(
                    height: 20.h,
                    width: 20.h,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.check),
            label: Text(_isLoading ? 'Verifying...' : 'Verify & Link Phone'),
          ),
        ),
        SizedBox(height: 12.h),

        // Back button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _isLoading ? null : _backToPhoneEntry,
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back to Phone Entry'),
          ),
        ),
        SizedBox(height: 16.h),

        // Info card
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'What happens next:',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                '• We\'ll verify your phone number via OTP\n'
                '• Your phone will be linked to Firebase Auth\n'
                '• You\'ll be able to sign in with either:\n'
                '  - Email: $_currentUserEmail\n'
                '  - Phone: $_pendingPhoneNumber',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Link Phone Number (Temporary)'),
        actions: _isSignedIn
            ? [
                TextButton(
                  onPressed: _signOut,
                  child: Text(
                    'Sign Out',
                    style: TextStyle(color: colorScheme.primary),
                  ),
                ),
              ]
            : null,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: _isSignedIn
            ? _buildPhoneLinkingForm(textTheme, colorScheme)
            : _buildSignInForm(textTheme, colorScheme),
      ),
    );
  }

  Widget _buildSignInForm(TextTheme textTheme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Info card
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: colorScheme.onPrimaryContainer,
                size: 24.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Step 1: Sign in with your email to proceed with phone linking',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),

        // Email field
        Text('Email Address', style: textTheme.labelLarge),
        SizedBox(height: 8.h),
        TextField(
          controller: _emailController,
          enabled: !_isLoading,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'your@email.com',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            prefixIcon: const Icon(Icons.email),
          ),
        ),
        SizedBox(height: 16.h),

        // Password field
        Text('Password', style: textTheme.labelLarge),
        SizedBox(height: 8.h),
        TextField(
          controller: _passwordController,
          enabled: !_isLoading,
          obscureText: !_showPassword,
          decoration: InputDecoration(
            hintText: 'Enter your password',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            prefixIcon: const Icon(Icons.lock),
            suffixIcon: IconButton(
              icon: Icon(
                _showPassword ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () => setState(() => _showPassword = !_showPassword),
            ),
          ),
        ),
        SizedBox(height: 32.h),

        // Sign in button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _signInWithEmail,
            icon: _isLoading
                ? SizedBox(
                    height: 20.h,
                    width: 20.h,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.login),
            label: Text(_isLoading ? 'Signing in...' : 'Sign In with Email'),
          ),
        ),
        SizedBox(height: 16.h),

        // Warning card
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: colorScheme.error),
          ),
          child: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: colorScheme.error,
                size: 20.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Use the email and password you used to create your account',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneLinkingForm(TextTheme textTheme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Success card
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.green),
          ),
          child: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 24.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Signed in successfully!',
                      style: textTheme.labelMedium?.copyWith(
                        color: Colors.green[900],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _currentUserEmail ?? '',
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.green[900],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),

        // Step 2 header
        Text(
          'Step 2: Link Your Phone Number',
          style: textTheme.titleMedium,
        ),
        SizedBox(height: 8.h),
        Text(
          'Enter the phone number you want to link to this email account',
          style: textTheme.bodySmall,
        ),
        SizedBox(height: 16.h),

        // Phone input field
        Text('Phone Number', style: textTheme.labelLarge),
        SizedBox(height: 8.h),
        TextField(
          controller: _phoneController,
          enabled: !_isLoading,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: '+92xxxxxxxxxx',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            prefixIcon: const Icon(Icons.phone),
          ),
        ),
        SizedBox(height: 32.h),

        // Link button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _sendOTP,
            icon: _isLoading
                ? SizedBox(
                    height: 20.h,
                    width: 20.h,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.link),
            label: Text(_isLoading ? 'Sending OTP...' : 'Send OTP'),
          ),
        ),
        SizedBox(height: 16.h),

        // Show OTP form if step is active
        if (_showOTPStep) ...[
          SizedBox(height: 24.h),
          Divider(),
          SizedBox(height: 24.h),
          _buildOTPForm(textTheme, colorScheme),
        ],
        SizedBox(height: 16.h),

        // Info card
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'What happens next:',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                '• Your phone will be linked to this email account\n'
                '• You can sign in using either email or phone\n'
                '• Phone format: +[country code][number]\n'
                '• Example: +92 300 1234567',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
