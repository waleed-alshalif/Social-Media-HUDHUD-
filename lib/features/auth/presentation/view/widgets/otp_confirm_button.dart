
import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/features/auth/presentation/controller/auth_controller.dart';
import 'package:provider/provider.dart';

class OtpConfirmButton extends StatelessWidget {
  final bool isLoading;
  final TextEditingController pinController; // ✅ أضف هذا

  const OtpConfirmButton({
    super.key,
    this.isLoading = false,
    required this.pinController, // ✅ أضف هنا أيضاً
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: () {
          final authController = Provider.of<AuthController>(context, listen: false);
          final enteredOtp = pinController.text.trim(); // ✅ استخدم هذا بدل _pinController

          if (authController.verifyOtp(enteredOtp)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('✅ تم التحقق بنجاح!')),
            );
            // يمكنك الانتقال لصفحة أخرى بعد النجاح
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('❌ رمز التحقق غير صحيح')),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryButton,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                'تأكيد',
                style: AppTextStyles.semiBold18(context).copyWith(
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
