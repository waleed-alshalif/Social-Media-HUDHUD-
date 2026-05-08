import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';

class CustomSnackBar {
  static void showError({
    required BuildContext context,
    required String message,
    Duration duration = const Duration(seconds: 4),
  }) {
    _showCustomSnackBar(
      context: context,
      message: message,
      icon: Icons.error_outline,
      iconColor: Colors.red,
      backgroundColor: Colors.red.withOpacity(0.1),
      borderColor: Colors.red.withOpacity(0.3),
      duration: duration,
    );
  }

  static void showSuccess({
    required BuildContext context,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    _showCustomSnackBar(
      context: context,
      message: message,
      icon: Icons.check_circle_outline,
      iconColor: Colors.green,
      backgroundColor: Colors.green.withOpacity(0.1),
      borderColor: Colors.green.withOpacity(0.3),
      duration: duration,
    );
  }

  static void showWarning({
    required BuildContext context,
    required String message,
    Duration duration = const Duration(seconds: 4),
  }) {
    _showCustomSnackBar(
      context: context,
      message: message,
      icon: Icons.warning_amber_outlined,
      iconColor: Colors.orange,
      backgroundColor: Colors.orange.withOpacity(0.1),
      borderColor: Colors.orange.withOpacity(0.3),
      duration: duration,
    );
  }

  static void showInfo({
    required BuildContext context,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    _showCustomSnackBar(
      context: context,
      message: message,
      icon: Icons.info_outline,
      iconColor: AppColors.primaryButton,
      backgroundColor: AppColors.primaryButton.withOpacity(0.1),
      borderColor: AppColors.primaryButton.withOpacity(0.3),
      duration: duration,
    );
  }

  static void showCustom({
    required BuildContext context,
    required String message,
    required IconData icon,
    required Color iconColor,
    Color? backgroundColor,
    Color? borderColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    _showCustomSnackBar(
      context: context,
      message: message,
      icon: icon,
      iconColor: iconColor,
      backgroundColor: backgroundColor ?? iconColor.withOpacity(0.1),
      borderColor: borderColor ?? iconColor.withOpacity(0.3),
      duration: duration,
    );
  }

  static void _showCustomSnackBar({
    required BuildContext context,
    required String message,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required Color borderColor,
    required Duration duration,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primaryBackground(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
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
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.medium14(context).copyWith(
                    color: AppColors.primaryText(context),
                  ),
                  textAlign: TextAlign.right,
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

  static void hideAll(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).clearSnackBars();
  }
}