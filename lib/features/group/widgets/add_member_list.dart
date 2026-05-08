// import 'package:flutter/material.dart';
// import 'package:hudhud/features/group/widgets/add_member.dart';
// import 'package:hudhud/features/group/widgets/new_group_view_body.dart';

// class AddMemberList extends StatelessWidget {
//   const AddMemberList({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return ListView.builder(
//       itemCount: 10,
//       itemBuilder: (context, index) {
//         return const AddMember();
//       },
//     );
//   }
// }


// lib/feature/group/widgets/add_member_list.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/features/group/controller/group_controller.dart';
import 'package:hudhud/features/group/widgets/add_member.dart';

class AddMemberList extends StatelessWidget {
  const AddMemberList({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GroupController>();

    return Obx(() {
      if (controller.isLoading.value && controller.contacts.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.contacts.isEmpty) {
        return Center(
          child: Text(
            "لا توجد جهات اتصال للإضافة",
            style: TextStyle(color: AppColors.primaryText(context)),
          ),
        );
      }

      return ListView.builder(
        itemCount: controller.contacts.length,
        itemBuilder: (context, index) {
          final user = controller.contacts[index];
          
          // ✅ مراقبة التحديد مباشرة هنا
          // بما أننا داخل Obx، أي تغيير في selectedUserJids سيعيد بناء هذه القائمة
          final isSelected = controller.selectedUserJids.contains(user.username);

          return AddMember(
            user: user,
            isSelected: isSelected,
            onTap: () {
              controller.toggleSelection(user.username);
            },
          );
        },
      );
    });
  }
}