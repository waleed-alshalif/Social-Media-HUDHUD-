// lib/features/chat/presentation/view/widgets/message_bubble.dart

import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';

class MessageBubble extends StatelessWidget {
  final String text;
  final bool isSender;
  // [NEW] sender name shown only in group chats, empty string = hide it
  final String senderName;

  const MessageBubble({
    required this.text,
    required this.isSender,
    this.senderName = '',
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        top: 0,
        right: isSender ? 20 : 60,
        left: isSender ? 60 : 20,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.75,
      ),
      decoration: BoxDecoration(
        color: isSender
            ? AppColors.chatButtonsender(context)
            : AppColors.chatButtonresive(context),
        borderRadius: BorderRadius.only(
          topLeft: isSender
              ? const Radius.circular(15)
              : const Radius.circular(5),
          topRight: isSender
              ? const Radius.circular(5)
              : const Radius.circular(16),
          bottomLeft: isSender
              ? const Radius.circular(15)
              : const Radius.circular(0),
          bottomRight: isSender
              ? const Radius.circular(0)
              : const Radius.circular(15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // [NEW] Show sender nickname above the text for received group messages
          if (!isSender && senderName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                senderName,
                style: AppTextStyles.regular14(context).copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _nameColor(senderName),
                ),
                textDirection: TextDirection.ltr,
              ),
            ),

          Text(
            text,
            style: AppTextStyles.regular14(context).copyWith(
              color: isSender
                  ? AppColors.chatTextSender(context)
                  : AppColors.chatTextReceiver(context),
            ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  /// Generates a consistent color per sender name so each member
  /// gets a distinct color, making it easy to tell who said what.
  Color _nameColor(String name) {
    const colors = [
      Color(0xFF1E88E5), // blue
      Color(0xFF43A047), // green
      Color(0xFFE53935), // red
      Color(0xFF8E24AA), // purple
      Color(0xFFFB8C00), // orange
      Color(0xFF00ACC1), // cyan
    ];
    int hash = name.codeUnits.fold(0, (a, b) => a + b);
    return colors[hash % colors.length];
  }
}