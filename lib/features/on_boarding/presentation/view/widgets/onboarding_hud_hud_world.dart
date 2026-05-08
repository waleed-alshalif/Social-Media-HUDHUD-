import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';

class OnboardingHudHudWorld extends StatelessWidget {
  const OnboardingHudHudWorld({super.key, required this.size});

  final Size size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          Assets.imagesHudhudWorldLeftRight,
          width: size.width * 0.4,
          height: size.height * 0.25,
          colorFilter: ColorFilter.mode(
            AppColors.primaryButton,
            BlendMode.srcIn,
          ),
        ),
      ],
    );
  }
}

class OnboardingHudHudWorldTobBottom extends StatelessWidget {
  const OnboardingHudHudWorldTobBottom({super.key, required this.size});

  final Size size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size.height * 0.25,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SvgPicture.asset(
            Assets.imagesHudhudWorldTopButto,
            width: size.width * 0.4,
            height: size.height * 0.25,
            colorFilter: ColorFilter.mode(
              AppColors.primaryButton,
              BlendMode.srcIn,
            ),
          ),
        ],
      ),
    );
  }
}
