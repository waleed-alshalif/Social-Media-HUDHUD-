import 'package:flutter/material.dart';
// import 'package:hudhud/core/utils/app_colors.dart';
import '../../../core/widgets/background_shapes.dart';
import '../../contact/widgets/header_text.dart';
import 'circle_icon.dart';
import 'form_content.dart';

class NewChannelViewBody extends StatelessWidget {
  const NewChannelViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      height: screenHeight,
      width: double.infinity,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(shape: RoundedRectangleBorder()),
        child: Stack(
          children: [
            const BackgroundShapes(),
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: const HeaderText(text: 'انشاء قناة جديدة  '),
              ),
            ),

            Positioned(
              top: screenHeight * 0.36,
              left: screenWidth * 0.70,
              child: const CircleIcon(),
            ),

            Positioned(
              top: screenHeight * 0.35,
              left: screenWidth * 0.04,
              right: screenWidth * 0.05,
              child: const FormContent(),
            ),
          ],
        ),
      ),
    );
  }
}
