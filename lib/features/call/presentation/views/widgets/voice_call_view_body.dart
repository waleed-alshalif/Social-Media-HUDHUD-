// // lib/features/call/presentation/views/widgets/voice_call_view_body.dart

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:hudhud/controllers/call_controller.dart';
// import 'package:hudhud/core/utils/app_colors.dart';
// import 'custom_call_back.dart';
// import 'cstom_call_profile.dart';
// import '../video_call_view.dart';

// class VoiceCallViewBody extends StatefulWidget {
//   const VoiceCallViewBody({super.key});

//   @override
//   State<VoiceCallViewBody> createState() => _VoiceCallViewBodyState();
// }

// class _VoiceCallViewBodyState extends State<VoiceCallViewBody> {
//   // ✅ استخدام put لضمان الإنشاء
//   final CallController callController = Get.put(CallController());

//   bool isMuted = false;
//   late bool isSpeakerOn;

//   @override
//   void initState() {
//     super.initState();
//     isSpeakerOn = callController.isSpeakerOn;
    
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//        // التأكد من تشغيل الصوت فقط
//        if (callController.localStream == null) {
//          callController.openUserMedia(isVideo: false);
//        }
//        if (mounted) setState(() {});
//     });
//   }

//   @override
//   void dispose() {
//     // ✅✅✅ هام جداً: حذف الكنترولر عند الخروج ليتم استقبال مكالمات جديدة مستقبلاً
//     callController.hangUp();
//     Get.delete<CallController>(); 
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return GetBuilder<CallController>(
//       builder: (controller) {
//         return Scaffold(
//           // ✅ الخلفية بالتدرج اللوني الجديد
//           body: Container(
//             decoration: const BoxDecoration(
//               gradient: AppColors.primaryButtonGradient, 
//             ),
//             child: Stack(
//               children: [
//                 const Positioned(top: 50, left: 16, child: CustomCallBack()),
                
//                 const Positioned(
//                   top: 150, 
//                   left: 0, 
//                   right: 0, 
//                   child: CstomCallProfile()
//                 ),
                
//                 Positioned(
//                   left: 20,
//                   right: 20,
//                   bottom: 50,
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//                       // الترتيب: (سبيكر - فيديو - كتم - إغلاق)
//                       // يظهر للمستخدم العربي (إغلاق - كتم - فيديو - سبيكر)

//                       // 🔊 1. زر السبيكر
//                       _buildCircleButton(
//                         icon: controller.isSpeakerOn ? Icons.volume_up : Icons.volume_off,
//                         isActive: controller.isSpeakerOn,
//                         onTap: () {
//                           controller.toggleSpeaker();
//                           setState(() => isSpeakerOn = controller.isSpeakerOn);
//                         },
//                       ),

//                       // 📹 2. زر التحويل لفيديو
//                       _buildCircleButton(
//                         icon: Icons.videocam,
//                         isActive: false,
//                         onTap: () {
//                           Get.off(() => const VideoCallView());
//                           controller.openUserMedia(isVideo: true);
//                         },
//                       ),

//                       // 🎤 3. زر الكتم
//                       _buildCircleButton(
//                         icon: isMuted ? Icons.mic_off : Icons.mic,
//                         isActive: isMuted,
//                         onTap: () {
//                           setState(() => isMuted = !isMuted);
//                           if (controller.localStream != null) {
//                             var tracks = controller.localStream!.getAudioTracks();
//                             if (tracks.isNotEmpty) tracks[0].enabled = !isMuted;
//                           }
//                         },
//                       ),

//                       // 📞 4. زر إنهاء المكالمة
//                       _buildCircleButton(
//                         icon: Icons.call_end,
//                         color: Colors.red,
//                         iconColor: Colors.white,
//                         onTap: () {
//                           controller.hangUp();
//                           Get.back(); // الخروج من الصفحة
//                         },
//                       ),
//                     ],
//                   ),
//                 )
//               ],
//             ),
//           ),
//         );
//       }
//     );
//   }

//   Widget _buildCircleButton({
//     required IconData icon,
//     required VoidCallback onTap,
//     bool isActive = false,
//     Color? color,
//     Color? iconColor,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 60,
//         height: 60,
//         decoration: BoxDecoration(
//           color: color ?? (isActive ? Colors.white : Colors.black.withOpacity(0.1)),
//           shape: BoxShape.circle,
//           border: Border.all(color: Colors.white.withOpacity(0.5), width: 1),
//         ),
//         child: Icon(
//           icon,
//           size: 30,
//           color: iconColor ?? (isActive ? AppColors.secondaryButton(context) : Colors.white),
//         ),
//       ),
//     );
//   }
// }



// lib/features/call/presentation/views/widgets/voice_call_view_body.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hudhud/controllers/call_controller.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'custom_call_back.dart';
import 'cstom_call_profile.dart';
import 'package:hudhud/features/call/presentation/views/video_call_view.dart';

class VoiceCallViewBody extends StatefulWidget {
  const VoiceCallViewBody({super.key});

  @override
  State<VoiceCallViewBody> createState() => _VoiceCallViewBodyState();
}

class _VoiceCallViewBodyState extends State<VoiceCallViewBody> {
  late final CallController _ctrl;
  bool _isMuted = false;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<CallController>()) {
      Get.put(CallController(), permanent: true);
    }
    _ctrl = Get.find<CallController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_ctrl.localStream == null) {
        _ctrl.openUserMedia(isVideo: false);
      }
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    // NEVER call hangUp() here — may be switching to video view
    super.dispose();
  }

  Future<void> _hangUp() async {
    // hangUp() sends bye, closes media, pops ALL call/ringing screens,
    // and deletes itself. Do NOT call Get.back() or Get.delete here.
    await _ctrl.hangUp();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CallController>(
      id: 'call_controls',
      builder: (ctrl) {
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: AppColors.primaryButtonGradient,
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  const Positioned(
                      top: 10, left: 16, child: CustomCallBack()),

                  // ── Profile + name ───────────────────────────────────────
                  Positioned(
                    top: 100,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        const CstomCallProfile(),
                        const SizedBox(height: 12),
                        Text(
                          ctrl.currentPeerJid ?? '',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontFamily: 'Cairo',
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          ctrl.remoteRenderer.srcObject != null
                              ? 'متصل'
                              : 'جاري الاتصال...',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontFamily: 'Cairo',
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Controls ─────────────────────────────────────────────
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 50,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Speaker
                        _Btn(
                          icon: ctrl.isSpeakerOn
                              ? Icons.volume_up
                              : Icons.volume_off,
                          isActive: ctrl.isSpeakerOn,
                          onTap: ctrl.toggleSpeaker,
                        ),

                        // Re-enable camera → navigate back to video view
                        _Btn(
                          icon: Icons.videocam_off,
                          onTap: () {
                            ctrl.toggleLocalVideo(); // re-enables the video track
                            Get.offNamed(VideoCallView.routeName);
                          },
                        ),

                        // Mute
                        _Btn(
                          icon: _isMuted ? Icons.mic_off : Icons.mic,
                          isActive: _isMuted,
                          onTap: () {
                            setState(() => _isMuted = !_isMuted);
                            ctrl.localStream
                                ?.getAudioTracks()
                                .forEach((t) => t.enabled = !_isMuted);
                          },
                        ),

                        // Hang up
                        _Btn(
                          icon: Icons.call_end,
                          color: Colors.red,
                          iconColor: Colors.white,
                          onTap: _hangUp,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Btn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;
  final Color? color;
  final Color? iconColor;

  const _Btn({
    required this.icon,
    required this.onTap,
    this.isActive = false,
    this.color,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color ??
                (isActive ? Colors.white : Colors.black.withOpacity(0.15)),
            shape: BoxShape.circle,
            border: Border.all(
                color: Colors.white.withOpacity(0.5), width: 1),
          ),
          child: Icon(
            icon,
            size: 28,
            color: iconColor ??
                (isActive
                    ? AppColors.secondaryButton(context)
                    : Colors.white),
          ),
        ),
      );
}