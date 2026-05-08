import 'dart:io';
import 'package:flutter/material.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:hudhud/core/utils/app_colors.dart';

class ChatEmojiPicker extends StatelessWidget {
  final TextEditingController controller;

  const ChatEmojiPicker({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300, // ارتفاع كبير ومناسب (يشبه ارتفاع الكيبورد)
      color: AppColors.primaryBackground(context),
      child: EmojiPicker(
        onEmojiSelected: (category, emoji) {
          // إضافة الإيموجي للنص الحالي
          controller.text += emoji.emoji;
        },
        config: Config(
          // إعدادات عرض الإيموجي
          emojiViewConfig: EmojiViewConfig(
            columns: 7,
            emojiSizeMax: 28 * (Platform.isIOS ? 1.30 : 1.0),
            backgroundColor: AppColors.primaryBackground(context),
            buttonMode: ButtonMode.MATERIAL,
          ),
          
          // إعدادات الشريط السفلي (بحث وحذف)
          bottomActionBarConfig: BottomActionBarConfig(
            showBackspaceButton: true,
            showSearchViewButton: false,
            backgroundColor: AppColors.secondaryBackground(context),
            buttonColor: AppColors.secondaryBackground(context),
            buttonIconColor: AppColors.primaryText(context).withOpacity(0.4),
          ),
          
          // إعدادات شريط الفئات العلوي
          categoryViewConfig: CategoryViewConfig(
            indicatorColor: AppColors.primaryButton,
            iconColor: AppColors.primaryText(context),
            iconColorSelected: AppColors.primaryButton, // اللون الذهبي عند التحديد
            backspaceColor: AppColors.primaryButton,
            backgroundColor: AppColors.primaryBackground(context),
            dividerColor: Colors.transparent,
            tabBarHeight: 40,
          ),
          
          // إعدادات البحث
          searchViewConfig: SearchViewConfig(
            backgroundColor: AppColors.primaryBackground(context),
            buttonIconColor: AppColors.primaryText(context),
          ),
        ),
      ),
    );
  }
}