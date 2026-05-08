

import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';

class DocumentMessageBubble extends StatelessWidget {
  final String fileName;
  final bool isSender;

  const DocumentMessageBubble({
    super.key,
    required this.fileName,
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
          topLeft: isSender ? const Radius.circular(15) : const Radius.circular(5),
          topRight: isSender ? const Radius.circular(5) : const Radius.circular(16),
          bottomLeft: isSender ? const Radius.circular(15) : const Radius.circular(0),
          bottomRight: isSender ? const Radius.circular(0) : const Radius.circular(15),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                fileName,
                style: AppTextStyles.regular12(context).copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
              Text(
                '1.2 MB',
                style: AppTextStyles.regular11(context).copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
          const SizedBox(width: 10),
          Icon(
            Icons.insert_drive_file,
            size: 24,
            color: isSender ? AppColors.primaryButton : AppColors.primaryButton,
          ),
        ],
      ),
    );
  }
}