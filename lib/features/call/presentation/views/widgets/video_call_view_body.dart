// // lib/features/call/presentation/views/widgets/video_call_view_body.dart
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter_webrtc/flutter_webrtc.dart' as webrtc;
// import 'package:get/get.dart';
// import 'package:hudhud/controllers/call_controller.dart';
// import 'package:hudhud/core/utils/app_colors.dart';
// import 'custom_call_back.dart';
// import '../voice_call_view.dart';

// class VideoCallViewBody extends StatefulWidget {
//   const VideoCallViewBody({super.key});

//   @override
//   State<VideoCallViewBody> createState() => _VideoCallViewBodyState();
// }

// class _VideoCallViewBodyState extends State<VideoCallViewBody> {
//   // استخدام put لضمان الإنشاء
//   final CallController callController = Get.put(CallController());

//   bool isMuted = false;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//        // تشغيل الكاميرا إذا لم تكن تعمل
//        if (callController.localStream == null) {
//          callController.openUserMedia(isVideo: true);
//        }
//       //  callController.onUiReady();
//        // مراقب لتحديث الشاشة
//        callController.remoteRenderer.onResize = () {
//          if (mounted) setState(() {});
//        };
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
//       id: 'video_view',
//       builder: (controller) {
//         bool hasRemoteVideo = controller.remoteRenderer.srcObject != null &&
//             controller.remoteRenderer.srcObject!.getVideoTracks().isNotEmpty;

//         return Scaffold(
//           // ✅ استخدام التدرج اللوني كخلفية (يظهر خلف الفيديو إذا كان شفافاً أو في التحميل)
//           backgroundColor: Colors.black, // الفيديو يحتاج خلفية سوداء
//           body: Stack(
//             children: [
//               // 1. الفيديو البعيد
//               Positioned.fill(
//                 child: hasRemoteVideo
//                     ? webrtc.RTCVideoView(
//                         controller.remoteRenderer,
//                         key: const ValueKey('remote_view'),
//                         objectFit: webrtc.RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
//                         mirror: false,
//                       )
//                     : Container(
//                         // خلفية متدرجة أثناء الانتظار
//                         decoration: const BoxDecoration(
//                           gradient: AppColors.primaryButtonGradient,
//                         ),
//                         child: const Center(
//                           child: Column(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               CircularProgressIndicator(color: Colors.white),
//                               SizedBox(height: 15),
//                               Text(
//                                 "جاري الاتصال...",
//                                 style: TextStyle(
//                                   color: Colors.white,
//                                   fontFamily: 'Cairo',
//                                   fontSize: 16
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//               ),

//               const Positioned(top: 40, left: 16, child: CustomCallBack()),

//               // 2. الفيديو المحلي
//               if (controller.localStream != null)
//                 Positioned(
//                   bottom: 140, // فوق الأزرار
//                   right: 16,
//                   child: GestureDetector(
//                     onTap: () => controller.switchCamera(),
//                     child: Container(
//                       width: 110,
//                       height: 160,
//                       decoration: BoxDecoration(
//                         color: Colors.black,
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(color: Colors.white54, width: 2),
//                         boxShadow: [
//                           BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10)
//                         ],
//                       ),
//                       child: ClipRRect(
//                         borderRadius: BorderRadius.circular(10),
//                         child: webrtc.RTCVideoView(
//                           controller.localRenderer,
//                           key: const ValueKey('local_view'),
//                           mirror: true,
//                           objectFit: webrtc.RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),

//               // 3. أزرار التحكم (الترتيب المطلوب)
//               Positioned(
//                 left: 20,
//                 right: 20,
//                 bottom: 40,
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     // 🔄 1. زر قلب الكاميرا
//                     _buildCircleButton(
//                       icon: Icons.cameraswitch,
//                       onTap: () => controller.switchCamera(),
//                     ),

//                     // 📞 2. زر التحويل لصوت
//                     _buildCircleButton(
//                       icon: Icons.mic_none,
//                       isActive: false,
//                       onTap: () {
//                         Get.off(() => const VoiceCallView());
//                         controller.openUserMedia(isVideo: false);
//                       },
//                     ),

//                     // 🎤 3. زر الكتم
//                     _buildCircleButton(
//                       icon: isMuted ? Icons.mic_off : Icons.mic,
//                       isActive: isMuted,
//                       onTap: () {
//                         setState(() => isMuted = !isMuted);
//                         if (controller.localStream != null) {
//                           var tracks = controller.localStream!.getAudioTracks();
//                           if (tracks.isNotEmpty) tracks[0].enabled = !isMuted;
//                         }
//                       },
//                     ),

//                     // 🔴 4. زر إنهاء المكالمة
//                     _buildCircleButton(
//                       icon: Icons.call_end,
//                       color: Colors.red,
//                       iconColor: Colors.white,
//                       onTap: () {
//                         controller.hangUp();
//                         Get.back();
//                       },
//                     ),
//                   ],
//                 ),
//               )
//             ],
//           ),
//         );
//       },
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
//           color: color ?? (isActive ? Colors.white : Colors.white.withOpacity(0.2)),
//           shape: BoxShape.circle,
//           border: Border.all(color: Colors.white.withOpacity(0.5)),
//         ),
//         child: Icon(
//           icon,
//           size: 30,
//           color: iconColor ?? (isActive ? Colors.black : Colors.white),
//         ),
//       ),
//     );
//   }
// }

// lib/features/call/presentation/views/widgets/video_call_view_body.dart

import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as webrtc;
import 'package:get/get.dart';
import 'package:hudhud/controllers/call_controller.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'custom_call_back.dart';

