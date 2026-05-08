import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/core/widgets/background_shapes.dart';
import 'package:hudhud/core/widgets/custom_input_field.dart';
// import 'package:hudhud/features/auth/presentation/view/otp_verification_view.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/create_account_button.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/forgit_password.dart';
// import 'package:hudhud/features/auth/presentation/view/widgets/email_input.dart';
import 'package:hudhud/features/contact/widgets/header_text.dart';

class TowStepVerfifcationBody extends StatelessWidget {
  const TowStepVerfifcationBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground(context),
      body: Stack(
        children: [
          const BackgroundShapes(),
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: const HeaderText(text: ''),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 150),

                Text(
                  'التحقق بخطوتين ',
                  style: AppTextStyles.bold30(context),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                Text(
                  ' قم بتفعيل التحقق بخطوتين لحماية حسابك',
                  style: AppTextStyles.medium14(context),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                CustomInputField(
                  hint: 'الرجاء ادخال كلمة المرور',
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 20),

                CreateAccountButton(text: ' تاكيد', onPressed: () {}),

                SizedBox(height: 20),
                ForgitPassword(text: ' هل نسيت كلمة المرور؟', onPressed: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
