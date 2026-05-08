import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_images.dart';

class OnboardingProfileImages extends StatelessWidget {
  const OnboardingProfileImages({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 20,
            left: 0,
            bottom: 0,
            child: CircleAvatar(
              radius: 30,
              child: Image.asset(
                Assets.imagesOnboradingProfile,
                fit: BoxFit.fill,
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 100,
            left: 0,
            bottom: 0,
            child: CircleAvatar(
              radius: 30,
              child: Image.asset(
                Assets.imagesOnboradingProfile,
                fit: BoxFit.fill,
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            left: 70,
            bottom: 0,
            child: CircleAvatar(
              radius: 30,
              child: Image.asset(
                Assets.imagesOnboradingProfile,
                fit: BoxFit.fill,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
