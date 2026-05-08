// // lib/controllers/call_controller.dart

// import 'dart:convert';
// import 'package:audioplayers/audioplayers.dart';
// import 'package:get/get.dart';
// import 'package:flutter_webrtc/flutter_webrtc.dart' as webrtc;
// import 'package:hudhud/controllers/chat_controller.dart';
// import 'package:permission_handler/permission_handler.dart';
// // import 'package:hudhud/core/server_config.dart';

// class CallController extends GetxController {
//   // ── Renderers ──────────────────────────────────────────────────────────────
//   final webrtc.RTCVideoRenderer localRenderer = webrtc.RTCVideoRenderer();
//   final webrtc.RTCVideoRenderer remoteRenderer = webrtc.RTCVideoRenderer();

//   // ── WebRTC state ───────────────────────────────────────────────────────────
//   webrtc.MediaStream? localStream;
//   webrtc.RTCPeerConnection? peerConnection;
//   String? currentPeerJid;

//   // ── Observable state ───────────────────────────────────────────────────────
//   bool isSpeakerOn = true;
//   bool isVideoCall = true;
//   final isLocalVideoEnabled = true.obs; // reactive for UI toggle
//   // Plain getter for use inside GetBuilder (avoids Obx scope errors)
//   bool get localVideoEnabled => isLocalVideoEnabled.value;

//   // True when remote peer's video track is actively sending frames.
//   bool remoteVideoEnabled = false;

//   // ── Private flags ──────────────────────────────────────────────────────────
//   bool _isRequestingPermissions = false;
//   bool _isSwitchingCamera = false;
//   bool _callActive = false;
//   bool get callActive => _callActive;

//   final List<webrtc.RTCIceCandidate> _queuedCandidates = [];
//   bool _isRemoteDescriptionSet = false;

//   // ── Ringtone (audioplayers v6) ─────────────────────────────────────────────
//   final AudioPlayer _ringtonePlayer = AudioPlayer();

//   Future<void> startRingtone() async {
//     try {
//       await _ringtonePlayer.setReleaseMode(ReleaseMode.loop);
//       await _ringtonePlayer.play(
//         UrlSource(
//           'https://actions.google.com/sounds/v1/alarms/phone_alerts_and_rings.ogg',
//         ),
//       );
//     } catch (e) {
//       print('⚠️ Ringtone play error: $e');
//     }
//   }

//   Future<void> stopRingtone() async {
//     try {
//       await _ringtonePlayer.stop();
//     } catch (e) {
//       print('⚠️ Ringtone stop error: $e');
//     }
//   }

//   // ── ICE servers ────────────────────────────────────────────────────────────
//   Map<String, dynamic> get _iceServers => {
//         'iceServers': [
//           {'urls': 'stun:stun.l.google.com:19302'},
//           {'urls': 'stun:stun1.l.google.com:19302'},
//           {
//             'urls': [
//               'turn:openrelay.metered.ca:80',
//               'turn:openrelay.metered.ca:443',
//               'turn:openrelay.metered.ca:443?transport=tcp',
//             ],
//             'username': 'openrelayproject',
//             'credential': 'openrelayproject',
//           },
//         ],
//       };

//   final Map<String, dynamic> _config = {
//     'mandatory': {},
//     'optional': [
//       {'DtlsSrtpKeyAgreement': true},
//     ],
//     'sdpSemantics': 'unified-plan',
//   };

//   // ── Lifecycle ──────────────────────────────────────────────────────────────
//   @override
//   void onInit() {
//     super.onInit();
//     _initRenderers();
//   }

//   Future<void> _initRenderers() async {
//     await localRenderer.initialize();
//     await remoteRenderer.initialize();
//   }

//   // ── Media ──────────────────────────────────────────────────────────────────
//   Future<void> openUserMedia({bool isVideo = true}) async {
//     if (_isRequestingPermissions) return;
//     // Skip only if already open with the same type
//     if (localStream != null && isVideoCall == isVideo) {
//       if (isVideo) localRenderer.srcObject = localStream;
//       update(['video_view']);
//       return;
//     }

