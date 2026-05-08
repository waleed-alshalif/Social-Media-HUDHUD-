import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';

class OtpAppBar extends StatelessWidget {
  const OtpAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,

      leading: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child:  SvgPicture.asset(Assets.imagesChatBack,
               colorFilter: ColorFilter.mode(AppColors.iconColor(context), BlendMode.srcIn),
                ),
        ),
      ),
     
     
      title: Text('رمز التحقق', style: AppTextStyles.bold22(context)),
      centerTitle: true,
    );
  }
}
