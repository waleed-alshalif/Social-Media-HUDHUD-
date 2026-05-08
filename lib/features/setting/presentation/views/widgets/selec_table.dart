import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';

class Selectable extends StatelessWidget {
  final bool isSelected;

  const Selectable({super.key, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? AppColors.primaryButton : Colors.grey,
          width: 2,
        ),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.primaryButton,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }
}