//     _isRequestingPermissions = true;
//     isVideoCall = isVideo;
//     isLocalVideoEnabled.value = isVideo;

//     try {
//       final perms = [Permission.microphone];
//       if (isVideo) perms.add(Permission.camera);
//       final statuses = await perms.request();

//       final audioOk = statuses[Permission.microphone]!.isGranted;
//       final videoOk = isVideo ? statuses[Permission.camera]!.isGranted : true;
//       if (!audioOk || !videoOk) {
//         print('⚠️ Permissions denied');
//         return;
//       }

//       // Stop old tracks before opening new stream
//       if (localStream != null) {
//         localStream!.getTracks().forEach((t) => t.stop());
//         await localStream!.dispose();
//         localStream = null;
//         localRenderer.srcObject = null;
//       }

//       localStream = await webrtc.navigator.mediaDevices.getUserMedia({
//         'audio': true,
//         'video': isVideo
//             ? {
//                 'mandatory': {
//                   'minWidth': '640',
//                   'minHeight': '480',
//                   'minFrameRate': '30',
//                 },
//                 'facingMode': 'user',
//                 'optional': [],
//               }
//             : false,
//       });

//       // Assign local renderer immediately so camera preview shows
//       if (isVideo) localRenderer.srcObject = localStream;

//       // Set speaker mode
//       if (GetPlatform.isMobile &&
//           localStream!.getAudioTracks().isNotEmpty) {
//         isSpeakerOn = true;
//         localStream!.getAudioTracks()[0].enableSpeakerphone(true);
//       }

//       update(['video_view', 'call_controls']);
//     } catch (e) {
//       print('⚠️ openUserMedia error: $e');
//     } finally {
//       _isRequestingPermissions = false;
//     }
//   }

//   // ── CALLER: initiate call ──────────────────────────────────────────────────
//   Future<void> startCall(String targetJid, {bool isVideo = true}) async {
//     currentPeerJid = targetJid;
//     isVideoCall = isVideo;
//     isLocalVideoEnabled.value = isVideo;
//     _callActive = true;
//     _queuedCandidates.clear();
//     _isRemoteDescriptionSet = false;
//     update();

//     await openUserMedia(isVideo: isVideo);
//     if (localStream == null) return;

//     print('🧊 Creating PeerConnection (Caller)...');
//     peerConnection = await webrtc.createPeerConnection(_iceServers, _config);
//     _attachLocalTracks();

//     peerConnection!.onTrack = _handleRemoteTrack;
//     peerConnection!.onIceCandidate = (c) => _sendSignal(targetJid, 'candidate', {
//           'candidate': c.candidate,
//           'sdpMid': c.sdpMid,
//           'sdpMLineIndex': c.sdpMLineIndex,
//         });
//     peerConnection!.onConnectionState =
//         (s) => print('🔗 Caller connection state: $s');

//     final offer = await peerConnection!.createOffer({
//       'mandatory': {
//         'OfferToReceiveAudio': true,
//         'OfferToReceiveVideo': isVideo,
//       },
//     });
//     await peerConnection!.setLocalDescription(offer);

//     _sendSignal(targetJid, 'offer', {
//       'sdp': offer.sdp,
//       'type': offer.type,
//       'media': isVideo ? 'video' : 'audio',
//     });
//   }

//   // ── CALLEE: process incoming signals ──────────────────────────────────────
//   Future<void> handleIncomingSignal(
//     String senderJid,
//     Map<String, dynamic> signal,
//   ) async {
//     currentPeerJid = senderJid;
//     final String type = signal['type'];
//     final data = signal['data'] as Map<String, dynamic>? ?? {};

//     if (data.containsKey('media')) {
//       isVideoCall = data['media'] == 'video';
//       isLocalVideoEnabled.value = isVideoCall;
//     }
//     update();

//     // Handle bye — close everything and pop
//     if (type == 'bye') {
//       await _closeCallLocally();
//       _popCallScreen();
//       return;
//     }

//     // Build peer connection on first offer arrival
//     if (peerConnection == null && type == 'offer') {
//       _queuedCandidates.clear();
//       _isRemoteDescriptionSet = false;
//       _callActive = true;

