import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';

class Indicator extends StatelessWidget {
  final int itemCount;
  final int currentIndex;

  const Indicator({
    super.key,
    required this.itemCount,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(itemCount, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 34 : 8,
          height: 6,
          decoration: BoxDecoration(
            color: isActive ? Colors.black : AppColors.primaryButton,
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }
}
