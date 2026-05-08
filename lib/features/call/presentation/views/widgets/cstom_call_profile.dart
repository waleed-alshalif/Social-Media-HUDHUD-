// import 'package:flutter/material.dart';
// import 'package:hudhud/core/utils/app_images.dart';
// import 'package:hudhud/core/utils/app_text_styles.dart';

// class CstomCallProfile extends StatelessWidget {
//   const CstomCallProfile({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Image.asset(Assets.imagesProfileChats),
//         const SizedBox(height: 12),
//         Text('وليد الشليف', style: AppTextStyles.regular18(context)),
//         const SizedBox(height: 6),
//         Opacity(
//           opacity: 0.47,
//           child: Text('...جاري الاتصال', style: AppTextStyles.regular11(context)),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hudhud/controllers/call_controller.dart';
// import 'package:hudhud/core/utils/app_colors.dart';

class CstomCallProfile extends StatelessWidget {
  const CstomCallProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CallController>(
      builder: (controller) {
        // 1. استخراج الاسم ومعالجته
        String displayName = 'Unknown';
        String initials = '?';

        if (controller.currentPeerJid != null && controller.currentPeerJid!.isNotEmpty) {
          // حذف النطاق @domain واخذ الاسم فقط
          displayName = controller.currentPeerJid!.split('@')[0];
          
          // استخراج الأحرف الأولى (حرف أو حرفين)
          if (displayName.isNotEmpty) {
            initials = displayName[0].toUpperCase();
            if (displayName.length > 1) {
              initials += displayName[1].toUpperCase();
            }
          }
        }

        return Column(
          children: [
            // 2. دائرة الأحرف (Avatar)
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // لون خلفية الدائرة (يمكنك تغييره أو جعله عشوائياً)
                color: Colors.white.withOpacity(0.2), 
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Center(
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 15),
            
            // 3. اسم المستخدم
            Text(
              displayName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
            
            const SizedBox(height: 8),
            
            // 4. حالة المكالمة
            Text(
              controller.isVideoCall ? "مكالمة فيديو.." : "مكالمة صوتية..",
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 16,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        );
      },
    );
  }
}