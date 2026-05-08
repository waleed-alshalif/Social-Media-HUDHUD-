import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/selec_table.dart';

class CustomDeteilsSetting extends StatefulWidget {
  final String title;
  final List<String> options;

  const CustomDeteilsSetting({
    super.key,
    required this.title,
    required this.options,
  });

  @override
  State<CustomDeteilsSetting> createState() => _CustomDeteilsSettingState();
}

class _CustomDeteilsSettingState extends State<CustomDeteilsSetting> {
  int selectedIndex = 0;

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
              widget.title,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppColors.primaryText(context),
                fontSize: 16.61,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Column(
              children: List.generate(widget.options.length, (index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedIndex = index;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Selectable(isSelected: selectedIndex == index),
                        const Spacer(),
                        Text(
                          widget.options[index],
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: AppColors.primaryText(context),
                            fontSize: 16.61,
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 7),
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
