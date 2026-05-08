// lib/features/chat/presentation/view/widgets/image_message_bubble.dart

import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hudhud/domain/entities/message.dart';
// import 'package:hudhud/features/chat/presentation/view/widgets/message_status_icon.dart'; // تأكد من المسار
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class ImageMessageBubble extends StatelessWidget {
  final String imagePath; // قد يكون رابط أو مسار محلي
  final bool isSender;
  final MessageEntity? message; // ✅ نحتاج الرسالة كاملة للوقت والحالة

  const ImageMessageBubble({
    super.key,
    required this.imagePath,
    required this.isSender,
    this.message, // اجعله اختيارياً أو اجبارياً حسب حاجتك
  });

  @override
  Widget build(BuildContext context) {
    // تنظيف الرابط
    final String cleanPath = imagePath.trim();
    final bool isNetwork = cleanPath.startsWith('http');

    return Stack(
      // ✅ هنا نستخدم Stack
      children: [
        // 1. الطبقة السفلية: الصورة نفسها
        Container(
          constraints: const BoxConstraints(maxWidth: 250, maxHeight: 300),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: isNetwork
                ? _buildNetworkImage(cleanPath)
                : _buildLocalImage(cleanPath),
          ),
        ),

        // 2. الطبقة العلوية: الوقت وحالة الرسالة (فقط إذا توفرت الرسالة)
        if (message != null)
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black45, // خلفية شفافة داكنة
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // الوقت
                  // Text(
                  //   _formatTime(message!.time),
                  //   style: const TextStyle(color: Colors.white, fontSize: 10),
                  // ),

                  // الصحوح (للمرسل فقط)
                  // if (isSender) ...[
                  //   const SizedBox(width: 4),
                  //   MessageStatusIcon(
                  //     status: message!.status,
                  //   ), // ✅ الأيقونة التي صنعناها
                  // ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  // دالة مساعدة لتنسيق الوقت
  // String _formatTime(DateTime time) {
  //   return "${time.hour}:${time.minute.toString().padLeft(2, '0')}";
  // }

  Widget _buildNetworkImage(String url) {
    // طباعة الرابط للتأكد منه في الكونسول
    // print("🖼️ Loading Image: $url");

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      // استخدام cacheManager مخصص لتجنب مشاكل قاعدة البيانات الافتراضية
      cacheManager: DefaultCacheManager(),
      placeholder: (context, url) => Container(
        alignment: Alignment.center,
        width: 200,
        height: 200,
        child: const SizedBox(
          width: 30,
          height: 30,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      errorWidget: (context, url, error) {
        print("❌ Error loading image $url: $error");
        return Container(
          width: 200,
          height: 200,
          color: Colors.grey[300],
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.broken_image, color: Colors.grey, size: 40),
              const SizedBox(height: 5),
              const Text("فشل التحميل", style: TextStyle(fontSize: 12)),
              // عرض جزء من الرابط لمعرفة المشكلة (لأغراض التصحيح)
              Text(
                url.split('/').last,
                style: const TextStyle(fontSize: 8, color: Colors.grey),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLocalImage(String path) {
    final file = File(path);
    if (!file.existsSync()) {
      return Container(
        width: 200,
        height: 200,
        color: Colors.grey[300],
        alignment: Alignment.center,
        child: const Text("الصورة غير موجودة"),
      );
    }

    return Image.file(
      file,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 200,
          height: 200,
          color: Colors.grey[300],
          child: const Icon(Icons.error),
        );
      },
    );
  }
}
