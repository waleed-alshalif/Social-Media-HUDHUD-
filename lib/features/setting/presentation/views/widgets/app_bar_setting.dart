import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';

class AppBarSetting extends StatelessWidget {
  final String title;
  const AppBarSetting({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: ShapeDecoration(
        color: AppColors.secondaryBackground(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              title,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.black,
                fontSize: 16.61,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(width: 10),
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                width: 55,
                height: 55,
                color: Colors.transparent,
                alignment: Alignment.center,
                child: SvgPicture.asset(Assets.imagesChatBack),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
