// lib/controllers/voice_playback_controller.dart

import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hudhud/domain/entities/message.dart';
import 'package:hudhud/controllers/chat_controller.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:dio/io.dart';
import 'package:path/path.dart' as p;

class VoicePlaybackController extends GetxController {
  final AudioPlayer _audioPlayer = AudioPlayer();

  // مشغل صوتي منفصل للتنبيهات (Blip sound)
  final AudioPlayer _notificationPlayer = AudioPlayer();

  // الحالة الحالية
  final RxString currentPlayingId = ''.obs; // معرف الرسالة التي تعمل حالياً
  final RxBool isPlaying = false.obs;
  final Rx<Duration> currentPosition = Duration.zero.obs;
  final Rx<Duration> totalDuration = Duration.zero.obs;

  final Dio _dio = Dio();

  // نحتاج الوصول لرسائل الدردشة لمعرفة "التالي"
  // يمكننا حقن ChatController أو تمرير القائمة عند التشغيل
  late ChatController _chatController;

  @override
  void onInit() {
    super.onInit();
    _chatController = Get.find<ChatController>();

    // الاستماع لحالة المشغل
    _audioPlayer.onPlayerStateChanged.listen((state) {
      isPlaying.value = state == PlayerState.playing;
    });

    _audioPlayer.onPositionChanged.listen((pos) {
      currentPosition.value = pos;
    });

    _audioPlayer.onDurationChanged.listen((dur) {
      totalDuration.value = dur;
    });

    // عند انتهاء الصوت، ننتقل للتالي
    _audioPlayer.onPlayerComplete.listen((_) {
      _playNextMessage();
    });
  }

  void _setupDio() {
    (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      client.badCertificateCallback = (_, __, ___) => true;
      return client;
    };
  }

  /// Call this instead of audioPlayer.setUrl(url)
  Future<String> _downloadAndCacheAudio(String url) async {
    _setupDio();
    final cacheDir = await getApplicationDocumentsDirectory();
    // Use filename from URL as cache key
    final filename = Uri.parse(url).pathSegments.last;
    final localFile = File(p.join(cacheDir.path, 'audio_cache', filename));

    if (await localFile.exists()) {
      debugPrint('🎵 Using cached audio: ${localFile.path}');
      return localFile.path;
    }

    await localFile.parent.create(recursive: true);
    await _dio.download(url, localFile.path);
    debugPrint('🎵 Audio downloaded to: ${localFile.path}');
    return localFile.path;
  }

  // تشغيل رسالة معينة
  // تشغيل رسالة معينة (نسخة محسنة)
  // Future<void> playAudio(MessageEntity message) async {
  //   try {
  //     // 1. التحكم في الإيقاف/الاستئناف
  //     if (currentPlayingId.value == message.id) {
  //       if (isPlaying.value) {
  //         await pauseAudio();
  //       } else {
  //         await _audioPlayer.resume();
  //       }
  //       return;
  //     }

  //     // 2. إيقاف السابق وتشغيل الجديد
  //     await _audioPlayer.stop();
  //     currentPlayingId.value = message.id;
  //     currentPosition.value = Duration.zero; // تصفير العداد فوراً

  //     // 3. استخراج الرابط
  //     final content = message.content;
  //     String url = '';

  //     if (content is VoiceContent) {
  //       url = content.url;
  //     } else if (content is FileContent) {
  //       // في حال تم حفظه كملف
  //       url = content.url;
  //     }

  //     if (url.isNotEmpty) {
  //       Source source;

  //       // التحقق هل هو رابط إنترنت أم مسار محلي
  //       if (url.startsWith('http')) {
  //         // تحسين: يمكنك هنا استخدام flutter_cache_manager للتحقق من وجود الملف
  //         // لكن للآن سنستخدم الرابط المباشر
  //         source = UrlSource(url);
  //       } else {
  //         // مسار محلي (ملف تم تسجيله للتو ولم يرفع، أو تم تحميله)
  //         source = DeviceFileSource(url);
  //       }

  //       // تشغيل
  //       await _audioPlayer.play(source);
  //     }
  //   } catch (e) {
  //     print("❌ Error playing audio: $e");
  //     // إعادة تعيين الحالة عند الخطأ
  //     _stopReset();
  //     Get.snackbar("خطأ", "لا يمكن تشغيل الملف الصوتي");
  //   }
  // }

