import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/core/utils/app_images.dart';

class CategoryItem extends StatelessWidget {
  final bool isActive;
  final String label;
  final String? iconPath;
  final int? unreadCount;
  final VoidCallback onTap;

  const CategoryItem({
    super.key,
    required this.isActive,
    required this.label,
    this.iconPath,
    this.unreadCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isActive
        ? AppColors.primaryButton
        : AppColors.primaryButtonTransparent;
    final textColor = isActive ? Colors.white : Colors.black;
    final opacity = isActive ? 1.0 : 0.85;

    return Opacity(
      opacity: opacity,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.78),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 13.36,
            vertical: 10.27,
          ),
          decoration: ShapeDecoration(
            color: backgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.78),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (unreadCount != null) ...[
                Text(
                  unreadCount.toString(),
                  style: AppTextStyles.regular12(
                    context,
                  ).copyWith(color: textColor),
                ),
                const SizedBox(width: 4),
              ],

              Text(
                label,
                style: AppTextStyles.regular12(
                  context,
                ).copyWith(color: textColor),
              ),

              if (isActive) ...[
                const SizedBox(width: 6),
                SvgPicture.asset(Assets.imagesAllTrue, height: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
