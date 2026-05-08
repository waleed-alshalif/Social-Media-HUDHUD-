import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/app_bar_setting.dart';

class AboutViewBody extends StatelessWidget {
  const AboutViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppBarSetting(title: 'حول هدهد'),
        SizedBox(height: 40),
        Container(
          width: 407,
          height: 181,
          decoration: ShapeDecoration(
            color: AppColors.primaryBackground(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,

            children: [
              Text(
                'المطورون',
                textAlign: TextAlign.center,
                 style: AppTextStyles.bold16(context).copyWith(
      color: AppColors.primaryButton, 
    ),
              ),
              Text(
                'تم تطوير هذا البرنامج بواسطة\nابراهيم الحكيمي\nعبدالرزاق الفيل\nوليد الشليف',
                textAlign: TextAlign.center,
                  style: AppTextStyles.regular14(context),
              ),
            ],
          
          
          ),
        ),
      ],
    );
  }
}
