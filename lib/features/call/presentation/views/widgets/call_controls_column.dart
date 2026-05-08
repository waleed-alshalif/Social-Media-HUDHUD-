// lib/features/call/presentation/views/widgets/call_controls_column.dart
import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_images.dart';
import 'call_control_button.dart';

class CallControlsColumn extends StatelessWidget {
  final bool isMuted;
  final bool isSpeakerOn;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleSpeaker;
  final VoidCallback onSwitchCallType;
  final VoidCallback onEndCall;

  const CallControlsColumn({
    super.key,
    required this.isMuted,
    required this.isSpeakerOn,
    required this.onToggleMute,
    required this.onToggleSpeaker,
    required this.onSwitchCallType,
    required this.onEndCall,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CallControlButton(
          iconPath: Assets.imagesSpacker,
          isActive: isSpeakerOn,
          onTap: onToggleSpeaker,
        ),
        const SizedBox(height: 16),
        CallControlButton(
          iconPath: Assets.imagesCallAudio,
          isActive: isMuted,
          onTap: onToggleMute,
        ),
        const SizedBox(height: 16),
        CallControlButton(
          iconPath: Assets.imagesCallMessage,
          onTap: () {
             Navigator.pop(context);
          },
        ),
        const SizedBox(height: 16),
        CallControlButton(
          iconPath: Assets.imagesVideo,
          onTap: onSwitchCallType,
        ),
        const SizedBox(height: 16),
        CallControlButton(
          iconData: Icons.call_end,
          isEndCall: true,
          onTap: onEndCall,
        ),
      ],
    );
  }
}