//       // CRITICAL: open media BEFORE processing the offer
//       await openUserMedia(isVideo: isVideoCall);

//       peerConnection =
//           await webrtc.createPeerConnection(_iceServers, _config);
//       _attachLocalTracks();

//       peerConnection!.onTrack = _handleRemoteTrack;
//       peerConnection!.onIceCandidate = (c) =>
//           _sendSignal(senderJid, 'candidate', {
//             'candidate': c.candidate,
//             'sdpMid': c.sdpMid,
//             'sdpMLineIndex': c.sdpMLineIndex,
//           });
//       peerConnection!.onConnectionState =
//           (s) => print('🔗 Callee connection state: $s');
//     }

//     if (peerConnection == null) {
//       print('⚠️ peerConnection null for signal type: $type');
//       return;
//     }

//     try {
//       if (type == 'offer') {
//         await peerConnection!.setRemoteDescription(
//           webrtc.RTCSessionDescription(data['sdp'], data['type']),
//         );
//         _isRemoteDescriptionSet = true;

//         final answer = await peerConnection!.createAnswer({
//           'mandatory': {
//             'OfferToReceiveAudio': true,
//             'OfferToReceiveVideo': isVideoCall,
//           },
//         });

//         await peerConnection!.setLocalDescription(answer);

//         _sendSignal(senderJid, 'answer', {
//           'sdp': answer.sdp,
//           'type': answer.type,
//         });

//         await _drainCandidateQueue();
//       } else if (type == 'answer') {
//         await peerConnection!.setRemoteDescription(
//           webrtc.RTCSessionDescription(data['sdp'], data['type']),
//         );
//         _isRemoteDescriptionSet = true;
//         await _drainCandidateQueue();
//       } else if (type == 'candidate') {
//         if (data['candidate'] != null) {
//           final candidate = webrtc.RTCIceCandidate(
//             data['candidate'],
//             data['sdpMid'],
//             data['sdpMLineIndex'],
//           );
//           if (!_isRemoteDescriptionSet) {
//             _queuedCandidates.add(candidate);
//           } else {
//             await peerConnection!.addCandidate(candidate);
//           }
//         }
//       }
//     } catch (e) {
//       print('❌ WebRTC error ($type): $e');
//     }
//   }

//   void _attachLocalTracks() {
//     if (localStream == null || peerConnection == null) return;
//     // Use addTrack (NOT addTransceiver) so the SDP answer contains proper
//     // a=msid-semantic and a=msid lines associating tracks with the stream.
//     // addTransceiver leaves msid-semantic empty, causing the caller's onTrack
//     // to receive event.streams=[] and never display remote video.
//     for (final track in localStream!.getTracks()) {
//       peerConnection!.addTrack(track, localStream!);
//     }
//     print('✅ Local tracks attached (addTrack): ${localStream!.getTracks().length}');
//   }

//   void _handleRemoteTrack(webrtc.RTCTrackEvent event) {
//     print('🎥 onTrack — kind=${event.track.kind} streams=${event.streams.length}');

//     if (event.streams.isNotEmpty) {
//       final stream = event.streams[0];
//       remoteRenderer.srcObject = stream;

//       // Track remote video state via mute/unmute events.
//       // When the remote disables their camera, the video track fires onMute.
//       // When they re-enable it, onUnMute fires.
//       if (event.track.kind == 'video') {
//         remoteVideoEnabled = true; // track just arrived = video is on
//         event.track.onMute = () {
//           print('🔇 Remote camera OFF');
//           remoteVideoEnabled = false;
//           update(['video_view', 'call_controls']);
//         };
//         event.track.onUnMute = () {
//           print('🔊 Remote camera ON');
//           remoteVideoEnabled = true;
//           update(['video_view', 'call_controls']);
//         };
//       }

//       // Re-apply speaker mode every time a remote track arrives
//       if (GetPlatform.isMobile &&
//           localStream != null &&
//           localStream!.getAudioTracks().isNotEmpty) {
//         localStream!.getAudioTracks()[0].enableSpeakerphone(isSpeakerOn);
//       }
//       print('✅ Remote ${event.track.kind} attached — stream id: ${stream.id}');

