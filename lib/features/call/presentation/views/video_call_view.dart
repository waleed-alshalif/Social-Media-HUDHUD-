// lib/features/call/presentation/views/video_call_view.dart

import 'package:flutter/material.dart';
import 'package:hudhud/features/call/presentation/views/widgets/video_call_view_body.dart';

class VideoCallView extends StatelessWidget {
  const VideoCallView({super.key});
  static const String routeName = '/VideoCallView';

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(child: VideoCallViewBody()),
    );
  }
}
