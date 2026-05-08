
import 'package:flutter/material.dart';
import 'package:hudhud/core/Service/theme_service.dart';
import 'package:hudhud/core/utils/app_images.dart';
import 'package:provider/provider.dart';

class DarkToggle extends StatelessWidget {
  const DarkToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 49.57,
      height: 22.14,
      decoration: ShapeDecoration(
        color: const Color(0xFFEAE0D0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3.0),
        child: Center(
          child: Image.asset(Assets.imagesMoon1, width: 16, height: 16),
        ),
      ),
    );
  }
}

class LightToggle extends StatelessWidget {
  const LightToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 25.93,
      height: 21.99,
      decoration: ShapeDecoration(
        color: const Color(0xFFD4AF37),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3.0),
        child: Center(
          child: Image.asset(Assets.imagesSun1, width: 16, height: 16),
        ),
      ),
    );
  }
}


class DarkLightToggle extends StatelessWidget {
  const DarkLightToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context, listen: false);

    return GestureDetector(
      onTap: () => themeService.toggleTheme(),
      child: Container(
        width: 60,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: ShapeDecoration(
          color: themeService.isDarkMode ? const Color(0xFF3A3A3A) : const Color(0xFFEAE0D0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100),
          ),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              left: themeService.isDarkMode ? 26 : 2,
              top: 2,
              child: Container(
                width: 22,
                height: 22,
                decoration: ShapeDecoration(
                  color: themeService.isDarkMode
                      ? const Color(0xFFB0B0B0)
                      : const Color(0xFFD4AF37),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3.0),
                  child: Center(
                    child: Icon(
                      themeService.isDarkMode ? Icons.nightlight_round : Icons.wb_sunny,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}