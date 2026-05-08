import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/core/widgets/background_shapes.dart';
import 'package:hudhud/features/contact/widgets/header_text.dart';
import 'package:hudhud/features/group/widgets/add_member_list.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/custom_block.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/custom_deteils_setting.dart';

class DeletMessagegViewBody extends StatelessWidget {
  const DeletMessagegViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground(context),
      body: Stack(
        children: [
          const BackgroundShapes(),

          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: const HeaderText(text: ''),
            ),
          ),

          Padding(
            padding: EdgeInsets.only(
              top: screenHeight * 0.10,
              left: screenWidth * 0.2,
              right: screenWidth * 0.1,
              bottom: screenHeight * 0.15,
            ),
            child: Text(
              ' حذف الرسائل تلقائيا',
              style: AppTextStyles.bold30(context),
              textAlign: TextAlign.center,
            ),
          ),

          Padding(
            padding: EdgeInsets.only(
              top: screenHeight * 0.30,
              left: 20,
              right: 20,
              bottom: screenHeight * 0.10,
            ),
            child: CustomDeteilsSetting(
              title: 'مؤقت التدمير الذاتي',
              options: [
                'ايقاف',
                'بعد يوم واحد',
                'بعد اسبوع واحد',
                'بعد شهر واحد',
                'تعيين وقت مخصص',
              ],
            ),
          ),
        ],
      ),
    );
  }
}
