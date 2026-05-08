// lib/features/auth/presentation/view/widgets/otp_verification_view_body.dart
import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/custom_snackbar.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';
import 'package:hudhud/core/widgets/background_shapes.dart';
import 'package:hudhud/features/auth/presentation/controller/auth_controller.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/otp_app_bar.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/otp_resend_button.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/otp_title_section.dart';
import 'package:hudhud/features/auth/presentation/view/signin_view.dart';

class OtpVerificationViewBody extends StatefulWidget {
  final String email;
  const OtpVerificationViewBody({super.key, required this.email});

  @override
  State<OtpVerificationViewBody> createState() =>
      _OtpVerificationViewBodyState();
}

class _OtpVerificationViewBodyState extends State<OtpVerificationViewBody> {
  String _enteredOtp = '';
  bool _isVerifying = false;

  void _verifyOtpAndCreateAccount(AuthController authController) async {
    if (_enteredOtp.length != 4) {
      CustomSnackBar.showWarning(
        context: context,
        message: 'الرجاء إدخال رمز التحقق المكون من 4 أرقام',
      );
      return;
    }

    setState(() => _isVerifying = true);

    try {
      if (_enteredOtp.trim() == authController.generatedOtp) {
        CustomSnackBar.showSuccess(
          context: context,
          message: 'تم التحقق من الرمز بنجاح',
        );

        await authController.confirmSignUpAfterOtp(context);

        if (authController.state == AuthState.error &&
            authController.errorMessage != null) {
          CustomSnackBar.showError(
            context: context,
            message: authController.errorMessage!,
          );
        } else {
          if (mounted) {
            Navigator.pushReplacementNamed(context, SigninView.routeName);
          }
        }
      } else {
        CustomSnackBar.showError(
          context: context,
          message: 'رمز التحقق غير صحيح',
        );
      }
    } catch (error) {
      CustomSnackBar.showError(
        context: context,
        message: 'حدث خطأ أثناء التحقق: $error',
      );
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Provider.of<AuthController>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF333333)
            : const Color(0xFFFFFFFF),
        body: Stack(
          children: [
            const BackgroundShapes(),
            SafeArea(
              child: Column(
                children: [
                  const OtpAppBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          OtpTitleSection(phoneNumber: widget.email),
                          const SizedBox(height: 30),

                          // ↓ FIX: force LTR so boxes fill left→right
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: PinCodeTextField(
                              appContext: context,
                              length: 4,
                              keyboardType: TextInputType.number,
                              onChanged: (value) => _enteredOtp = value,
                              pinTheme: PinTheme(
                                shape: PinCodeFieldShape.box,
                                fieldHeight: 55,
                                fieldWidth: 45,
                                borderRadius: BorderRadius.circular(10),
                                activeColor: AppColors.primaryButton,
                                inactiveColor: Colors.grey.shade400,
                                selectedColor: AppColors.primaryButton,
                              ),
                            ),
                          ),

                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryButton,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _isVerifying
                                  ? null
                                  : () => _verifyOtpAndCreateAccount(
                                      authController),
                              child: _isVerifying
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                      ),
                                    )
                                  : Text(
                                      'تأكيد',
                                      style: AppTextStyles.semiBold18(context)
                                          .copyWith(color: Colors.white),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const OtpResendButton(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}