// lib/features/chat/presentation/view/widgets/chat_message_item.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hudhud/controllers/chat_controller.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/domain/entities/message.dart';

// ✅ استيراد الفقاعات
import 'package:hudhud/features/chat/presentation/view/widgets/message_bubble.dart'; // للنص
import 'package:hudhud/features/chat/presentation/view/widgets/image_message_bubble.dart';
import 'package:hudhud/features/chat/presentation/view/widgets/file_message_bubble.dart'; // استخدمنا هذا بدلاً من Document
import 'package:hudhud/features/chat/presentation/view/widgets/voice_massage_bubble.dart';
import 'package:hudhud/features/chat/presentation/view/widgets/location_message_bubble.dart';
import 'package:hudhud/features/chat/presentation/view/widgets/poll_message_bubble.dart';
import 'package:hudhud/features/chat/presentation/view/widgets/contact_message_bubble.dart';

class ChatMessageItem extends StatelessWidget {
  final MessageEntity message;

  const ChatMessageItem({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isSender = message.isSender;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Align(
        alignment: message.isSender
            ? Alignment.centerRight
            : Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: message.isSender
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onLongPress: () => _showMessageOptions(context, message),
              child: _buildMessageBubble(message),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4, right: 4, top: 2),
              child: Text(
                TimeOfDay.fromDateTime(message.time).format(context),
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.secondaryText(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

Widget _buildMessageBubble(MessageEntity msg) {
  final content = msg.content;

  if (content is TextContent) {
    return MessageBubble(
      text: content.text,
      isSender: msg.isSender,
      senderName: msg.senderName,
    );
  } else if (msg.type == 'voice' || content is VoiceContent) {
    String url = '';
    String duration = '00:00';
    bool isViewOnce = false;
    if (content is VoiceContent) {
      url = content.url;
      duration = content.duration;
      isViewOnce = content.isViewOnce;
    } else if (content is FileContent) {
      url = content.url;
    }
    return _withSenderName(
      msg,
      VoiceMessageBubble(
        message: msg,
        audioUrl: url,
        durationStr: duration,
        isSender: msg.isSender,
        isViewOnce: isViewOnce,
      ),
    );
  } else if (msg.type == 'image') {
    String url = '';
    if (content is FileContent) url = content.url;
    return _withSenderName(
      msg,
      ImageMessageBubble(
        imagePath: url,
        isSender: msg.isSender,
        message: msg,
      ),
    );
  } else if (msg.type == 'file' || msg.type == 'document') {
    if (content is FileContent) {
      if (content.fileName.toLowerCase().endsWith('.m4a') ||
          content.fileName.startsWith('voice_record')) {
        return _withSenderName(
          msg,
          VoiceMessageBubble(
            message: msg,
            audioUrl: content.url,
            durationStr: '00:00',
            isSender: msg.isSender,
          ),
        );
      }
      return _withSenderName(
        msg,
        FileMessageBubble(content: content, isSender: msg.isSender),
      );
    }
    return const Text("ملف غير صالح");
  } else if (content is LocationContent) {
    return LocationMessageBubble(
      coordinates: "${content.latitude},${content.longitude}",
      isSender: msg.isSender,
    );
  } else if (content is PollContent) {
    return PollMessageBubble(question: content.question, isSender: msg.isSender);
  } else if (content is ContactContent) {
    return ContactMessageBubble(
      contactInfo: "${content.name}\n${content.phone}",
      isSender: msg.isSender,
    );
  } else {
    return const SizedBox.shrink();
  }
}

Widget _withSenderName(MessageEntity msg, Widget bubble) {
  if (msg.isSender || msg.senderName.isEmpty) return bubble;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 12, bottom: 2),
        child: Text(
          msg.senderName,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: _nameColor(msg.senderName),
            fontFamily: 'Cairo',
          ),
        ),
      ),
      bubble,
    ],
  );
}

Color _nameColor(String name) {
  const colors = [
    Color(0xFF1E88E5),
    Color(0xFF43A047),
    Color(0xFFE53935),
    Color(0xFF8E24AA),
    Color(0xFFFB8C00),
    Color(0xFF00ACC1),
  ];
  int hash = name.codeUnits.fold(0, (a, b) => a + b);
  return colors[hash % colors.length];
}

  void _showMessageOptions(BuildContext context, MessageEntity message) {
    final controller = Get.find<ChatController>();

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.content is TextContent)
              ListTile(
                leading: Icon(Icons.copy, color: AppColors.iconColor(context)),
                title: Text(
                  'نسخ النص',
                  style: TextStyle(color: AppColors.primaryText(context)),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Clipboard.setData(
                    ClipboardData(text: (message.content as TextContent).text),
                  );
                  Get.snackbar(
                    'تم',
                    'تم نسخ النص',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.secondaryBackground(context),
                    colorText: AppColors.primaryText(context),
                  );
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: Text(
                'حذف الرسالة',
                style: TextStyle(color: AppColors.primaryText(context)),
              ),
              onTap: () {
                Navigator.pop(context);
                controller.deleteMessage(message);
              },
            ),
          ],
        ),
      ),
    );
  }
}
