import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';

class HeaderText extends StatelessWidget {
  final String text;
  const HeaderText({super.key, this.text = '  '});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontSize = screenWidth * 0.05;

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          text,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: AppColors.primaryText(context),
            fontSize: fontSize.clamp(16, 30),
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: 55,
            height: 55,
            color: Colors.transparent,
            alignment: Alignment.center,
            child: SvgPicture.asset(Assets.imagesChatBack),
          ),
        ),
      ],
    );
  }
}
