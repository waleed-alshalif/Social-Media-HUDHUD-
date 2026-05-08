import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'chat_send_button.dart';
import 'chat_emoji_picker.dart';
import 'chat_attachment_sheet.dart';
import 'audio_waveform_widget.dart'; // ✅ تأكد من وجود ملف الموجات

enum RecordingState { Unset, Recording, Paused }

class InputMessageChatView extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final Function(String type, dynamic content) onAttachmentSent;

  const InputMessageChatView({
    required this.controller,
    required this.onSend,
    required this.onAttachmentSent,
    super.key,
  });

  @override
  State<InputMessageChatView> createState() => _InputMessageChatViewState();
}

class _InputMessageChatViewState extends State<InputMessageChatView>
    with SingleTickerProviderStateMixin {
  bool _hasText = false;
  bool _showEmojiPicker = false;
  bool _showAttachmentSheet = false;
  final FocusNode _focusNode = FocusNode();

  // حالة التسجيل
  RecordingState _recordingState = RecordingState.Unset;
  String? _recordedFilePath;

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  Duration _recordDuration = Duration.zero;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();

  // هل يتم تشغيل المعاينة الصوتية الآن؟
  bool _isPreviewPlaying = false;
  // متغير للتأكد من إنهاء التسجيل قبل المعاينة
  bool _isRecordingFinished = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_checkText);

    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        setState(() {
          _showEmojiPicker = false;
          _showAttachmentSheet = false;
        });
      }
    });

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPreviewPlaying = state == PlayerState.playing;
        });
      }
    });

    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) setState(() => _isPreviewPlaying = false);
    });
  }

  void _checkText() {
    final hasText = widget.controller.text.trim().isNotEmpty;
    if (mounted && _hasText != hasText) {
      setState(() => _hasText = hasText);
    }
  }

  // --- منطق التسجيل ---

  Future<void> _startRecording() async {
    _focusNode.unfocus();
    setState(() {
      _showEmojiPicker = false;
      _showAttachmentSheet = false;
      _recordingState = RecordingState.Recording;
      _recordDuration = Duration.zero;
      _recordedFilePath = null;
      _isPreviewPlaying = false;
      _isRecordingFinished = false;
    });

    try {
      if (await _recorder.hasPermission()) {
        final dir = await getTemporaryDirectory();
        final filePath =
            '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
        // ✅ إعدادات التسجيل: AAC Low Complexity (جودة جيدة وحجم صغير)
        const config = RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000, // 128kbps ممتاز للصوت
          sampleRate: 44100,
        );

        await _recorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: filePath,
        );

        setState(() => _recordedFilePath = filePath);

        _stopwatch.reset();
        _stopwatch.start();
        _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
          if (mounted) setState(() => _recordDuration = _stopwatch.elapsed);
        });
      }
    } catch (e) {
      debugPrint("Error starting recording: $e");
      _cancelRecording();
    }
  }

  Future<void> _pauseRecording() async {
    await _recorder.pause();
    _stopwatch.stop();
    _timer?.cancel();
    setState(() => _recordingState = RecordingState.Paused);
  }

  Future<void> _resumeRecording() async {
    if (_isPreviewPlaying) {
      await _audioPlayer.stop();
    }

    // إذا تم إنهاء التسجيل للمراجعة، لا يمكن الاستئناف
    if (_isRecordingFinished) return;

    await _recorder.resume();
    _stopwatch.start();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (mounted) setState(() => _recordDuration = _stopwatch.elapsed);
    });
    setState(() => _recordingState = RecordingState.Recording);
  }

  Future<void> _stopAndSend() async {
    // 1. إيقاف العدادات والمشغلات
    _stopwatch.stop();
    _timer?.cancel();
    await _audioPlayer.stop();

    // 2. إيقاف المسجل لضمان حفظ الملف
    if (!_isRecordingFinished) {
      await _recorder.stop();
    }

    // 3. الحصول على المسار النهائي من المتغير الموجود في الـ State
    final finalPath = _recordedFilePath;
    print(
      "🔔 InputView: Recording finished. Path: $finalPath, Duration: ${_recordDuration.inMilliseconds}",
    );

    // 4. التحقق من أن الملف موجود وأن مدته مسموعة (أكثر من نصف ثانية)
    if (finalPath != null && _recordDuration.inMilliseconds > 500) {
      // ✅ هنا نرسل البيانات الصحيحة
      widget.onAttachmentSent('voice', {
        'path': finalPath, // استخدمنا finalPath بدلاً من filePath غير المعرفة
        'duration': _formatDuration(_recordDuration), // إرسال المدة
        'isViewOnce': false,
      });
    } else {
      print("❌ InputView: File is null or too short");
    }

    // 5. إعادة تعيين الواجهة
    _resetState();
  }

  Future<void> _cancelRecording() async {
    _stopwatch.stop();
    _timer?.cancel();
    await _recorder.stop();
    await _audioPlayer.stop();

    if (_recordedFilePath != null) {
      File(_recordedFilePath!).delete().ignore();
    }
    _resetState();
  }

  // ✅ منطق تشغيل المعاينة المصحح
  Future<void> _togglePreview() async {
    try {
      if (_isPreviewPlaying) {
        await _audioPlayer.pause();
      } else {
        // إذا كنا متوقفين مؤقتاً، يجب إنهاء التسجيل (Stop) لتحرير الملف قبل تشغيله
        if (_recordingState == RecordingState.Paused && !_isRecordingFinished) {
          await _recorder.stop();
          setState(() => _isRecordingFinished = true);
        }

        if (_recordedFilePath != null) {
          await _audioPlayer.play(DeviceFileSource(_recordedFilePath!));
        }
      }
    } catch (e) {
      debugPrint("Error playing preview: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خطأ في تشغيل المعاينة'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  void _resetState() {
    _stopwatch.stop();
    _stopwatch.reset();
    _timer?.cancel();
    _audioPlayer.stop();

    if (mounted) {
      setState(() {
        _recordingState = RecordingState.Unset;
        _recordDuration = Duration.zero;
        _recordedFilePath = null;
        _isPreviewPlaying = false;
        _isRecordingFinished = false;
      });
    }
  }

  // --- دوال القوائم ---
  void _toggleEmojiPicker() {
    if (_showEmojiPicker) {
      _focusNode.requestFocus();
      setState(() => _showEmojiPicker = false);
    } else {
      _focusNode.unfocus();
      setState(() {
        _showEmojiPicker = true;
        _showAttachmentSheet = false;
      });
    }
  }

  void _toggleAttachmentSheet() {
    if (_showAttachmentSheet) {
      _focusNode.requestFocus();
      setState(() => _showAttachmentSheet = false);
    } else {
      _focusNode.unfocus();
      setState(() {
        _showAttachmentSheet = true;
        _showEmojiPicker = false;
      });
    }
  }

  Future<void> _openCamera() async {
    setState(() {
      _showEmojiPicker = false;
      _showAttachmentSheet = false;
    });
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? photo = await picker.pickImage(source: ImageSource.camera);
      // ✅✅✅ الحماية من الإكسيبشن: هل الويجت ما زال موجوداً؟
      if (!mounted) return;
      if (photo != null) {
        widget.onAttachmentSent('image', photo.path);
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop:
          !_showEmojiPicker &&
          !_showAttachmentSheet &&
          _recordingState == RecordingState.Unset,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (_recordingState != RecordingState.Unset) {
          _cancelRecording();
        } else {
          setState(() {
            _showEmojiPicker = false;
            _showAttachmentSheet = false;
          });
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: SafeArea(
              bottom: !_showEmojiPicker && !_showAttachmentSheet,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: _recordingState == RecordingState.Unset
                    ? _buildTextInputRow(context)
                    : _buildRecordingRow(context),
              ),
            ),
          ),

          if (_showEmojiPicker) ChatEmojiPicker(controller: widget.controller),
          if (_showAttachmentSheet)
            ChatAttachmentSheet(
              onAttachmentSelected: (type, content) {
                // 1. نخفي القائمة يدوياً
                setState(() {
                  _showAttachmentSheet = false;
                });
                // 2. نرسل البيانات
                widget.onAttachmentSent(type, content);
              },
            ),
        ],
      ),
    );
  }

  // 1. واجهة الكتابة (يمين: إرسال، يسار: إيموجي)
  Widget _buildTextInputRow(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // زر الإرسال / الميكروفون (يمين)
        ChatSendButton(
          icon: _hasText ? Icons.send_rounded : Icons.mic_rounded,
          backgroundColor: AppColors.primaryButton,
          onTap: _hasText ? widget.onSend : _startRecording,
        ),

        const SizedBox(width: 8),

        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1C1C1E)
                  : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // الكاميرا والمرفقات (يمين داخل الحقل)
                // AnimatedSize(
                //   duration: const Duration(milliseconds: 200),
                //   child: SizedBox(
                //     width: !_hasText ? 40 : 0,
                //     child: !_hasText
                //         ? IconButton(
                //             icon: Icon(
                //               Icons.camera_alt_outlined,
                //               color: Colors.grey[500],
                //               size: 24,
                //             ),
                //             onPressed: _openCamera,
                //           )
                //         : null,
                //   ),
                // ),
                IconButton(
                  icon: Icon(
                    Icons.attach_file,
                    color: Colors.grey[500],
                    size: 24,
                  ),
                  onPressed: _toggleAttachmentSheet,
                ),

                // حقل النص (وسط)
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    minLines: 1,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText: 'مراسلة...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                      isDense: true,
                    ),
                    onTap: () {
                      if (_showEmojiPicker || _showAttachmentSheet) {
                        setState(() {
                          _showEmojiPicker = false;
                          _showAttachmentSheet = false;
                        });
                      }
                    },
                  ),
                ),

                // الإيموجي (يسار)
                IconButton(
                  icon: Icon(
                    Icons.emoji_emotions_outlined,
                    color: Colors.grey[500],
                    size: 24,
                  ),
                  onPressed: _toggleEmojiPicker,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // 2. واجهة التسجيل (يمين: إرسال، يسار: حذف)
  Widget _buildRecordingRow(BuildContext context) {
    return Row(
      children: [
        // زر الإرسال (يمين)
        ChatSendButton(
          icon: Icons.send_rounded,
          backgroundColor: AppColors.primaryButton,
          isRecording: true,
          onTap: _stopAndSend,
        ),

        const SizedBox(width: 8),

        // منطقة الموجات (وسط)
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1C1C1E)
                  : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                // زر التحكم
                GestureDetector(
                  onTap: () {
                    if (_recordingState == RecordingState.Recording) {
                      _pauseRecording();
                    } else {
                      _togglePreview();
                    }
                  },
                  child: Icon(
                    _recordingState == RecordingState.Recording
                        ? Icons.pause_circle_filled
                        : (_isPreviewPlaying
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_fill),
                    color: Colors.red,
                    size: 32,
                  ),
                ),

                const SizedBox(width: 12),

                // الموجات والوقت
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AudioWaveformWidget(
                        isAnimating:
                            _recordingState == RecordingState.Recording ||
                            _isPreviewPlaying,
                        color: Colors.redAccent,
                        height: 20,
                        barCount: 30,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDuration(_recordDuration),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                // زر الاستئناف (فقط إذا لم ننتهِ من التسجيل)
                if (_recordingState == RecordingState.Paused &&
                    !_isRecordingFinished)
                  IconButton(
                    icon: const Icon(Icons.mic, color: Colors.red),
                    onPressed: _resumeRecording,
                    tooltip: 'استئناف التسجيل',
                  ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 8),

        // زر الحذف (يسار)
        GestureDetector(
          onTap: _cancelRecording,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.delete_outline,
              color: Colors.red,
              size: 26,
            ),
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  void dispose() {
    widget.controller.removeListener(_checkText);
    _focusNode.dispose();
    _recorder.dispose();
    _audioPlayer.dispose();
    _stopwatch.stop();
    _timer?.cancel();
    super.dispose();
  }
}
