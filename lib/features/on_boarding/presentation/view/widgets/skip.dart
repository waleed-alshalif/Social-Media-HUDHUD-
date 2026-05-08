import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/features/auth/presentation/view/signin_view.dart';
// import 'package:hudhud/features/home/presentation/view/main_view.dart';

class Skip extends StatelessWidget {
  const Skip({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () {
          Navigator.pushReplacementNamed(context, SigninView.routeName);
        },
        child: Text(
          'تخطي',
          style: AppTextStyles.bold16(
            context,
          ).copyWith(color: AppColors.primaryText(context)),
        ),
      ),
    );
  }
}
