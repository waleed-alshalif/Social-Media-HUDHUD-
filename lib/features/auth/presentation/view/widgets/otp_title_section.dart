// import 'package:flutter/material.dart';
// import 'package:hudhud/core/utils/app_text_styles.dart';

// class OtpTitleSection extends StatelessWidget {
//   final String phoneNumber;

//   const OtpTitleSection({super.key, required this.phoneNumber});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         const Text(
//           'أدخل رمز التحقق المرسل ',
//           style: TextStyle(fontSize: 16, fontFamily: 'Cairo'),
//           textAlign: TextAlign.center,
//         ),
//         const SizedBox(height: 4),
//         Text(
//           phoneNumber,
//           style: AppTextStyles.bold16(context),
//           textAlign: TextAlign.center,
//         ),
//       ],
//     );
//   }
// }




import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';

class OtpTitleSection extends StatelessWidget {
  final String phoneNumber;

  const OtpTitleSection({
    super.key,
    required this.phoneNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'أدخل رمز التحقق',
          style: AppTextStyles.bold22(context),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'تم إرسال رمز التحقق إلى الرقم',
          style: AppTextStyles.medium14(context),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          phoneNumber,
          style: AppTextStyles.bold16(context).copyWith(
            color: Colors.blue,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'سيتم إنشاء حساب جديد إذا لم يكن الرقم مسجلاً',
          style: AppTextStyles.regular12(context).copyWith(
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}