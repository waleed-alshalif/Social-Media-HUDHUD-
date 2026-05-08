// lib/controllers/incoming_call_controller.dart

import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:hudhud/controllers/call_controller.dart';
import 'package:hudhud/controllers/chat_controller.dart';
import 'package:hudhud/features/call/presentation/views/video_call_view.dart';
import 'package:hudhud/features/call/presentation/views/voice_call_view.dart';

class IncomingCallController extends GetxController {
  // ── Observable state ───────────────────────────────────────────────────────
  final isRinging = false.obs;
  final callerJid = ''.obs;
  final isVideoCall = false.obs;

  // ── Signal queue ───────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _pendingSignals = [];

  // ── Ringtone ───────────────────────────────────────────────────────────────
  final AudioPlayer _audioPlayer = AudioPlayer();
  // Replace with AssetSource('sounds/ringtone.mp3') if you add a local file
  static const String _ringtoneUrl =
      'https://www.soundjay.com/phone/sounds/telephone-ring-01a.mp3';

  // ── Public API ─────────────────────────────────────────────────────────────

  void onIncomingCall({
    required String fromJid,
    required bool isVideo,
    required Map<String, dynamic> firstSignal,
  }) {
    if (isRinging.value) {
      print('📵 Already ringing — ignoring call from $fromJid');
      return;
    }
    callerJid.value = fromJid;
    isVideoCall.value = isVideo;
    _pendingSignals
      ..clear()
      ..add(firstSignal);
    isRinging.value = true;
    update(); // notify GetBuilder
    _startRingtone();
    print('🔔 Ringing: ${isVideo ? "video" : "voice"} from $fromJid');
  }

  void queueSignal(Map<String, dynamic> signal) {
    if (!isRinging.value) return;
    _pendingSignals.add(signal);
    print('📥 Queued: ${signal['type']}');
  }

  Future<void> acceptCall() async {
    if (!isRinging.value) return;
    isRinging.value = false;
    update();
    await _stopRingtone();

    final jid = callerJid.value;
    final video = isVideoCall.value;

    // 1. Register CallController before opening the view
    if (!Get.isRegistered<CallController>()) {
      Get.put(CallController(), permanent: true);
    }
    final callCtrl = Get.find<CallController>();

    // 2. Open media now so tracks exist before processing the offer
    await callCtrl.openUserMedia(isVideo: video);

    // 3. REPLACE RingingScreen with the call screen using Get.offNamed.
    //    Get.toNamed would STACK VideoCallView ON TOP of RingingScreen, making
    //    the stack: Home → RingingScreen → VideoCallView.
    //    Get.offNamed REPLACES RingingScreen, making the stack: Home → VideoCallView.
    //    This means Get.back() or Get.until in hangUp goes straight to Home.
    if (video) {
      Get.offNamed(VideoCallView.routeName);
    } else {
      Get.offNamed(VoiceCallView.routeName);
    }

    // 4. Wait for view initState AND renderer initialization
    // 200ms is too short on slow devices — use 600ms to be safe
    await Future.delayed(const Duration(milliseconds: 600));

    // 5. Replay queued signals (offer first, then ICE candidates)
    final signals = List<Map<String, dynamic>>.from(_pendingSignals);
    _pendingSignals.clear();
    print('▶️ Replaying ${signals.length} signal(s)');
    for (final signal in signals) {
      await callCtrl.handleIncomingSignal(jid, signal);
    }
  }

  Future<void> declineCall() async {
    if (!isRinging.value) return;
    final jid = callerJid.value; // capture before clearing
    isRinging.value = false;
    callerJid.value = '';
    isVideoCall.value = false;
    update();
    await _stopRingtone();
    // FIX: only send bye if we have a valid JID (not called from caller-cancelled path)
    if (jid.isNotEmpty) {
      _sendByeDirect(jid);
      print('📵 Declined — bye sent to $jid');
    }
    _pendingSignals.clear();
  }

  /// Called when the CALLER cancels before callee answers.
  /// Stops ringing without sending bye back (caller already sent it).
  void cancelRinging() {
    if (!isRinging.value) return;
    isRinging.value = false;
    callerJid.value = '';
    isVideoCall.value = false;
    update();
    _stopRingtone();
    _pendingSignals.clear();
    print('📵 Caller cancelled — ringing stopped');
  }

  void forwardSignalToActiveCall(String fromJid, Map<String, dynamic> signal) {
    if (Get.isRegistered<CallController>()) {
      Get.find<CallController>().handleIncomingSignal(fromJid, signal);
    } else {
      print('⚠️ No CallController for signal: ${signal['type']}');
    }
  }

  // ── Private ────────────────────────────────────────────────────────────────

  Future<void> _startRingtone() async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(UrlSource(_ringtoneUrl));
    } catch (e) {
      print('⚠️ Ringtone error: $e');
    }
  }

  Future<void> _stopRingtone() async {
    try {
      await _audioPlayer.stop();
    } catch (_) {}
  }

  void _sendByeDirect(String toJid) {
    if (!Get.isRegistered<ChatController>()) return;
    final payload = jsonEncode({
      'signal_type': 'webrtc',
      'type': 'bye',
      'data': {},
    });
    Get.find<ChatController>().sendSignalingMessage(toJid, payload);
  }

  @override
  void onClose() {
    _stopRingtone();
    _audioPlayer.dispose();
    super.onClose();
  }
}