//       update(['video_view', 'call_controls']);
//       Future.delayed(const Duration(milliseconds: 100), () {
//         update(['video_view', 'call_controls']);
//       });
//     } else {
//       _buildFallbackStream(event.track);
//     }
//   }

//   Future<void> _buildFallbackStream(
//       webrtc.MediaStreamTrack track) async {
//     final stream =
//         await webrtc.createLocalMediaStream('remote_fallback');
//     await stream.addTrack(track);
//     remoteRenderer.srcObject = stream;
//     print('✅ Fallback stream for ${track.kind}');
//     update(['video_view', 'call_controls']);
//   }

//   Future<void> _drainCandidateQueue() async {
//     print('🧊 Draining ${_queuedCandidates.length} queued ICE candidates');
//     for (final c in _queuedCandidates) {
//       await peerConnection!.addCandidate(c);
//     }
//     _queuedCandidates.clear();
//   }

//   // ── Video ↔ Voice toggle (no renegotiation) ────────────────────────────────
//   /// Enables/disables the local video track in place.
//   /// The WebRTC session stays connected — no renegotiation needed.
//   void toggleLocalVideo() {
//     if (localStream == null) return;
//     final videoTracks = localStream!.getVideoTracks();
//     if (videoTracks.isEmpty) return;

//     final enable = !isLocalVideoEnabled.value;
//     for (final t in videoTracks) {
//       t.enabled = enable;
//     }
//     isLocalVideoEnabled.value = enable;
//     localRenderer.srcObject = enable ? localStream : null;
//     print('📹 Local video ${enable ? "ON" : "OFF"}');
//     update(['video_view', 'call_controls']);
//     update();
//   }

//   // ── Controls ───────────────────────────────────────────────────────────────
//   Future<void> switchCamera() async {
//     if (!GetPlatform.isMobile) return;
//     if (_isSwitchingCamera) return;
//     if (localStream == null || localStream!.getVideoTracks().isEmpty) return;

//     _isSwitchingCamera = true;
//     try {
//       await webrtc.Helper.switchCamera(localStream!.getVideoTracks()[0]);
//       update(['video_view']);
//     } finally {
//       _isSwitchingCamera = false;
//     }
//   }

//   void toggleSpeaker() {
//     if (!GetPlatform.isMobile) return;
//     if (localStream == null || localStream!.getAudioTracks().isEmpty) return;
//     isSpeakerOn = !isSpeakerOn;
//     localStream!.getAudioTracks()[0].enableSpeakerphone(isSpeakerOn);
//     update(['video_view', 'call_controls']);
//     update();
//   }

//   // ── Hang up ────────────────────────────────────────────────────────────────
//   Future<void> hangUp() async {
//     if (currentPeerJid != null) _sendSignal(currentPeerJid!, 'bye', {});
//     await _closeCallLocally();
//     // Pop ALL call/ringing screens — handles both:
//     //   Caller:  Home → VideoCallView
//     //   Callee:  Home → RingingScreen → VideoCallView
//     // The view must NOT call Get.back() after calling hangUp().
//     _popCallScreen();
//     // Delete self after navigation so nothing references a dead controller
//     Future.microtask(() {
//       if (Get.isRegistered<CallController>()) {
//         Get.delete<CallController>(force: true);
//       }
//     });
//   }

//   /// Used by IncomingCallController to decline BEFORE peerConnection exists.
//   void sendByeSignal(String toJid) => _sendSignal(toJid, 'bye', {});

//   Future<void> _closeCallLocally() async {
//     _callActive = false;
//     try {
//       localStream?.getTracks().forEach((t) => t.stop());
//       await localStream?.dispose();
//       localStream = null;

//       // Detach streams from renderers BEFORE disposing them
//       remoteRenderer.srcObject = null;
//       localRenderer.srcObject = null;
//       remoteVideoEnabled = false;

//       await peerConnection?.close();
//       peerConnection = null;
//       _isRemoteDescriptionSet = false;
//       _queuedCandidates.clear();
//       currentPeerJid = null;

