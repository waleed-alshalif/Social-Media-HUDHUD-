// lib/features/home/presentation/view/widget/chat_item_list.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hudhud/features/home/presentation/controller/home_controller.dart'; // ✅ استيراد HomeController
import 'package:hudhud/features/home/presentation/view/widget/chat_item.dart';

class ChatItemList extends StatelessWidget {
  const ChatItemList({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ الحل: استخدام Get.put بدلاً من Get.find
    // هذا يضمن إنشاء الكنترولر إذا لم يتم حقنه مسبقاً (مثلاً عند عرض الصفحة داخل MainView)
    final HomeController controller = Get.put(HomeController());

    return Obx(() {
      // ✅ استخدام activeChats الموجودة في HomeController
      if (controller.activeChats.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Text('لا توجد محادثات حتى الآن', style: TextStyle(color: Colors.grey)),
          ),
        );
      }

      return ListView.builder(
        // ✅ استخدام activeChats
        itemCount: controller.activeChats.length,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemBuilder: (context, index) {
          final chat = controller.activeChats[index];
          return ChatItem(chat: chat);
        },
      );
    });
  }
}