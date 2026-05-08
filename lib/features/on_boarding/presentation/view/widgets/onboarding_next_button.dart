import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';

class OnboardingNextButton extends StatelessWidget {
  final double progress;

  const OnboardingNextButton({super.key, this.progress = 0});

  @override
  Widget build(BuildContext context) {
    final borderWidth = 2 + (progress * 8);
    final borderColor = Color.lerp(
      Colors.grey.shade400,
      Colors.white,
      progress,
    )!;
    final shadowOpacity = ((progress - 0.7).clamp(0, 1)).toDouble();

    final boxShadow = [
      BoxShadow(
        color: Colors.white.withAlpha((shadowOpacity * 255).toInt()),
        blurRadius: 20 * shadowOpacity,
        spreadRadius: 5 * shadowOpacity,
      ),
    ];

    final iconTranslateX = 5 * (progress * 2 - 1);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,

        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: boxShadow,
      ),
      child: Center(
        child: Transform.translate(
          offset: Offset(iconTranslateX, 0),
          child: Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: AppColors.primaryButton,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(128),
                  blurRadius: 3,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_forward,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}
