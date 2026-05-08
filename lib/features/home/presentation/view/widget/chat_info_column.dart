// lib/features/home/presentation/view/widget/chat_info_column.dart

import 'package:flutter/material.dart';
import 'package:hudhud/features/home/data/chat_model.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/core/utils/app_colors.dart';

class ChatInfoColumn extends StatelessWidget {
  final ChatModel chat;
  const ChatInfoColumn({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          chat.name,
          style: AppTextStyles.regular12(context).copyWith(color: AppColors.primaryText(context)),
        ),
        Text(
          chat.message.replaceAll('\n', ' '),
          style: AppTextStyles.regular12(context).copyWith(color: AppColors.primaryText(context)),
          maxLines: 1, 
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}