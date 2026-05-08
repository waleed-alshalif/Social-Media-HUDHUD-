
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CallControlButton extends StatelessWidget {
  final String? iconPath;
  final IconData? iconData;
  final bool isActive;
  final bool isEndCall;
  final VoidCallback onTap;
  final Color? color;

  const CallControlButton({
    super.key,
    this.iconPath,
    this.iconData,
    this.color,
    required this.onTap,
    this.isActive = false,
    this.isEndCall = false,
  });

  @override
  Widget build(BuildContext context) {
    final double size = 58;

    Color bgColor = isEndCall
        ? const Color(0xFFE93635)
        : isActive
            ? Colors.white
            : Colors.white.withValues(alpha: 0.2);

    Color iconColor = isEndCall
        ? Colors.white
        : isActive
            ? Colors.black
            : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: ShapeDecoration(
          color: bgColor,
          shape: const OvalBorder(),
        ),
        padding: const EdgeInsets.all(12),
        child: _buildIcon(iconColor),
      ),
    );
  }

  Widget _buildIcon(Color iconColor) {
    if (iconData != null) {
      return Icon(iconData, color: iconColor, size: 28);
    } else if (iconPath != null) {
      return SvgPicture.asset(
        iconPath!,
        color: iconColor,
      );
    } else {
      return const SizedBox(); 
    }
  }
}

