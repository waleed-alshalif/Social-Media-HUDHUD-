// import 'package:flutter/material.dart';
// import 'package:hudhud/core/widgets/background_shapes.dart';
// import 'package:hudhud/core/widgets/custom_button.dart';
// import 'package:hudhud/core/widgets/input_search.dart';
// import 'package:hudhud/features/contact/widgets/header_text.dart';
// import 'package:hudhud/features/group/widgets/add_member_list.dart';

// class NewGroupViewBody extends StatelessWidget {
//   const NewGroupViewBody({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final screenHeight = MediaQuery.of(context).size.height;
//     final screenWidth = MediaQuery.of(context).size.width;

//     return Scaffold(
//       backgroundColor: Theme.of(context).brightness == Brightness.dark
//           ? const Color(0xFF333333)
//           : const Color(0xFFFFFFFF),
//       body: Stack(
//         children: [
//           const BackgroundShapes(),

//           Align(
//             alignment: Alignment.topRight,
//             child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: const HeaderText(text: 'انشاء مجموعة جديدة'),
//             ),
//           ),
//           Positioned(left: 0, right: 0, top: 70, child: const InputSearch()),

//           Padding(
//             padding: EdgeInsets.only(
//               top: screenHeight * 0.15,
//               left: 20,
//               right: 20,
//               bottom: screenHeight * 0.15,
//             ),
//             child: const AddMemberList(),
//           ),

//           Align(
//             alignment: Alignment.bottomCenter,
//             child: Padding(
//               padding: EdgeInsets.only(
//                 bottom: screenHeight * 0.05,
//                 left: screenWidth * 0.1,
//                 right: screenWidth * 0.1,
//               ),
//               child: CustomButton(text: 'انشاء مجموعة', onPressed: () {}),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }






// lib/feature/group/widgets/new_group_view_body.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/widgets/background_shapes.dart';
import 'package:hudhud/core/widgets/custom_button.dart';
import 'package:hudhud/core/widgets/custom_input_field.dart';
import 'package:hudhud/core/widgets/input_search.dart';
import 'package:hudhud/features/contact/widgets/header_text.dart';
import 'package:hudhud/features/group/controller/group_controller.dart';
import 'package:hudhud/features/group/widgets/add_member_list.dart';

class NewGroupViewBody extends StatelessWidget {
  const NewGroupViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    // حقن الكنترولر
    final controller = Get.put(GroupController());

    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF333333)
          : const Color(0xFFFFFFFF),
      // للسماح بحقل النص بالظهور فوق الكيبورد
      resizeToAvoidBottomInset: true, 
      body: Stack(
        children: [
          const BackgroundShapes(),

          // العنوان
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: const HeaderText(text: 'انشاء مجموعة جديدة'),
            ),
          ),

          Positioned.fill(
            top: 80,
            child: Column(
              children: [
                // 1. البحث (لإيجاد أشخاص من القائمة أو السيرفر)
                InputSearch(
                  onChanged: (val) {
                    controller.searchUsers(val);
                  },
                ),
                
                // عنوان فرعي صغير لتوضيح القائمة
                Padding(
                  padding: const EdgeInsets.only(right: 25, top: 10),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      "اختر الأعضاء",
                      style: TextStyle(
                        color: AppColors.secondaryText(context),
                        fontSize: 14,
                        fontFamily: 'Cairo'
                      ),
                    ),
                  ),
                ),

                // 2. قائمة الأعضاء (الأولوية لها في المساحة)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    child: const AddMemberList(),
                  ),
                ),
                
                // 3. حقل اسم المجموعة (في الأسفل)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: CustomInputField(
                    controller: controller.groupNameController,
                    hint: 'اسم المجموعة (مطلوب)', 
                    // icon: Icons.group, 
                  ),
                ),

                // زر الإنشاء
                Padding(
                  padding: EdgeInsets.only(
                    bottom: 20,
                    left: screenWidth * 0.1,
                    right: screenWidth * 0.1,
                  ),
                  child: Obx(() => controller.isLoading.value 
                    ? const CircularProgressIndicator()
                    : CustomButton(
                        text: 'انشاء مجموعة',
                        onPressed: () {
                          controller.createGroup();
                        },
                      ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}