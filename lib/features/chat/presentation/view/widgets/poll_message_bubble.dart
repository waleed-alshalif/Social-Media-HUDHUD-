// lib/features/chat/presentation/view/widgets/poll_message_bubble.dart

import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';

class PollMessageBubble extends StatelessWidget {
  final String question;
  final bool isSender;

  const PollMessageBubble({
    super.key,
    required this.question,
    required this.isSender,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        top: 8,
        right: isSender ? 20 : 60,
        left: isSender ? 60 : 20,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.7,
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
        children: [
          Text(
            question,
            style: AppTextStyles.regular12(
              context,
            ).copyWith(color: Colors.black, fontWeight: FontWeight.bold),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 8),
          _buildOption('الخيار الأول', 30, context),
          const SizedBox(height: 6),
          _buildOption('الخيار الثاني', 70, context),
          const SizedBox(height: 8),
          Text(
            '2 أصوات • انتهى',
            style: AppTextStyles.regular11(
              context,
            ).copyWith(color: Colors.grey[600]),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  Widget _buildOption(String text, int percent, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          text,
          style: const TextStyle(fontSize: 14),
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: 4),
        Stack(
          children: [
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Container(
              width: percent * 2.0,
              height: 8,
              decoration: BoxDecoration(
                color: isSender
                    ? AppColors.secondaryBackground(context)
                    : AppColors.secondaryButton(context),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
        Text(
          '$percent%',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }
}
