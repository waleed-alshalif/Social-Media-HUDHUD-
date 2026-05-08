// lib/features/chat/presentation/view/widgets/voice_message_bubble.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hudhud/controllers/voice_playback_controller.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/domain/entities/message.dart';
import 'audio_waveform_widget.dart'; // ✅ استيراد ويدجت الموجات الصوتية

class VoiceMessageBubble extends StatelessWidget {
  final MessageEntity message;
  final String audioUrl;
  final String durationStr;
  final bool isSender;
  final bool isViewOnce;

  const VoiceMessageBubble({
    super.key,
    required this.message,
    required this.audioUrl,
    required this.durationStr,
    required this.isSender,
    this.isViewOnce = false,
  });

  // دالة مساعدة لتحويل النص (00:30) إلى Duration
  Duration _parseDuration(String s) {
    try {
      final parts = s.split(':');
      if (parts.length == 2) {
        return Duration(
          minutes: int.parse(parts[0]),
          seconds: int.parse(parts[1]),
        );
      }
      return Duration.zero;
    } catch (_) {
      return Duration.zero;
    }
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    // الحصول على الكنترولر (أو حقنه إذا لم يكن موجوداً)
    final VoicePlaybackController playbackController =
        Get.isRegistered<VoicePlaybackController>()
        ? Get.find<VoicePlaybackController>()
        : Get.put(VoicePlaybackController());

    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // إعداد الألوان
    final Color bubbleColor = isSender
        ? AppColors.primaryButton
        : AppColors.chatButtonresive(context);

    final Color contentColor = isSender
        ? Colors.white
        : AppColors.primaryButton;

    // لون الموجات: شفاف قليلاً ليتناسب مع الخلفية
    final Color waveColor = isSender
        ? Colors.white.withOpacity(0.8)
        : AppColors.primaryButton.withOpacity(0.8);

    final Color textColor = isSender
        ? Colors.white.withOpacity(0.9)
        : (isDark ? Colors.grey[400]! : Colors.grey[600]!);

    // المدة الأصلية من نص الرسالة
    final Duration staticTotalDuration = _parseDuration(durationStr);

    return Container(
      width: 270,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: isSender ? const Radius.circular(18) : Radius.zero,
          bottomRight: isSender ? Radius.zero : const Radius.circular(18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Obx(() {
        // التحقق من حالة التشغيل لهذه الرسالة تحديداً
        final bool isMePlaying =
            playbackController.currentPlayingId.value == message.id;
        final bool isPaused =
            isMePlaying && !playbackController.isPlaying.value;

        // القيم الديناميكية
        final Duration currentPos = isMePlaying
            ? playbackController.currentPosition.value
            : Duration.zero;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. زر التشغيل/الإيقاف
            GestureDetector(
              onTap: () => playbackController.playAudio(message),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: contentColor.withOpacity(isSender ? 0.2 : 0.1),
                ),
                child: Icon(
                  (isMePlaying && !isPaused)
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  color: contentColor,
                  size: 28,
                ),
              ),
            ),

            const SizedBox(width: 12),

            // 2. منطقة الموجات والوقت
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ✅ الموجات الصوتية
                  SizedBox(
                    height: 24, // ارتفاع الموجات
                    child: AudioWaveformWidget(
                      // تتحرك فقط إذا كانت الرسالة تعمل وليست متوقفة مؤقتاً
                      isAnimating: isMePlaying && !isPaused,
                      color: waveColor,
                      barCount: 30, // عدد الأعمدة
                      // width: double.infinity,
                      height: 24,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // الوقت والحالة
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // عرض الوقت المنقضي إذا كانت تعمل، أو المدة الكلية إذا كانت متوقفة
                      Text(
                        isMePlaying
                            ? _formatDuration(currentPos)
                            // : _formatDuration(staticTotalDuration),
                            : durationStr,
                        style: TextStyle(
                          fontSize: 11,
                          color: textColor,
                          fontWeight: FontWeight.w500,
                          fontFeatures: const [
                            FontFeature.tabularFigures(),
                          ], // لثبات الأرقام
                        ),
                      ),

                      // أيقونة المشاهدة لمرة واحدة (إذا وجدت)
                      if (isViewOnce)
                        Icon(Icons.timer_outlined, size: 12, color: textColor),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