  // تشغيل رسالة معينة (نسخة محسنة)
  Future<void> playAudio(MessageEntity message) async {
    try {
      // 1. التحكم في الإيقاف/الاستئناف
      if (currentPlayingId.value == message.id) {
        if (isPlaying.value) {
          await pauseAudio();
        } else {
          await _audioPlayer.resume();
        }
        return;
      }

      // 2. إيقاف السابق وتشغيل الجديد
      await _audioPlayer.stop();
      currentPlayingId.value = message.id;
      currentPosition.value = Duration.zero; // تصفير العداد فوراً

      // 3. استخراج الرابط
      final content = message.content;
      String url = '';

      if (content is VoiceContent) {
        url = content.url;
      } else if (content is FileContent) {
        url = content.url;
      }

      if (url.isNotEmpty) {
        Source source;

        // التحقق هل هو رابط إنترنت أم مسار محلي
        if (url.startsWith('http')) {
          // ✅ FIX: Use your Dio downloader to bypass SSL and cache locally
          String localPath = await _downloadAndCacheAudio(url);
          source = DeviceFileSource(localPath);
        } else {
          // مسار محلي
          source = DeviceFileSource(url);
        }

        // تشغيل
        await _audioPlayer.play(source);
      }
    } catch (e) {
      print("❌ Error playing audio: $e");
      // إعادة تعيين الحالة عند الخطأ
      _stopReset();
      Get.snackbar("خطأ", "لا يمكن تشغيل الملف الصوتي");
    }
  }

  Future<void> pauseAudio() async {
    await _audioPlayer.pause();
  }

  Future<void> seekAudio(Duration position) async {
    await _audioPlayer.seek(position);
  }

  // المنطق الذكي: تشغيل الرسالة التالية
  void _playNextMessage() async {
    // 1. الحصول على القائمة الحالية من ChatController
    // نحتاج معرفة في أي دردشة نحن حالياً.
    // الحل الأبسط: ChatController يحتوي على currentChatMessages

    // سنبحث في كل القوائم (أو نمرر chatId عند البدء).
    // هنا سنفترض أننا نبحث في القائمة النشطة حالياً.

    final currentChatId = _chatController.chatMessages.keys.firstWhere(
      (k) => _chatController.chatMessages[k]!.any(
        (m) => m.id == currentPlayingId.value,
      ),
      orElse: () => '',
    );

    if (currentChatId.isEmpty) {
      _stopReset();
      return;
    }

    final messages = _chatController.chatMessages[currentChatId]!;
    // ترتيب الرسائل: نفترض أنها مرتبة زمنياً (0 هو الأقدم)
    // علينا العثور على الرسالة الحالية
    final currentIndex = messages.indexWhere(
      (m) => m.id == currentPlayingId.value,
    );

    // إذا كانت هذه آخر رسالة، توقف
    if (currentIndex == -1 || currentIndex == messages.length - 1) {
      _stopReset();
      return;
    }

    // الرسالة التالية (في الاندكس +1)
    final nextMessage = messages[currentIndex + 1];

    // ✅ شرط تيليجرام: هل الرسالة التالية صوتية؟
    if (nextMessage.type == 'voice') {
      // ✅ شرط تيليجرام: هل يفصل بينهما رسالة نصية؟
      // (بما أننا أخذنا index + 1 مباشرة، فهما متتاليتان في القائمة.
      // إذا كان ترتيب القائمة يحتوي على كل أنواع الرسائل، فهذا الشرط يتحقق تلقائياً.
      // إذا كانت الرسالة التالية صوتية، فهي متتالية. إذا كانت نصية، سيفشل الشرط وتتوقف السلسلة).

      // تشغيل صوت التنبيه الخفيف (Blip)
      await _playNotificationSound();

      // تشغيل الرسالة التالية
      playAudio(nextMessage);
    } else {
      // توقف السلسلة
      _stopReset();
    }
  }

  Future<void> _playNotificationSound() async {
    // يفضل وضع ملف صوتي قصير في الأصول: assets/sounds/tone.mp3
    // حالياً سنستخدم وضع الصمت أو أي صوت متاح، لكن يفضل إضافة ملف
    try {
      // await _notificationPlayer.play(AssetSource('sounds/message_tone.mp3'));
      // بما أننا لا نملك الملف الآن، سنكتفي بطباعة أو اهتزاز بسيط
      // HapticFeedback.lightImpact();
    } catch (e) {
      print("Error playing tone: $e");
    }
  }

  void _stopReset() {
    currentPlayingId.value = '';
    isPlaying.value = false;
    currentPosition.value = Duration.zero;
    totalDuration.value = Duration.zero;
  }

  @override
  void onClose() {
    _audioPlayer.dispose();
    _notificationPlayer.dispose();
    super.onClose();
  }
}
