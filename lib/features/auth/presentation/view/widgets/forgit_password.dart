import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';

class ForgitPassword extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double? width;
  final bool isEnabled;

  const ForgitPassword({
    super.key,
    required this.text,
    required this.onPressed,
    this.width,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 357,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondaryButton(context),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          foregroundColor: Colors.white,
        ),
        onPressed: isEnabled ? onPressed : null,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            fontFamily: 'Cairo',
          ),
        ),
      ),
    );
  }
}
