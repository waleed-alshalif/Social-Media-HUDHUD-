// lib/features/call/presentation/views/voice_call_view.dart

import 'package:flutter/material.dart';
import 'widgets/voice_call_view_body.dart';

class VoiceCallView extends StatelessWidget {
  const VoiceCallView({super.key});
  static const String routeName = '/voice_call_view';

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(child: VoiceCallViewBody()),
    );
  }
}