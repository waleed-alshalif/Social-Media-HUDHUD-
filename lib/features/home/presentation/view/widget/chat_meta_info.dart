// import 'package:flutter/material.dart';
// import 'package:hudhud/core/utils/app_colors.dart';
// import 'package:hudhud/features/home/data/chat_model.dart';
// import 'package:hudhud/core/utils/app_images.dart';
// import 'package:hudhud/core/utils/app_text_styles.dart';

// class ChatMetaInfo extends StatelessWidget {
//   final ChatModel chat;
//   const ChatMetaInfo({super.key, required this.chat});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.end,
//       children: [
//         Row(
//           children: [
//             if (chat.isRead)
//               Image.asset(
//                 Assets.imagesReadChat,
//                 height: 14,
//                 color: AppColors.primaryButton,
//               ),
//             if (!chat.isRead && chat.unreadCount != null)
//               Text(
//                 chat.time,
//                 style: AppTextStyles.regular12(
//                   context,
//                 ).copyWith(color: AppColors.primaryButton),
//               ),

//             const SizedBox(width: 8),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//               decoration: BoxDecoration(
//                 color: AppColors.primaryButton,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Text(
//                 chat.unreadCount.toString(),
//                 style: const TextStyle(color: Colors.white, fontSize: 10),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 5),
//         if (chat.isPinned) Image.asset(Assets.imagesPinChat, height: 14),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/features/home/data/chat_model.dart';
import 'package:hudhud/core/utils/app_images.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';

class ChatMetaInfo extends StatelessWidget {
  final ChatModel chat;
  const ChatMetaInfo({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    // التأكد من أن unreadCount ليس null
    final int count = chat.unreadCount ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. الوقت
            Text(
              chat.time,
              style: AppTextStyles.regular12(context).copyWith(
                color: count > 0 ? AppColors.primaryButton : Colors.grey,
                fontWeight: count > 0 ? FontWeight.bold : FontWeight.normal,
              ),
            ),

            // 2. دائرة العداد (للرسائل الواردة)
            if (count > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppColors.primaryButton,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                alignment: Alignment.center,
                child: Text(
                  count.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),

        const SizedBox(height: 5),

        // 3. حالة الرسالة (صح، صحين...) - تظهر فقط إذا كنت أنا المرسل
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // هذا المكان الذي فيه حالة الرسالة في قائمة الدردشات تم تعليقها الى حثن اصلاحها
            // if (chat.isSentByMe)
            //   Padding(
            //     padding: const EdgeInsets.only(left: 4),
            //     child: _buildStatusIcon(chat.status),
            //   ),
            if (chat.isPinned) Image.asset(Assets.imagesPinChat, height: 14),
          ],
        ),
      ],
    );
  }

  // دالة لتحديد شكل ولون الأيقونة بناءً على الحالة الحقيقية
  Widget _buildStatusIcon(String status) {
    IconData icon;
    Color color;

    switch (status) {
      case 'read':
        icon = Icons.done_all;
        color = AppColors.primaryButton; // ذهبي (مقروء)
        break;
      case 'delivered':
        icon = Icons.done_all;
        color = Colors.grey; // رمادي (وصل ولم يقرأ)
        break;
      case 'sent':
        icon = Icons.done;
        color = Colors.grey; // رمادي (أرسل للسيرفر)
        break;
      case 'sending':
        icon = Icons.access_time; // ساعة (جاري الإرسال)
        color = Colors.grey;
        break;
      case 'failed':
        icon = Icons.error_outline;
        color = Colors.red;
        break;
      default:
        // افتراضي: نعتبرها أرسلت
        icon = Icons.done;
        color = Colors.grey;
    }

    return Icon(icon, size: 16, color: color);
  }
}
