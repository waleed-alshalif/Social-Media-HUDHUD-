import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hudhud/core/utils/app_images.dart';

class CircleIcon extends StatelessWidget {
  const CircleIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 320,
      top: 357,
      child: Transform.rotate(
        angle: 3.14,
        child: Container(
          width: 50,
          height: 50,
          decoration: ShapeDecoration(
            color: const Color(0xFF8C6239),
            shape: RoundedRectangleBorder(
              side: BorderSide(
                width: 1.57,
                strokeAlign: BorderSide.strokeAlignOutside,
                color: Colors.white.withAlpha(50),
              ),
              borderRadius: BorderRadius.circular(29.92),
            ),
          ),
          child: Center(
            child: Transform.rotate(
              angle: 3.14,
              child: SvgPicture.asset(Assets.imagesTestNewCh, width: 25, height: 25),
            ),
          ),
        ),
      ),
    );
  }
}
