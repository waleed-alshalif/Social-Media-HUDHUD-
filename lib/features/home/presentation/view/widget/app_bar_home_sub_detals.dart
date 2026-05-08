
import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
import 'package:hudhud/core/utils/app_images.dart';

class AppBarHomeSubDetals extends StatelessWidget {
  final bool isVpnActive;

  const AppBarHomeSubDetals({super.key, required this.isVpnActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 73,
      height: 49,
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      child: Center(
        child: Image.asset(
          isVpnActive ? Assets.imagesActiveVpns : Assets.imagesInActiveVpns,
          fit: BoxFit.fill,
        ),
      ),
    );
  }
}
