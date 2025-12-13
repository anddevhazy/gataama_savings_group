import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/auth_service.dart';

class SignUp extends StatefulWidget {
  const SignUp({Key? key}) : super(key: key);

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _emailFormKey = GlobalKey<FormState>();
  final _phoneFormKey = GlobalKey<FormState>();

  // Email signup controllers
  final _fullNameEmailController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Phone signup controllers
  final _fullNamePhoneController = TextEditingController();
  final _phoneController = TextEditingController();

  final _authService = AuthService.instance;

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;
  bool _agreedToTermsEmail = false;
  bool _agreedToTermsPhone = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _errorMessage = null; // Clear error when switching tabs
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fullNameEmailController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNamePhoneController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleEmailSignUp() async {
    if (!_emailFormKey.currentState!.validate()) return;

    if (!_agreedToTermsEmail) {
      setState(() {
        _errorMessage = 'Please agree to the Terms and Conditions';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _fullNameEmailController.text.trim(),
      );

      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.dashboardHome);
      }
    } catch (e) {
      setState(() {
        _errorMessage =
            e.toString().replaceAll('Exception: Sign up failed: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _handlePhoneSignUp() async {
    if (!_phoneFormKey.currentState!.validate()) return;

    if (!_agreedToTermsPhone) {
      setState(() {
        _errorMessage = 'Please agree to the Terms and Conditions';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final phoneNumber = _phoneController.text.trim();
      final fullName = _fullNamePhoneController.text.trim();

      // Send OTP
      await _authService.signUpWithPhone(
        phoneNumber: phoneNumber,
        fullName: fullName,
      );

      if (mounted) {
        // Navigate to OTP verification screen
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.otpVerification,
          arguments: {
            'phoneNumber': phoneNumber,
            'fullName': fullName,
            'isSignUp': true,
          },
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage =
            e.toString().replaceAll('Exception: Phone signup failed: ', '');
        _isLoading = false;
      });
    }
  }

  void _navigateToSignIn() {
    Navigator.pushReplacementNamed(context, AppRoutes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: const CustomAppBar(
        variant: CustomAppBarVariant.withBackButton,
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 2.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.lightTheme.primaryColor,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Join your savings group community',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 3.h),

            // Tab Bar
            Container(
              margin: EdgeInsets.symmetric(horizontal: 5.w),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: theme.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey[700],
                labelStyle: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(text: 'Email'),
                  Tab(text: 'Phone Number'),
                ],
              ),
            ),
            SizedBox(height: 2.h),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildEmailSignupForm(theme),
                  _buildPhoneSignupForm(theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailSignupForm(ThemeData theme) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 5.w),
      child: Form(
        key: _emailFormKey,
        child: Column(
          children: [
            // Full Name Field
            TextFormField(
              controller: _fullNameEmailController,
              textCapitalization: TextCapitalization.words,
              decoration: _inputDecoration(
                labelText: 'Full Name',
                hintText: 'Enter your full name',
                prefixIcon: Icons.person_outline,
                theme: theme,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your full name';
                }
                if (value.trim().split(' ').length < 2) {
                  return 'Please enter your full name (first and last name)';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),

            // Email Field
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: _inputDecoration(
                labelText: 'Email',
                hintText: 'Enter your email',
                prefixIcon: Icons.email_outlined,
                theme: theme,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                }
                if (!value.contains('@') || !value.contains('.')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),

            // Password Field
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: _inputDecoration(
                labelText: 'Password',
                hintText: 'Create a password',
                prefixIcon: Icons.lock_outline,
                theme: theme,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),

            // Confirm Password Field
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              decoration: _inputDecoration(
                labelText: 'Confirm Password',
                hintText: 'Re-enter your password',
                prefixIcon: Icons.lock_outline,
                theme: theme,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please confirm your password';
                }
                if (value != _passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),

            _buildTermsCheckbox(_agreedToTermsEmail, (value) {
              setState(() {
                _agreedToTermsEmail = value ?? false;
              });
            }, theme),

            if (_errorMessage != null) _buildErrorMessage(),

            SizedBox(height: 2.h),

            _buildSignUpButton(() => _handleEmailSignUp(), theme),

            SizedBox(height: 2.h),

            _buildSignInLink(),

            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneSignupForm(ThemeData theme) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 5.w),
      child: Form(
        key: _phoneFormKey,
        child: Column(
          children: [
            // Full Name Field
            TextFormField(
              controller: _fullNamePhoneController,
              textCapitalization: TextCapitalization.words,
              decoration: _inputDecoration(
                labelText: 'Full Name',
                hintText: 'Enter your full name',
                prefixIcon: Icons.person_outline,
                theme: theme,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your full name';
                }
                if (value.trim().split(' ').length < 2) {
                  return 'Please enter your full name (first and last name)';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),

            // Phone Number Field
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: _inputDecoration(
                labelText: 'Phone Number',
                hintText: '+256 700 000 000',
                prefixIcon: Icons.phone_outlined,
                theme: theme,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your phone number';
                }
                // Basic validation for phone number (should start with + and have digits)
                if (!value.startsWith('+')) {
                  return 'Phone number should start with country code (+256)';
                }
                if (value.replaceAll(RegExp(r'[^\d]'), '').length < 10) {
                  return 'Please enter a valid phone number';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),

            // Info message
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue, size: 20.sp),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Text(
                      'We will send you a 6-digit verification code via SMS',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 2.h),

            _buildTermsCheckbox(_agreedToTermsPhone, (value) {
              setState(() {
                _agreedToTermsPhone = value ?? false;
              });
            }, theme),

            if (_errorMessage != null) _buildErrorMessage(),

            SizedBox(height: 2.h),

            _buildSignUpButton(() => _handlePhoneSignUp(), theme),

            SizedBox(height: 2.h),

            _buildSignInLink(),

            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String labelText,
    required String hintText,
    required IconData prefixIcon,
    required ThemeData theme,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefixIcon: Icon(prefixIcon, color: AppTheme.lightTheme.primaryColor),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            BorderSide(color: AppTheme.lightTheme.primaryColor, width: 2),
      ),
    );
  }

  Widget _buildTermsCheckbox(
      bool value, Function(bool?) onChanged, ThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: value,
          onChanged: onChanged,
          activeColor: AppTheme.lightTheme.primaryColor,
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 1.5.h),
            child: Text(
              'I agree to the Terms and Conditions and Privacy Policy',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey[700],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorMessage() {
    return Column(
      children: [
        SizedBox(height: 2.h),
        Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.red[300]!),
          ),
          child: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 20.sp),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Colors.red[700], fontSize: 12.sp),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSignUpButton(VoidCallback onPressed, ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      height: 6.h,
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.lightTheme.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: _isLoading
            ? SizedBox(
                height: 2.5.h,
                width: 2.5.h,
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                'Create Account',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildSignInLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: TextStyle(
            fontSize: 13.sp,
            color: Colors.grey[600],
          ),
        ),
        TextButton(
          onPressed: _navigateToSignIn,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'Sign In',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.primaryColor,
            ),
          ),
        ),
      ],
    );
  }
}