//       // Re-initialize renderers so they are clean for the next call.
//       // Without this, the texture ID becomes stale and the next call shows black.
//       await localRenderer.initialize();
//       await remoteRenderer.initialize();

//       update();
//     } catch (e) {
//       print('Error closing call: $e');
//     }
//   }

//   void _popCallScreen() {
//     // Schedule on next microtask so we never call navigation during a build.
//     Future.microtask(() {
//       try {
//         if (Get.isDialogOpen ?? false) Get.back();
//         // Pop ALL call/ringing screens.
//         // Case-insensitive check covers:
//         //   /VideoCallView, /VoiceCallView (or /voice_call_view), /RingingScreen
//         Get.until((route) {
//           final name = (route.settings.name ?? '').toLowerCase();
//           return name.isNotEmpty &&
//               !name.contains('call') &&
//               !name.contains('ringing');
//         });
//       } catch (_) {
//         try {
//           final r = Get.currentRoute.toLowerCase();
//           if (r.contains('call') || r.contains('ringing')) {
//             Get.back();
//           }
//         } catch (_) {}
//       }
//     });
//   }

//   // ── Signaling ──────────────────────────────────────────────────────────────
//   void _sendSignal(String toJid, String type, Map<String, dynamic> data) {
//     if (!Get.isRegistered<ChatController>()) return;
//     Get.find<ChatController>().sendSignalingMessage(
//       toJid,
//       jsonEncode({'signal_type': 'webrtc', 'type': type, 'data': data}),
//     );
//   }

//   // ── Dispose ────────────────────────────────────────────────────────────────
//   @override
//   void onClose() {
//     _ringtonePlayer.dispose();
//     localRenderer.dispose();
//     remoteRenderer.dispose();
//     super.onClose();
//   }
// }

// lib/controllers/call_controller.dart

import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as webrtc;
import 'package:hudhud/controllers/chat_controller.dart';
import 'package:permission_handler/permission_handler.dart';

class CallController extends GetxController {
  // ── Renderers ──────────────────────────────────────────────────────────────
  final webrtc.RTCVideoRenderer localRenderer = webrtc.RTCVideoRenderer();
  final webrtc.RTCVideoRenderer remoteRenderer = webrtc.RTCVideoRenderer();

  // ── WebRTC state ───────────────────────────────────────────────────────────
  webrtc.MediaStream? localStream;
  webrtc.RTCPeerConnection? peerConnection;
  String? currentPeerJid;

  // ── Observable state ───────────────────────────────────────────────────────
  bool isSpeakerOn = true;
  bool isVideoCall = true;
  final isLocalVideoEnabled = true.obs;
  bool get localVideoEnabled => isLocalVideoEnabled.value;

  bool remoteVideoEnabled = false;

  // ── Private flags ──────────────────────────────────────────────────────────
  bool _isRequestingPermissions = false;
  bool _isSwitchingCamera = false;
  bool _callActive = false;
  bool get callActive => _callActive;

  final List<webrtc.RTCIceCandidate> _queuedCandidates = [];
  bool _isRemoteDescriptionSet = false;

  // ── Ringtone ───────────────────────────────────────────────────────────────
  final AudioPlayer _ringtonePlayer = AudioPlayer();

  Future<void> startRingtone() async {
    try {
      await _ringtonePlayer.setReleaseMode(ReleaseMode.loop);
      await _ringtonePlayer.play(
        UrlSource(
          'https://actions.google.com/sounds/v1/alarms/phone_alerts_and_rings.ogg',
        ),
      );
    } catch (e) {
      print('⚠️ Ringtone play error: $e');
    }
  }

  Future<void> stopRingtone() async {
    try {
      await _ringtonePlayer.stop();
    } catch (e) {
      print('⚠️ Ringtone stop error: $e');
    }
  }

