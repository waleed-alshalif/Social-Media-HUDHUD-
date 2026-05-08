import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/core/widgets/background_shapes.dart';
import 'package:hudhud/features/contact/widgets/header_text.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/custom_deteils_setting.dart';

class DeteilsAccountViewBody extends StatelessWidget {
  const DeteilsAccountViewBody({super.key});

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

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: screenHeight * 0.05),
                  Text(
                    'معلومات الحساب',
                    style: AppTextStyles.bold30(context),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  CustomDeteilsSetting(
                    title: 'من يمكنهم رؤية رقمي؟',
                    options: ['الجميع', 'جهات الاتصال الخاصة بي', 'لا احد'],
                  ),
                  const SizedBox(height: 15),

                  CustomDeteilsSetting(
                    title: 'من يمكنهم رؤية اخر ظهور لي؟',
                    options: ['الجميع', 'جهات الاتصال الخاصة بي', 'لا احد'],
                  ),
                  const SizedBox(height: 15),

                  CustomDeteilsSetting(
                    title: 'من يمكنهم رؤية صورة حسابي؟',
                    options: ['الجميع', 'جهات الاتصال الخاصة بي', 'لا احد'],
                  ),
                  const SizedBox(height: 15),

                  CustomDeteilsSetting(
                    title: 'من يمكنهم إيجادي برقي؟',
                    options: ['الجميع', 'جهات الاتصال الخاصة بي'],
                  ),
                  const SizedBox(height: 15),

                  CustomDeteilsSetting(
                    title: 'من يمكنهم الاتصال بي؟',
                    options: ['الجميع', 'جهات الاتصال', 'لا احد'],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
