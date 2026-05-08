import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/core/widgets/background_shapes.dart';
// import 'package:hudhud/core/widgets/custom_input_field.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/create_account_button.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/forgit_password.dart';
// import 'package:hudhud/features/auth/presentation/view/widgets/otp_code_input_field.dart';
import 'package:hudhud/features/contact/widgets/header_text.dart';

class LockViewBody extends StatelessWidget {
  const LockViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF333333)
          : const Color(0xFFFFFFFF),
      body: Stack(
        children: [
          const BackgroundShapes(),
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: const HeaderText(text: ' '),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 150),

                  Text(
                    ' يرجى ادخال رمز قفلك ',
                    style: AppTextStyles.bold30(context),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  Text(
                    'يرجى ادخال رمز قفل هدهد الحالي لتغيير هذا الاعداد.',
                    style: AppTextStyles.medium14(context),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  //const OtpCodeInputField(),
                  const SizedBox(height: 20),

                  CreateAccountButton(text: ' تاكيد', onPressed: () {}),

                  SizedBox(height: 20),
                  ForgitPassword(text: ' هل نسيت رمز القفل', onPressed: () {}),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