  // ── ICE servers ────────────────────────────────────────────────────────────
  Map<String, dynamic> get _iceServers => {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
      {
        'urls': [
          'turn:openrelay.metered.ca:80',
          'turn:openrelay.metered.ca:443',
          'turn:openrelay.metered.ca:443?transport=tcp',
        ],
        'username': 'openrelayproject',
        'credential': 'openrelayproject',
      },
    ],
  };

  final Map<String, dynamic> _config = {
    'mandatory': {},
    'optional': [
      {'DtlsSrtpKeyAgreement': true},
    ],
    'sdpSemantics': 'unified-plan',
  };

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    _initRenderers();
  }

  Future<void> _initRenderers() async {
    await localRenderer.initialize();
    await remoteRenderer.initialize();
  }

  // ── Media ──────────────────────────────────────────────────────────────────
  Future<void> openUserMedia({bool isVideo = true}) async {
    if (_isRequestingPermissions) return;
    if (localStream != null && isVideoCall == isVideo) {
      if (isVideo) localRenderer.srcObject = localStream;
      update(['video_view']);
      return;
    }

    _isRequestingPermissions = true;
    isVideoCall = isVideo;
    isLocalVideoEnabled.value = isVideo;

    try {
      final perms = [Permission.microphone];
      if (isVideo) perms.add(Permission.camera);
      final statuses = await perms.request();

      final audioOk = statuses[Permission.microphone]!.isGranted;
      final videoOk = isVideo ? statuses[Permission.camera]!.isGranted : true;
      if (!audioOk || !videoOk) {
        print('⚠️ Permissions denied');
        return;
      }

      if (localStream != null) {
        localStream!.getTracks().forEach((t) => t.stop());
        await localStream!.dispose();
        localStream = null;
        localRenderer.srcObject = null;
      }

      localStream = await webrtc.navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': isVideo
            ? {
                'mandatory': {
                  'minWidth': '640',
                  'minHeight': '480',
                  'minFrameRate': '30',
                },
                'facingMode': 'user',
                'optional': [],
              }
            : false,
      });

      if (isVideo) localRenderer.srcObject = localStream;

      if (GetPlatform.isMobile && localStream!.getAudioTracks().isNotEmpty) {
        isSpeakerOn = true;
        localStream!.getAudioTracks()[0].enableSpeakerphone(true);
      }

      update(['video_view', 'call_controls']);
    } catch (e) {
      print('⚠️ openUserMedia error: $e');
    } finally {
      _isRequestingPermissions = false;
    }
  }

  // ── Base64 SDP Helpers (✅ FIX APPLIED HERE) ──────────────────────────────
  String _encodeSdp(String? sdp) {
    if (sdp == null) return '';
    return base64Encode(utf8.encode(sdp));
  }

  String _decodeSdp(String rawSdp) {
    try {
      // If it doesn't start with "v=0", it means it is Base64 encoded
      if (!rawSdp.startsWith('v=0')) {
        return utf8.decode(base64Decode(rawSdp));
      }
    } catch (_) {}
    return rawSdp; // Fallback in case it's already plain text
  }

  // ── CALLER: initiate call ──────────────────────────────────────────────────
  Future<void> startCall(String targetJid, {bool isVideo = true}) async {
    currentPeerJid = targetJid;
    isVideoCall = isVideo;
    isLocalVideoEnabled.value = isVideo;
    _callActive = true;
    _queuedCandidates.clear();
    _isRemoteDescriptionSet = false;
    update();

    await openUserMedia(isVideo: isVideo);
    if (localStream == null) return;

    print('🧊 Creating PeerConnection (Caller)...');
    peerConnection = await webrtc.createPeerConnection(_iceServers, _config);
    _attachLocalTracks();

    peerConnection!.onTrack = _handleRemoteTrack;
    peerConnection!.onIceCandidate = (c) =>
        _sendSignal(targetJid, 'candidate', {
          'candidate': c.candidate,
          'sdpMid': c.sdpMid,
          'sdpMLineIndex': c.sdpMLineIndex,
        });
    peerConnection!.onConnectionState = (s) =>
        print('🔗 Caller connection state: $s');

    final offer = await peerConnection!.createOffer({
      'mandatory': {
        'OfferToReceiveAudio': true,
        'OfferToReceiveVideo': isVideo,
      },
    });
    await peerConnection!.setLocalDescription(offer);

    // ✅ Sent Safely Using Base64
    _sendSignal(targetJid, 'offer', {
      'sdp': _encodeSdp(offer.sdp),
      'type': offer.type,
      'media': isVideo ? 'video' : 'audio',
    });
  }

  // ── CALLEE: process incoming signals ──────────────────────────────────────
  Future<void> handleIncomingSignal(
    String senderJid,
    Map<String, dynamic> signal,
  ) async {
    currentPeerJid = senderJid;
    final String type = signal['type'];
    final data = signal['data'] as Map<String, dynamic>? ?? {};

    if (data.containsKey('media')) {
      isVideoCall = data['media'] == 'video';
      isLocalVideoEnabled.value = isVideoCall;
    }
    update();

    if (type == 'bye') {
      await _closeCallLocally();
      _popCallScreen();
      return;
    }

    if (peerConnection == null && type == 'offer') {
      _queuedCandidates.clear();
      _isRemoteDescriptionSet = false;
      _callActive = true;

      await openUserMedia(isVideo: isVideoCall);

      peerConnection = await webrtc.createPeerConnection(_iceServers, _config);
      _attachLocalTracks();

      peerConnection!.onTrack = _handleRemoteTrack;
      peerConnection!.onIceCandidate = (c) =>
          _sendSignal(senderJid, 'candidate', {
            'candidate': c.candidate,
            'sdpMid': c.sdpMid,
            'sdpMLineIndex': c.sdpMLineIndex,
          });
      peerConnection!.onConnectionState = (s) =>
          print('🔗 Callee connection state: $s');
    }

    if (peerConnection == null) return;

    try {
      if (type == 'offer') {
        // ✅ Decode Safely
        final decodedSdp = _decodeSdp(data['sdp']);

        await peerConnection!.setRemoteDescription(
          webrtc.RTCSessionDescription(decodedSdp, data['type']),
        );
        _isRemoteDescriptionSet = true;

        final answer = await peerConnection!.createAnswer({
          'mandatory': {
            'OfferToReceiveAudio': true,
            'OfferToReceiveVideo': isVideoCall,
          },
        });

        await peerConnection!.setLocalDescription(answer);

        // ✅ Send Answer Safely Using Base64
        _sendSignal(senderJid, 'answer', {
          'sdp': _encodeSdp(answer.sdp),
          'type': answer.type,
        });

        await _drainCandidateQueue();
      } else if (type == 'answer') {
        // ✅ Decode Safely
        final decodedSdp = _decodeSdp(data['sdp']);

        await peerConnection!.setRemoteDescription(
          webrtc.RTCSessionDescription(decodedSdp, data['type']),
        );
        _isRemoteDescriptionSet = true;
        await _drainCandidateQueue();
      } else if (type == 'candidate') {
        if (data['candidate'] != null) {
          final candidate = webrtc.RTCIceCandidate(
            data['candidate'],
            data['sdpMid'],
            data['sdpMLineIndex'],
          );
          if (!_isRemoteDescriptionSet) {
            _queuedCandidates.add(candidate);
          } else {
            await peerConnection!.addCandidate(candidate);
          }
        }
      }
    } catch (e) {
      print('❌ WebRTC error ($type): $e');
    }
  }

  void _attachLocalTracks() {
    if (localStream == null || peerConnection == null) return;
    for (final track in localStream!.getTracks()) {
      peerConnection!.addTrack(track, localStream!);
    }
  }

  void _handleRemoteTrack(webrtc.RTCTrackEvent event) {
    if (event.streams.isNotEmpty) {
      final stream = event.streams[0];
      remoteRenderer.srcObject = stream;

      if (event.track.kind == 'video') {
        remoteVideoEnabled = true;
        event.track.onMute = () {
          remoteVideoEnabled = false;
          update(['video_view', 'call_controls']);
        };
        event.track.onUnMute = () {
          remoteVideoEnabled = true;
          update(['video_view', 'call_controls']);
        };
      }

      if (GetPlatform.isMobile &&
          localStream != null &&
          localStream!.getAudioTracks().isNotEmpty) {
        localStream!.getAudioTracks()[0].enableSpeakerphone(isSpeakerOn);
      }
      update(['video_view', 'call_controls']);
      Future.delayed(const Duration(milliseconds: 100), () {
        update(['video_view', 'call_controls']);
      });
    } else {
      _buildFallbackStream(event.track);
    }
  }

  Future<void> _buildFallbackStream(webrtc.MediaStreamTrack track) async {
    final stream = await webrtc.createLocalMediaStream('remote_fallback');
    await stream.addTrack(track);
    remoteRenderer.srcObject = stream;
    update(['video_view', 'call_controls']);
  }

  Future<void> _drainCandidateQueue() async {
    for (final c in _queuedCandidates) {
      await peerConnection!.addCandidate(c);
    }
    _queuedCandidates.clear();
  }

  void toggleLocalVideo() {
    if (localStream == null) return;
    final videoTracks = localStream!.getVideoTracks();
    if (videoTracks.isEmpty) return;

    final enable = !isLocalVideoEnabled.value;
    for (final t in videoTracks) {
      t.enabled = enable;
    }
    isLocalVideoEnabled.value = enable;
    localRenderer.srcObject = enable ? localStream : null;
    update(['video_view', 'call_controls']);
    update();
  }

  Future<void> switchCamera() async {
    if (!GetPlatform.isMobile) return;
    if (_isSwitchingCamera) return;
    if (localStream == null || localStream!.getVideoTracks().isEmpty) return;

    _isSwitchingCamera = true;
    try {
      await webrtc.Helper.switchCamera(localStream!.getVideoTracks()[0]);
      update(['video_view']);
    } finally {
      _isSwitchingCamera = false;
    }
  }

  void toggleSpeaker() {
    if (!GetPlatform.isMobile) return;
    if (localStream == null || localStream!.getAudioTracks().isEmpty) return;
    isSpeakerOn = !isSpeakerOn;
    localStream!.getAudioTracks()[0].enableSpeakerphone(isSpeakerOn);
    update(['video_view', 'call_controls']);
    update();
  }

  Future<void> hangUp() async {
    if (currentPeerJid != null) _sendSignal(currentPeerJid!, 'bye', {});
    await _closeCallLocally();
    _popCallScreen();
    Future.microtask(() {
      if (Get.isRegistered<CallController>()) {
        Get.delete<CallController>(force: true);
      }
    });
  }

  void sendByeSignal(String toJid) => _sendSignal(toJid, 'bye', {});

  Future<void> _closeCallLocally() async {
    _callActive = false;
    try {
      localStream?.getTracks().forEach((t) => t.stop());
      await localStream?.dispose();
      localStream = null;

      remoteRenderer.srcObject = null;
      localRenderer.srcObject = null;
      remoteVideoEnabled = false;

      await peerConnection?.close();
      peerConnection = null;
      _isRemoteDescriptionSet = false;
      _queuedCandidates.clear();
      currentPeerJid = null;

      await localRenderer.initialize();
      await remoteRenderer.initialize();

      update();
    } catch (e) {
      print('Error closing call: $e');
    }
  }

  void _popCallScreen() {
    Future.microtask(() {
      try {
        if (Get.isDialogOpen ?? false) Get.back();
        Get.until((route) {
          final name = (route.settings.name ?? '').toLowerCase();
          return name.isNotEmpty &&
              !name.contains('call') &&
              !name.contains('ringing');
        });
      } catch (_) {
        try {
          final r = Get.currentRoute.toLowerCase();
          if (r.contains('call') || r.contains('ringing')) {
            Get.back();
          }
        } catch (_) {}
      }
    });
  }

  void _sendSignal(String toJid, String type, Map<String, dynamic> data) {
    if (!Get.isRegistered<ChatController>()) return;
    Get.find<ChatController>().sendSignalingMessage(
      toJid,
      jsonEncode({'signal_type': 'webrtc', 'type': type, 'data': data}),
    );
  }

  @override
  void onClose() {
    _ringtonePlayer.dispose();
    localRenderer.dispose();
    remoteRenderer.dispose();
    super.onClose();
  }
}
