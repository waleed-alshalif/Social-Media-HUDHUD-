import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';

class OtpResendButton extends StatelessWidget {
  const OtpResendButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {},
      child: Text(
        'لم يصلك الرمز؟ أعد الإرسال',
        style: AppTextStyles.regular12(
          context,
        ).copyWith(color: AppColors.primaryText(context)),
      ),
    );
  }
}


