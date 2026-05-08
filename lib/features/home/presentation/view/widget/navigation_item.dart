import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/features/home/domain/entites/bottom_navigation_bar_entity.dart';

class NavigationItem extends StatelessWidget {
  final BottomNavigationBarEntity item;
  final bool isActive;

  const NavigationItem({super.key, required this.item, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final IconData iconToUse = isActive ? item.solidIcon : item.regularIcon;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: isActive ? 64 : 64,
            height: isActive ? 48 : 64,
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.chatButtonresive(context)
                  : Colors.transparent,
              shape: BoxShape.circle,
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: FaIcon(
                iconToUse,
                size: isActive ? 24 : 22,
                color: isActive ? AppColors.primaryButton : Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
