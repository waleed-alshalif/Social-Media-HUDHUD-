import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/features/home/domain/entites/bottom_navigation_bar_entity.dart';
import 'package:hudhud/features/home/presentation/view/widget/navigation_item.dart';

class CustomBottomNavigationBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<CustomBottomNavigationBar> createState() =>
      _CustomBottomNavigationBarState();
}

class _CustomBottomNavigationBarState extends State<CustomBottomNavigationBar> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 70,
      decoration: ShapeDecoration(
        color: AppColors.textField(context),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        shadows: [
          BoxShadow(
            color: const Color(0x51000000),
            blurRadius: 124,
            offset: const Offset(0, 24),
            spreadRadius: -30,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: bottomNavigationBarItems.asMap().entries.map((e) {
          final index = e.key;
          final item = e.value;
          final isActive = index == widget.currentIndex;

          return GestureDetector(
            onTap: () => widget.onTap(index),
            child: NavigationItem(item: item, isActive: isActive),
          );
        }).toList(),
      ),
    );
  }
}
