// import 'package:flutter/material.dart';
// import 'package:hudhud/core/widgets/profile_dialog.dart';
// import 'package:hudhud/features/chat/presentation/view/chat_view.dart';
// import 'package:hudhud/features/home/data/chat_model.dart';
// import 'chat_avatar.dart';
// import 'chat_info_column.dart';
// import 'chat_meta_info.dart';

// class ChatItem extends StatelessWidget {
//   final ChatModel chat;
//   const ChatItem({super.key, required this.chat});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: () {
//             Navigator.pushNamed(context, ChatView.routeName, arguments: chat);
//           },
//           borderRadius: BorderRadius.circular(12),
//           child: Directionality(
//             textDirection: TextDirection.rtl,
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 // ChatAvatar(chat: chat),
//                 ChatAvatar(
//                   chat: chat,
//                   onTap: () {
//                     // ✅ هذا الكود يفتح النافذة العائمة
//                     showDialog(
//                       context: context,
//                       builder: (_) => ProfileDialog(chat: chat),
//                     );
//                   },
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(child: ChatInfoColumn(chat: chat)),
//                 const SizedBox(width: 12),
//                 ChatMetaInfo(chat: chat),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// lib/features/home/presentation/view/widget/chat_item.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/widgets/profile_dialog.dart';
import 'package:hudhud/features/chat/presentation/view/chat_view.dart';
import 'package:hudhud/features/home/data/chat_model.dart';
import 'package:hudhud/features/home/presentation/controller/home_controller.dart';
import 'chat_avatar.dart';
import 'chat_info_column.dart';
import 'chat_meta_info.dart';

class ChatItem extends StatelessWidget {
  final ChatModel chat;
  const ChatItem({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Material(
        color: Colors.transparent,
        child: GestureDetector(
          onLongPress: () => _showChatOptions(context, chat),
          child: InkWell(
            onTap: () => Get.toNamed(ChatView.routeName, arguments: chat),
            borderRadius: BorderRadius.circular(12),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // FIX: show group icon for groups, avatar for normal chats
                  chat.isGroup
                      ? _GroupAvatar(chat: chat)
                      : ChatAvatar(
                          chat: chat,
                          onTap: () => showDialog(
                            context: context,
                            builder: (_) => ProfileDialog(chat: chat),
                          ),
                        ),
                  const SizedBox(width: 16),
                  Expanded(child: ChatInfoColumn(chat: chat)),
                  const SizedBox(width: 12),
                  ChatMetaInfo(chat: chat),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Group avatar widget — shows a group icon with gradient background.
class _GroupAvatar extends StatelessWidget {
  final ChatModel chat;
  const _GroupAvatar({required this.chat});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.primaryButtonGradient,
      ),
      child: const Icon(Icons.group, color: Colors.white, size: 26),
    );
  }
}

void _showChatOptions(BuildContext context, ChatModel chat) {
  final homeController = Get.find<HomeController>();
  showModalBottomSheet(
    context: context,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    builder: (_) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(
              chat.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
              color: AppColors.iconColor(context),
            ),
            title: Text(
              chat.isPinned ? 'إلغاء التثبيت' : 'تثبيت المحادثة',
              style: TextStyle(color: AppColors.primaryText(context)),
            ),
            onTap: () {
              Navigator.pop(context);
              homeController.togglePin(chat);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text('حذف المحادثة',
                style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              homeController.deleteChat(chat);
            },
          ),
        ],
      ),
    ),
  );
}