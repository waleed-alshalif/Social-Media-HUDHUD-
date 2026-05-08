import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:hudhud/core/utils/app_colors.dart'; // تأكد من المسار الصحيح
import 'package:hudhud/features/home/data/chat_model.dart';
import 'package:hudhud/features/chat/presentation/view/chat_view.dart';

class ProfileDialog extends StatelessWidget {
  final ChatModel chat;

  const ProfileDialog({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    // تحديد الألوان بناءً على الثيم الحالي
    final backgroundColor = AppColors.primaryBackground(context);
    final primaryTextColor = AppColors.primaryText(context);
    final iconColor = AppColors.iconColor(context);
    final buttonColor = AppColors.primaryButton; 

    return Dialog(
      backgroundColor: Colors.transparent, 
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor, // لون الخلفية (داكن/فاتح)
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
             BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. الصورة
            SizedBox(
              width: double.infinity,
              height: 300,
              child: Stack(
                children: [
                   Container(
                     width: double.infinity,
                     height: double.infinity,
                     color: Colors.grey[300], // خلفية مؤقتة
                     child: _buildProfileImage(),
                   ),
                   // شريط الاسم الشفاف فوق الصورة
                   Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black54, Colors.transparent],
                        ),
                      ),
                      child: Text(
                        chat.name,
                        style: const TextStyle(
                          color: Colors.white, // الاسم فوق الصورة دائماً أبيض ليكون واضحاً
                          fontSize: 18, 
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(blurRadius: 2, color: Colors.black, offset: Offset(1, 1))
                          ]
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. شريط الأزرار السفلي
            Container(
              color: backgroundColor,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    context: context,
                    icon: Icons.message, 
                    color: buttonColor, // اللون الأصفر/الذهبي
                    onTap: () {
                      Get.back();
                      Get.toNamed(ChatView.routeName, arguments: chat);
                    }
                  ),
                  _buildActionButton(
                    context: context,
                    icon: Icons.call, 
                    color: buttonColor, 
                    onTap: () => Get.snackbar("تنبيه", "ميزة الاتصال قادمة قريباً", 
                      colorText: primaryTextColor, backgroundColor: backgroundColor)
                  ),
                  _buildActionButton(
                    context: context,
                    icon: Icons.videocam, 
                    color: buttonColor, 
                    onTap: () => Get.snackbar("تنبيه", "ميزة الفيديو قادمة قريباً", 
                       colorText: primaryTextColor, backgroundColor: backgroundColor)
                  ),
                  _buildActionButton(
                    context: context,
                    icon: Icons.info_outline, 
                    color: iconColor.withOpacity(0.7), // لون الأيقونة العادي (بني/أبيض)
                    onTap: () {
                       // فتح صفحة التفاصيل
                    }
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImage() {
    if (chat.profileImage.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: chat.profileImage,
        fit: BoxFit.cover,
        placeholder: (context, url) => const Center(
          child: CircularProgressIndicator(color: AppColors.primaryButton),
        ),
        errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 50, color: Colors.grey),
      );
    } else if (chat.profileImage.isNotEmpty) {
      return Image.asset(
        chat.profileImage,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => 
            const Icon(Icons.person, size: 80, color: Colors.grey),
      );
    }
    return const Icon(Icons.person, size: 100, color: Colors.grey);
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon, 
    required Color color, 
    required VoidCallback onTap
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          // تأثير خفيف عند الضغط أو الخلفية
          color: Theme.of(context).brightness == Brightness.dark 
              ? Colors.white.withOpacity(0.05) 
              : Colors.black.withOpacity(0.05),
        ),
        child: Icon(icon, color: color, size: 26),
      ),
    );
  }
}