// lib/features/auth/presentation/view/signup_view_body.dart

import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/custom_snackbar.dart';
import 'package:hudhud/features/auth/presentation/view/signin_view.dart';
import 'package:provider/provider.dart';
import 'package:hudhud/core/widgets/background_shapes.dart';
import 'package:hudhud/features/auth/presentation/controller/auth_controller.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/email_input.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/create_account_button.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';

class SignupViewBody extends StatefulWidget {
  const SignupViewBody({super.key});

  @override
  State<SignupViewBody> createState() => _SignupViewBodyState();
}

class _SignupViewBodyState extends State<SignupViewBody> {
  final _nameController = TextEditingController();         // ← NEW
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();                            // ← NEW
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp(AuthController authController) async {
    final name     = _nameController.text.trim();          // ← NEW
    final email    = _emailController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || username.isEmpty || password.isEmpty) { // ← add name
      CustomSnackBar.showWarning(
        context: context,
        message: 'الرجاء ملء جميع الحقول',
      );
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      CustomSnackBar.showWarning(
        context: context,
        message: 'الرجاء إدخال بريد إلكتروني صالح',
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await authController.signUp(
        username,
        password,
        context,
        email: email,
        name: name,                                        // ← NEW
      );

      if (authController.state == AuthState.error &&
          authController.errorMessage != null) {
        _handleSignUpError(authController.errorMessage!);
      }
    } catch (error) {
      CustomSnackBar.showError(
        context: context,
        message: 'حدث خطأ: $error',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleSignUpError(String errorMessage) {
    if (errorMessage.contains('اسم المستخدم والبريد الإلكتروني')) {
      _showUserExistsDialog(
        context,
        'اسم المستخدم والبريد الإلكتروني مسجلين مسبقاً',
        'يبدو أن كل من اسم المستخدم والبريد الإلكتروني مسجلين مسبقاً في نظامنا. '
            'إذا كان هذا حسابك، يمكنك تسجيل الدخول مباشرة.',
      );
    } else if (errorMessage.contains('اسم المستخدم')) {
      _showUserExistsDialog(
        context,
        'اسم المستخدم مسجل مسبقاً',
        'اسم المستخدم "${_usernameController.text}" مسجل مسبقاً. '
            'الرجاء اختيار اسم مستخدم آخر.',
      );
    } else if (errorMessage.contains('البريد الإلكتروني')) {
      _showUserExistsDialog(
        context,
        'البريد الإلكتروني مسجل مسبقاً',
        'البريد الإلكتروني "${_emailController.text}" مسجل مسبقاً. '
            'إذا كان هذا حسابك، يمكنك تسجيل الدخول مباشرة.',
      );
    } else {
      CustomSnackBar.showError(context: context, message: errorMessage);
    }
  }

  void _showUserExistsDialog(
      BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: AppColors.primaryBackground(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: AppColors.borderColor(context), width: 1),
            ),
            titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            actionsPadding: const EdgeInsets.all(24),
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primaryButton.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.person_search,
                      color: AppColors.primaryButton, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(title, style: AppTextStyles.bold16(context))),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message,
                    style: AppTextStyles.regular14(context),
                    textAlign: TextAlign.right),
              ],
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        if (title.contains('اسم المستخدم والبريد')) {
                          _usernameController.clear();
                          _emailController.clear();
                        } else if (title.contains('اسم المستخدم')) {
                          _usernameController.clear();
                        } else if (title.contains('البريد الإلكتروني')) {
                          _emailController.clear();
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryText(context),
                        side:
                            BorderSide(color: AppColors.borderColor(context)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text('إعادة المحاولة',
                          style: AppTextStyles.medium14(context)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.pushReplacementNamed(
                            context, SigninView.routeName);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text('تسجيل الدخول',
                          style: AppTextStyles.medium14(context)
                              .copyWith(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authController = Provider.of<AuthController>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF333333)
          : const Color(0xFFFFFFFF),
      body: Stack(
        children: [
          const BackgroundShapes(),
          SafeArea(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  const SizedBox(height: 150),
                  Text('انشاء حساب', style: AppTextStyles.bold30(context)),
                  const SizedBox(height: 8),
                  Text('مرحبا بك في هدهد',
                      style: AppTextStyles.medium14(context)),
                  const SizedBox(height: 40),
                  // ↓ NEW — name field first
                  EmailOrUsernameInput(
                    hintText: 'الاسم الكامل',
                    controller: _nameController,
                  ),
                  EmailOrUsernameInput(
                    hintText: 'البريد الإلكتروني',
                    controller: _emailController,
                  ),
                  EmailOrUsernameInput(
                    hintText: 'اسم المستخدم',
                    controller: _usernameController,
                  ),
                  PasswordInput(controller: _passwordController),
                  const SizedBox(height: 30),
                  CreateAccountButton(
                    text: 'انشاء حساب',
                    onPressed: () => _handleSignUp(authController),
                    isLoading: _isLoading,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text('أو',
                            style: AppTextStyles.medium16(context)),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () => Navigator.pushReplacementNamed(
                            context, SigninView.routeName),
                    child: Text('تسجيل دخول',
                        style: AppTextStyles.bold16(context)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}