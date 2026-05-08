import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';

class CustomAddStates extends StatelessWidget {
  const CustomAddStates({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      height: 90,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: ShapeDecoration(
                  shape: RoundedRectangleBorder(
                    side: BorderSide(
                      width: 2,
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                    borderRadius: BorderRadius.circular(36),
                  ),
                ),
              ),
              Container(
                width: 56,
                height: 56,
                decoration: ShapeDecoration(
                  image: DecorationImage(
                    image: AssetImage(Assets.imagesAddStatess),
                    fit: BoxFit.cover,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
           Text(
            'My Status',
            style: TextStyle(fontSize: 12, color: AppColors.primaryText(context)),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
