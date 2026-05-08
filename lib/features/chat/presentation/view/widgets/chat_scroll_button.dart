import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hudhud/controllers/chat_controller.dart';
import 'package:hudhud/core/utils/app_colors.dart';

class ChatScrollButton extends StatelessWidget {
  final VoidCallback onPressed;

  const ChatScrollButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final chatController = Get.find<ChatController>();

    return Obx(() {
      // ✅ نأخذ العدد مباشرة من قائمة الرسائل غير المقروءة في الكونترولر
      // هذا الرقم سينقص تلقائياً عندما يتم تعليم الرسائل كمقروءة أثناء التمرير
      final unreadCount = chatController.unreadMessageIds.length;

      return AnimatedScale(
        scale: chatController.showScrollButton.value ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: FloatingActionButton.small(
          backgroundColor: AppColors.secondaryBackground(context),
          onPressed: onPressed,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.iconColor(context),
                size: 24,
              ),
              if (unreadCount > 0)
                Positioned(
                  top: -8,
                  left: -8,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryButton,
                      shape: BoxShape.circle,
                    ),
                    // ✅ عرض الرقم كـ String للتأكد
                    child: Text(
                      '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}
