import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';

class AnimatedSnackBar {
  static void show({
    required BuildContext context,
    required String message,
    SnackBarType type = SnackBarType.info,
    Duration duration = const Duration(seconds: 4),
  }) {
    final config = _getSnackBarConfig(type);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primaryBackground(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: config.borderColor,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: config.backgroundColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  config.icon,
                  color: config.iconColor,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  style: AppTextStyles.medium14(context).copyWith(
                    color: AppColors.primaryText(context),
                  ),
                  child: Text(
                    message,
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        padding: const EdgeInsets.all(0),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  static _SnackBarConfig _getSnackBarConfig(SnackBarType type) {
    switch (type) {
      case SnackBarType.error:
        return _SnackBarConfig(
          icon: Icons.error_outline,
          iconColor: Colors.red,
          backgroundColor: Colors.red.withOpacity(0.1),
          borderColor: Colors.red.withOpacity(0.3),
        );
      case SnackBarType.success:
        return _SnackBarConfig(
          icon: Icons.check_circle_outline,
          iconColor: Colors.green,
          backgroundColor: Colors.green.withOpacity(0.1),
          borderColor: Colors.green.withOpacity(0.3),
        );
      case SnackBarType.warning:
        return _SnackBarConfig(
          icon: Icons.warning_amber_outlined,
          iconColor: Colors.orange,
          backgroundColor: Colors.orange.withOpacity(0.1),
          borderColor: Colors.orange.withOpacity(0.3),
        );
      case SnackBarType.info:
      default:
        return _SnackBarConfig(
          icon: Icons.info_outline,
          iconColor: AppColors.primaryButton,
          backgroundColor: AppColors.primaryButton.withOpacity(0.1),
          borderColor: AppColors.primaryButton.withOpacity(0.3),
        );
    }
  }
}

enum SnackBarType {
  error,
  success,
  warning,
  info,
}

class _SnackBarConfig {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final Color borderColor;

  _SnackBarConfig({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.borderColor,
  });
}