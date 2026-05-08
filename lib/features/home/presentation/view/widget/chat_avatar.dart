// import 'package:flutter/material.dart';
// import 'package:hudhud/core/utils/app_colors.dart';
// import 'package:hudhud/features/home/data/chat_model.dart';

// class ChatAvatar extends StatelessWidget {
//   final ChatModel chat;
//   const ChatAvatar({super.key, required this.chat});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 48,
//       height: 48,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         gradient: chat.hasStory && !chat.isStorySeen
//             ?  LinearGradient(colors: [AppColors.primaryButton, AppColors.primaryButton])
//             : null,
//         border: chat.hasStory
//             ? Border.all(
//                 color: chat.isStorySeen ? Colors.grey.shade400 : Colors.transparent,
//                 width: 2,
//               )
//             : null,
//       ),
//       padding: const EdgeInsets.all(2),
//       child: CircleAvatar(
//         radius: 22,
//         backgroundImage: AssetImage(chat.profileImage),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hudhud/core/utils/app_colors.dart'; // تأكد من المسار
import 'package:hudhud/features/home/data/chat_model.dart';

class ChatAvatar extends StatelessWidget {
  final ChatModel? chat;
  final String? directUrl;
  final double size;
  final VoidCallback? onTap;

  const ChatAvatar({
    super.key,
    this.chat,
    this.directUrl,
    this.size = 48,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // تحديد رابط الصورة والاسم
    final String imageUrl = directUrl ?? chat?.profileImage ?? '';
    final String name = chat?.name ?? '?';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          // إذا لم تكن هناك صورة صالحة، نضع خلفية ملونة جميلة
          color: _isValidImage(imageUrl)
              ? Colors.transparent
              : AppColors.primaryButton, // أو اختر لوناً عشوائياً
          border: Border.all(color: Colors.grey.withOpacity(0.2), width: 1),
        ),
        child: ClipOval(child: _buildContent(imageUrl, name)),
      ),
    );
  }

  // دالة لفحص هل الرابط صالح كصورة أم لا
  bool _isValidImage(String url) {
    if (url.isEmpty) return false;
    if (url.startsWith('http')) return true;
    if (url.contains('assets/'))
      return true; // نفترض أن أي مسار محلي يحتوي assets
    return false;
  }

  Widget _buildContent(String url, String name) {
    // 1. رابط إنترنت
    if (url.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        placeholder: (context, url) => Center(
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        ),
        // إذا فشل التحميل، نعرض الحرف الأول
        errorWidget: (context, url, error) => _buildInitials(name),
      );
    }

    // 2. صورة محلية (يجب التأكد أنها ليست مجرد اسم عشوائي)
    // هنا نفترض أن الصور المحلية يجب أن تكون ضمن مسار assets المعروف
    if (url.isNotEmpty && (url.contains('/') || url.contains('\\'))) {
      return Image.asset(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildInitials(name),
      );
    }

    // 3. الافتراضي: الحرف الأول من الاسم
    return _buildInitials(name);
  }

  // ويدجت لعرض الحروف الأولى
  Widget _buildInitials(String name) {
    String char = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return Center(
      child: Text(
        char,
        style: TextStyle(
          color: Colors.white, // النص أبيض ليظهر على الخلفية الملونة
          fontWeight: FontWeight.bold,
          fontSize: size * 0.45,
        ),
      ),
    );
  }
}
