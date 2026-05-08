import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/core/widgets/background_shapes.dart';
import 'package:hudhud/features/contact/widgets/header_text.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/custom_block.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class AddDeviceViewBody extends StatelessWidget {
  const AddDeviceViewBody({super.key});

  void _openQrScanner(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text("امسح الكود")),
          body: MobileScanner(
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              if (barcodes.isNotEmpty) {
                final String? code = barcodes.first.rawValue;
                if (code != null) {
                  Navigator.pop(context); 
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('تم قراءة الكود: $code')),
                  );
                }
              }
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground(context),
      body: Stack(
        children: [
          const BackgroundShapes(),
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: const HeaderText(text: ' '),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      ' ربط الاجهزة ',
                      style: AppTextStyles.bold30(context),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'ربط هدهد سطح المكتب عبر مسح الكود ',
                      style: AppTextStyles.medium14(context),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    SvgPicture.asset(Assets.imagesAddDevice),
                    const SizedBox(height: 20),
                    CustomBlock(
                      label: 'ربط جهاز سطح المكتب ',
                      iconPath: Assets.imagesQrCode,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => Scaffold(
                              appBar: AppBar(title: const Text("امسح الكود")),
                              body: MobileScanner(
                                onDetect: (capture) {
                                  final barcodes = capture.barcodes;
                                  if (barcodes.isNotEmpty) {
                                    final code = barcodes.first.rawValue;
                                    if (code != null) {
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'تم قراءة الكود: $code',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
