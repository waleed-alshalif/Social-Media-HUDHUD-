import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/app_bar_setting.dart';

class AccountViewBody extends StatelessWidget {
  const AccountViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppBarSetting(title: 'الحساب '),
        Container(
          width: 407,
          height: 181,
          decoration: ShapeDecoration(
            color: AppColors.primaryBackground(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 13),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,

              children: [
                Text(
                  'الرقم',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.bold16(context),
                ),
                Text('7785346738', style: AppTextStyles.regular14(context)),
                Text(
                  'اسم المستخدم',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.bold16(context),
                ),
                Text(
                  'rzgit',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.regular14(context),
                ),
                Text(
                  'الوصف',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.bold16(context),
                ),
                Text(
                  'اضغط هنا لتغيير الوصف',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.regular14(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
