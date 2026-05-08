// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:hudhud/controllers/call_controller.dart';
// import 'package:hudhud/core/utils/app_colors.dart';
// import 'package:hudhud/core/utils/app_images.dart';
// import 'package:hudhud/core/utils/app_text_styles.dart';
// import 'package:hudhud/features/call/presentation/views/video_call_view.dart';
// import 'package:hudhud/features/call/presentation/views/voice_call_view.dart';
// import 'package:hudhud/features/home/data/chat_model.dart';
// import 'package:hudhud/features/profile/presentation/view/Other_person_profile_view.dart';
// import 'package:get/get.dart';

// class AppBarChatView extends StatelessWidget {
//   final ChatModel chat;
//   const AppBarChatView({super.key, required this.chat});

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Container(
//         decoration: BoxDecoration(
//           color: AppColors.secondaryBackground(context),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 10,
//               offset: const Offset(0, 4),
//             ),
//           ],
//           borderRadius: const BorderRadius.only(
//             bottomLeft: Radius.circular(26),
//             bottomRight: Radius.circular(26),
//           ),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           child: Row(
//             children: [
//               _buildIconButton(
//                 context,
//                 iconPath: Assets.imagesChatBack,
//                 onTap: () => Navigator.pop(context),
//               ),

//               const SizedBox(width: 8),

//               Expanded(
//                 child: InkWell(
//                   borderRadius: BorderRadius.circular(12),
//                   onTap: () {
//                     Navigator.pushNamed(
//                       context,
//                       OtherPersonProfileView.routeName,
//                       arguments: chat,
//                     );
//                   },
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 4.0,
//                       vertical: 4.0,
//                     ),
//                     child: Row(
//                       children: [
//                         Container(
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             border: Border.all(
//                               color: AppColors.primaryButton.withOpacity(0.2),
//                               width: 1.5,
//                             ),
//                           ),
//                           child: CircleAvatar(
//                             radius: 20,
//                             backgroundColor: Colors.grey[200],
//                             // ✅ استخدام دالة التحقق من نوع الصورة
//                             backgroundImage: _getImageProvider(
//                               chat.profileImage,
//                             ),
//                             onBackgroundImageError: (_, __) {},
//                           ),
//                         ),
//                         const SizedBox(width: 12),

//                         Expanded(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 chat.name,
//                                 style: AppTextStyles.regular14(context)
//                                     .copyWith(
//                                       fontWeight: FontWeight.bold,
//                                       color: Theme.of(
//                                         context,
//                                       ).textTheme.bodyLarge?.color,
//                                     ),
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                               const SizedBox(height: 2),
//                               // حالة الاتصال هل متصل ام لا 
//                               // Row(
//                               //   children: [
//                               //     Container(
//                               //       width: 8,
//                               //       height: 8,
//                               //       decoration: const BoxDecoration(
//                               //         color: Colors.lightGreen,
//                               //         shape: BoxShape.circle,
//                               //       ),
//                               //     ),
//                               //     const SizedBox(width: 4),
//                               //     Text(
//                               //       'نشط الآن',
//                               //       style: AppTextStyles.regular12(context)
//                               //           .copyWith(
//                               //             color: AppColors.active(context),
//                               //             fontSize: 11,
//                               //           ),
//                               //     ),
//                               //   ],
//                               // ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),

//               _buildIconButton(
//                 context,
//                 iconPath: Assets.imagesChatCall,
//                 onTap: () => Get.toNamed(VoiceCallView.routeName),
//               ),

//               const SizedBox(width: 4),

//               _buildIconButton(
//                 context,
//                 iconPath: Assets.imagesChatVideo,
//                 onTap: () async {
//                   // 1. الانتقال للصفحة (سيتم إنشاء CallController وفتح الكاميرا)
//                   Get.toNamed(VideoCallView.routeName);

//                   // 2. انتظار قليلاً حتى يتم تهيئة الكنترولر (اختياري لكن آمن)
//                   await Future.delayed(const Duration(seconds: 1));

//                   // 3. البدء في الاتصال بالطرف الآخر
//                   // chat.name يحتوي على اسم المستخدم (JID)
//                   if (Get.isRegistered<CallController>()) {
//                     Get.find<CallController>().startCall(chat.name);
//                   }
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ✅ دالة مساعدة لتحديد نوع الصورة (شبكة أو محلية) وتجنب الانهيار
//   ImageProvider _getImageProvider(String imagePath) {
//     if (imagePath.isEmpty) {
//       return const AssetImage('assets/images/default_avatar.png');
//     }
//     if (imagePath.startsWith('http')) {
//       return NetworkImage(imagePath);
//     }
//     return AssetImage(imagePath);
//   }

//   Widget _buildIconButton(
//     BuildContext context, {
//     required String iconPath,
//     required VoidCallback onTap,
//   }) {
//     return Material(
//       color: Colors.transparent,
//       child: InkWell(
//         borderRadius: BorderRadius.circular(12),
//         onTap: onTap,
//         child: Container(
//           width: 44,
//           height: 44,
//           alignment: Alignment.center,
//           decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
//           child: SvgPicture.asset(
//             iconPath,
//             width: 24,
//             height: 24,
//             colorFilter: ColorFilter.mode(
//               AppColors.iconColor(context),
//               BlendMode.srcIn,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }


// lib/features/chat/presentation/view/widgets/app_bar_chat_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hudhud/controllers/call_controller.dart';
import 'package:hudhud/core/server_config.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/features/call/presentation/views/video_call_view.dart';
import 'package:hudhud/features/call/presentation/views/voice_call_view.dart';
import 'package:hudhud/features/home/data/chat_model.dart';
import 'package:hudhud/features/profile/presentation/view/Other_person_profile_view.dart';

class AppBarChatView extends StatelessWidget {
  final ChatModel chat;
  const AppBarChatView({super.key, required this.chat});

  // ── Normalize JID: ensure it has @domain suffix ─────────────────────────
  String get _peerJid {
    final name = chat.name.trim();
    if (name.contains('@')) return name;
    return '$name@${ServerConfig.xmppDomain}';
  }

  // ── Shared call starter ──────────────────────────────────────────────────
  Future<void> _startCall({required bool isVideo}) async {
    // 1. Register CallController as permanent BEFORE navigating
    //    so the view's initState finds it immediately
    if (!Get.isRegistered<CallController>()) {
      Get.put(CallController(), permanent: true);
    }
    final callCtrl = Get.find<CallController>();

    // 2. Pre-warm media so tracks are ready before the offer is sent
    await callCtrl.openUserMedia(isVideo: isVideo);

    // 3. Navigate to the call screen (named route so Get.until works)
    if (isVideo) {
      Get.toNamed(VideoCallView.routeName);
    } else {
      Get.toNamed(VoiceCallView.routeName);
    }

    // 4. Small delay for the view's initState/renderer to complete
    await Future.delayed(const Duration(milliseconds: 300));

    // 5. Start the WebRTC call (send offer to peer)
    if (Get.isRegistered<CallController>()) {
      Get.find<CallController>().startCall(_peerJid, isVideo: isVideo);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.secondaryBackground(context),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(26),
            bottomRight: Radius.circular(26),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              _buildIconButton(
                context,
                iconPath: Assets.imagesChatBack,
                onTap: () => Navigator.pop(context),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.pushNamed(
                    context,
                    OtherPersonProfileView.routeName,
                    arguments: chat,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4.0,
                      vertical: 4.0,
                    ),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primaryButton.withOpacity(0.2),
                              width: 1.5,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.grey[200],
                            backgroundImage: _getImageProvider(
                              chat.profileImage,
                            ),
                            onBackgroundImageError: (_, __) {},
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                chat.name,
                                style: AppTextStyles.regular14(context)
                                    .copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.color,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Call button — video call icon, starts as video ──
              _buildIconButton(
                context,
                iconPath: Assets.imagesChatVideo,
                onTap: () => _startCall(isVideo: true),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ImageProvider _getImageProvider(String imagePath) {
    if (imagePath.isEmpty) {
      return const AssetImage('assets/images/default_avatar.png');
    }
    if (imagePath.startsWith('http')) return NetworkImage(imagePath);
    return AssetImage(imagePath);
  }

  Widget _buildIconButton(
    BuildContext context, {
    required String iconPath,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration:
              BoxDecoration(borderRadius: BorderRadius.circular(12)),
          child: SvgPicture.asset(
            iconPath,
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(
              AppColors.iconColor(context),
              BlendMode.srcIn,
            ),
          ),
        ),
      ),
    );
  }
}