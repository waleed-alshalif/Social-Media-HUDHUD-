import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/custom_snackbar.dart';
import 'package:hudhud/core/widgets/background_shapes.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/features/auth/presentation/controller/auth_controller.dart';
// import 'package:hudhud/features/auth/presentation/view/signin_view.dart';
import 'package:hudhud/features/auth/presentation/view/signup_view.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/create_account_button.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/email_input.dart';
// import 'package:hudhud/features/home/presentation/view/home_view.dart';
import 'package:hudhud/features/home/presentation/view/main_view.dart';
// import 'package:hudhud/features/search/presentation/view/search_view.dart';
import 'package:provider/provider.dart';

class SigninViewBody extends StatefulWidget {
  const SigninViewBody({super.key});

  @override
  State<SigninViewBody> createState() => _SigninViewBodyState();
}

class _SigninViewBodyState extends State<SigninViewBody> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn(AuthController authController) async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      CustomSnackBar.showWarning(
        context: context,
        message: 'الرجاء إدخال اسم المستخدم وكلمة المرور',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await authController.signIn(username, password);

      // معالجة النتيجة مباشرة بعد تسجيل الدخول
      _handleSignInResult(authController);
    } catch (error) {
      CustomSnackBar.showError(
        context: context,
        message: 'حدث خطأ أثناء تسجيل الدخول: $error',
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleSignInResult(AuthController authController) {
    if (authController.state == AuthState.success) {
      CustomSnackBar.showSuccess(
        context: context,
        message: 'تم تسجيل الدخول بنجاح',
      );

      if (mounted) {
        Navigator.pushReplacementNamed(context, MainView.routeName);
      }
    } else if (authController.state == AuthState.error &&
        authController.errorMessage != null) {
      CustomSnackBar.showError(
        context: context,
        message: authController.errorMessage!,
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Provider.of<AuthController>(context);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground(context),
      body: Stack(
        children: [
          const BackgroundShapes(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  const SizedBox(height: 150),
                  Text('تسجيل الدخول', style: AppTextStyles.bold30(context)),
                  const SizedBox(height: 40),

                  EmailOrUsernameInput(
                    hintText: 'اسم المستخدم',
                    controller: _usernameController,
                  ),
                  PasswordInput(controller: _passwordController),
                  const SizedBox(height: 30),

                  CreateAccountButton(
                    text: 'تسجيل الدخول',
                    isEnabled: !_isLoading,
                    isLoading: _isLoading,
                    onPressed: () => _handleSignIn(authController),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          'أو',
                          style: AppTextStyles.medium16(context),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),

                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.pushReplacementNamed(
                              context,
                              SignupView.routeName,
                            );
                          },
                    child: Text(
                      'انشاء حساب',
                      style: AppTextStyles.bold16(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
