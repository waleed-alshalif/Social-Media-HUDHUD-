// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:hudhud/controllers/search_controller.dart';
// import 'package:hudhud/core/utils/app_colors.dart';

// class InputSearch extends StatelessWidget {
//   // ✅ إضافة معاملات اختيارية لجعل الويدجت قابلاً للاستخدام في أماكن مختلفة
//   final void Function(String)? onChanged;
//   final TextEditingController? controller;

//   const InputSearch({super.key, this.onChanged, this.controller});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       child: Container(
//         height: 50,
//         width: double.infinity,
//         decoration: BoxDecoration(
//           color: AppColors.textField(context),
//           borderRadius: BorderRadius.circular(30),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.08),
//               blurRadius: 8,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: TextField(
//           controller: controller,
//           textAlign: TextAlign.right,
//           // ✅ منطق مرن لمنع الانهيار
//           onChanged: (value) {
//             // 1. إذا تم تمرير دالة خاصة (مثلاً للبحث داخل جهات الاتصال في صفحة المجموعات)
//             if (onChanged != null) {
//               onChanged!(value);
//               return;
//             }

//             // 2. الوضع الافتراضي: محاولة استخدام SearchControllers إذا كنا في صفحة البحث
//             if (Get.isRegistered<SearchControllers>()) {
//               Get.find<SearchControllers>().search(value);
//             } else {
//               // طباعة تحذير بدلاً من إيقاف التطبيق
//               debugPrint(
//                 "⚠️ SearchControllers not registered in current context",
//               );
//             }
//           },
//           decoration: const InputDecoration(
//             hintText: 'ابحث عن اسم المستخدم',
//             border: InputBorder.none,
//             contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//             suffixIcon: Icon(Icons.search, color: Color(0xFF9E9E9E)),
//           ),
//         ),
//       ),
//     );
//   }
// }






import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hudhud/controllers/search_controller.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';

class InputSearch extends StatelessWidget {
  // معاملات اختيارية
  final void Function(String)? onChanged;
  final TextEditingController? controller;

  const InputSearch({super.key, this.onChanged, this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Container(
        height: 50,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.textField(context),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: TextField(
          controller: controller,
          textAlign: TextAlign.right,
          onChanged: (value) {
            // ✅ الأولوية: إذا تم تمرير دالة خاصة (مثل صفحة المجموعات) نفذها
            if (onChanged != null) {
              onChanged!(value);
              return;
            }

            // الوضع الافتراضي: استخدام SearchControllers للبحث العام
            if (Get.isRegistered<SearchControllers>()) {
              Get.find<SearchControllers>().search(value);
            }
          },
          decoration: InputDecoration(
            hintText: 'ابحث عن اسم المستخدم',
            hintStyle: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF989898)
                  : const Color(0xFFC4C4C4),
              fontSize: 13,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w400,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.all(12),
              // child: SvgPicture.asset(
              //   Assets.imagesSearch,
              //   colorFilter: ColorFilter.mode(
              //     Theme.of(context).brightness == Brightness.dark
              //         ? const Color(0xFF989898)
              //         : const Color(0xFFC4C4C4),
              //     BlendMode.srcIn,
              //   ),
              // ),
              child: Icon(Icons.search, color: Color(0xFF9E9E9E)),

            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          ),
        ),
      ),
    );
  }
}