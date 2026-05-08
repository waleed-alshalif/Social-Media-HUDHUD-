// lib/features/auth/presentation/view/widgets/otp_code_input_field.dart

import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class OtpCodeInputField extends StatelessWidget {
  final TextEditingController pinController; // ✅ أضف هذا

  const OtpCodeInputField({super.key, required this.pinController}); // ✅ أضف هنا أيضاً

  @override
  Widget build(BuildContext context) {
    return PinCodeTextField(
      controller: pinController, // ✅ استخدمه هنا
      appContext: context,
      length: 4,
      keyboardType: TextInputType.number,
      animationType: AnimationType.fade,
      pinTheme: PinTheme(
        shape: PinCodeFieldShape.box,
        borderRadius: BorderRadius.circular(10),
        fieldHeight: 55,
        fieldWidth: 45,
        activeColor: AppColors.primaryButton,
        inactiveColor: AppColors.secondaryButton(context),
        selectedColor: AppColors.primaryButton,
        inactiveFillColor: Colors.white,
      ),
      animationDuration: const Duration(milliseconds: 200),
      enableActiveFill: false,
      onChanged: (value) {},
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    );
  }
}
