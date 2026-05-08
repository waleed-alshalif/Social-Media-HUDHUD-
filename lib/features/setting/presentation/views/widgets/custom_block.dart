import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';

class CustomBlock extends StatelessWidget {
  final String label;
  final String iconPath;
  final bool isSvg;
  final VoidCallback? onTap; 

  const CustomBlock({
    super.key,
    required this.label,
    required this.iconPath,
    this.isSvg = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, 
      child: Container(
        width: 217,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: ShapeDecoration(
          color: AppColors.secondaryBackground(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10,
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.medium14(context),
            ),
            isSvg
                ? SvgPicture.asset(
                    iconPath,
                    color: AppColors.iconColor(context),
                  )
                : Image.asset(
                    iconPath,
                    width: 20,
                    height: 20,
                    color: AppColors.iconColor(context),
                  ),
          ],
        ),
      ),
    );
  }
}
