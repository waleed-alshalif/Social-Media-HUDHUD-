import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';

class BackgroundShapes extends StatelessWidget {
  const BackgroundShapes({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // bottom left circles
        Positioned(
          left: -218.39,
          top: 640.91,
          child: Transform.rotate(
            angle: 0.28,
            child: Container(
              width: 372,
              height: 372,
              decoration: ShapeDecoration(
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    width: 2,
                    color: AppColors.backgroundShapes(context),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: -282.91,
          top: 680,
          child: Container(
            width: 372,
            height: 372,
            decoration: ShapeDecoration(
              shape: RoundedRectangleBorder(
                side: BorderSide(
                  width: 2,
                  color: AppColors.backgroundShapes(context),
                ),
              ),
            ),
          ),
        ),
        // center left oval
        Positioned(
          left: -291.91,
          top: 209,
          child: Container(
            width: 389,
            height: 413,
            decoration: ShapeDecoration(
              color: AppColors.backgroundShapes(context),
              shape: OvalBorder(),
            ),
          ),
        ),
        // top right SVG
        Positioned(
          right: 0,
          top: 0,
          child: Transform.rotate(
            angle: 6.30,
            child: SvgPicture.asset(
              Assets.imagesBackTpRi,
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                AppColors.backgroundShapes(context), 
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