class VideoCallViewBody extends StatefulWidget {
  const VideoCallViewBody({super.key});

  @override
  State<VideoCallViewBody> createState() => _VideoCallViewBodyState();
}

class _VideoCallViewBodyState extends State<VideoCallViewBody> {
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
        _ctrl.openUserMedia(isVideo: true);
      } else if (_ctrl.localRenderer.srcObject == null) {
        _ctrl.localRenderer.srcObject = _ctrl.localStream;
        _ctrl.update(['video_view']);
      }
      _ctrl.remoteRenderer.onResize = () {
        if (mounted) setState(() {});
      };
    });
  }

  @override
  void dispose() {
    // Never call hangUp() here — user may be switching to voice view
    super.dispose();
  }

  Future<void> _hangUp() async {
    // hangUp() sends bye, closes media, pops ALL call/ringing screens,
    // and deletes itself. Do NOT call Get.back() or Get.delete here.
    await _ctrl.hangUp();
  }

  @override
  Widget build(BuildContext context) {
    // Use GetBuilder only — NO Obx anywhere in this tree.
    // Mixing Obx inside GetBuilder causes "improper use of GetX" errors.
    // All reactive data comes from GetBuilder's rebuild via update().
    return GetBuilder<CallController>(
      id: 'video_view',
      builder: (ctrl) {
        // isConnected: remote stream arrived (answered)
        final isConnected = ctrl.remoteRenderer.srcObject != null;
        // remoteVideoEnabled: set by onMute/onUnMute on the remote video track.
        // True  = remote camera is on  → show full-screen video
        // False = remote camera is off → show voice overlay
        final hasRemoteVideo = isConnected && ctrl.remoteVideoEnabled;

        final showLocalVideo =
            ctrl.localStream != null && ctrl.localVideoEnabled;

        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              // ── Remote video (full screen) ──────────────────────────────
              // IMPORTANT: RTCVideoView is ALWAYS in the widget tree.
              // Swapping it in/out (conditional render) destroys the platform
              // texture binding and causes a black screen. Instead we keep it
              // alive and overlay a loading screen on top when no stream yet.
              Positioned.fill(
                child: webrtc.RTCVideoView(
                  ctrl.remoteRenderer,
                  objectFit:
                      webrtc.RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                ),
              ),

              // ── State 1: Connecting — no stream yet ────────────────
              if (!isConnected)
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryButtonGradient,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(color: Colors.white),
                          const SizedBox(height: 14),
                          Text(
                            ctrl.currentPeerJid ?? 'جاري الاتصال...',
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'Cairo',
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // ── State 2: Connected but remote camera is off ─────────
              // Show voice-call style overlay (avatar + name) so the user
              // isn't staring at a black screen while audio is still live.
              if (isConnected && !hasRemoteVideo)
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryButtonGradient,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Avatar
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.15),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.5),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 56,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Name
                        Text(
                          ctrl.currentPeerJid ?? '',
                          style: const TextStyle(
                            color: Colors.white,
                            fontFamily: 'Cairo',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Status
                        Text(
                          'الكاميرا متوقفة',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontFamily: 'Cairo',
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const Positioned(top: 40, left: 16, child: CustomCallBack()),

              // ── Local PiP ───────────────────────────────────────────────
              if (showLocalVideo)
                Positioned(
                  bottom: 140,
                  right: 16,
                  child: GestureDetector(
                    onTap: ctrl.switchCamera,
                    child: Container(
                      width: 110,
                      height: 160,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white54, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: webrtc.RTCVideoView(
                          ctrl.localRenderer,
                          mirror: true,
                          objectFit: webrtc
                              .RTCVideoViewObjectFit
                              .RTCVideoViewObjectFitCover,
                        ),
                      ),
                    ),
                  ),
                ),

              // ── Controls ────────────────────────────────────────────────
              Positioned(
                left: 16,
                right: 16,
                bottom: 40,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Slot 1: Switch camera (video mode) OR Speaker (voice mode)
                    ctrl.localVideoEnabled
                        ? _Btn(
                            icon: Icons.cameraswitch,
                            onTap: ctrl.switchCamera,
                          )
                        : _Btn(
                            icon: ctrl.isSpeakerOn
                                ? Icons.volume_up
                                : Icons.volume_off,
                            isActive: ctrl.isSpeakerOn,
                            onTap: ctrl.toggleSpeaker,
                          ),

                    // Slot 2: Toggle video on/off
                    _Btn(
                      icon: ctrl.localVideoEnabled
                          ? Icons.videocam
                          : Icons.videocam_off,
                      isActive: !ctrl.localVideoEnabled,
                      onTap: () => ctrl.toggleLocalVideo(),
                    ),

                    // Slot 3: Mute mic
                    _Btn(
                      icon: _isMuted ? Icons.mic_off : Icons.mic,
                      isActive: _isMuted,
                      onTap: () {
                        setState(() => _isMuted = !_isMuted);
                        ctrl.localStream?.getAudioTracks().forEach(
                          (t) => t.enabled = !_isMuted,
                        );
                      },
                    ),

                    // Slot 4: Hang up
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
        );
      },
    );
  }
}

// ── Reusable button ─────────────────────────────────────────────────────────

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
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color:
              color ??
              (isActive ? Colors.white : Colors.white.withOpacity(0.2)),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.5)),
        ),
        child: Icon(
          icon,
          size: 26,
          color: iconColor ?? (isActive ? Colors.black : Colors.white),
        ),
      ),
    );
  }
}
