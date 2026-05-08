import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/features/on_boarding/presentation/view/widgets/onboarding_hud_hud_world.dart';
import 'package:hudhud/features/on_boarding/presentation/view/widgets/onboarding_profile_images.dart';

class OnboardingPageView extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final int index;

  const OnboardingPageView({
    super.key,
    required this.text,
    required this.backgroundColor,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Column(
      children: [
        index == 1
            ? OnboardingHudHudWorldTobBottom(size: size)
            : OnboardingHudHudWorld(size: size),
        SizedBox(height: size.height * 0.04),
        const OnboardingProfileImages(),
        SizedBox(height: size.height * 0.03),
        Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextStyles.bold20(context),
        ),
      ],
    );
  }
}
