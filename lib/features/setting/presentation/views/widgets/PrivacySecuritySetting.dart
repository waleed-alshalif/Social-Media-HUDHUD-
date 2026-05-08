import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';

class PrivacySecuritySetting extends StatelessWidget {
  final String title;
  final List<String> options;
  final List<String>? extraTexts;
  final List<String>? routes; 
  const PrivacySecuritySetting({
    super.key,
    required this.title,
    required this.options,
    this.extraTexts,
    this.routes,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width * 0.9;

    return Container(
      width: width,
      decoration: ShapeDecoration(
        color: AppColors.primaryBackground(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppColors.primaryText(context),
                fontSize: 16.61,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Column(
              children: List.generate(options.length, (index) {
                return InkWell(
                  onTap: () { 
                    if (routes != null &&
                        routes!.length > index &&
                        routes![index].isNotEmpty) {
                      Navigator.pushNamed(context, routes![index]);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (extraTexts != null && extraTexts!.length > index)
                          Text(
                            extraTexts![index],
                            style: TextStyle(
                              color: AppColors.secondaryText(context),
                              fontSize: 14,
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        const Spacer(),
                        Text(
                          options[index],
                          style: TextStyle(
                            color: AppColors.primaryText(context),
                            fontSize: 16.61,
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 10),
                        SvgPicture.asset(Assets.imagesRectangle),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
