// lib/features/chat/presentation/view/chat_view.dart
import 'package:flutter/material.dart';
import 'package:hudhud/domain/entities/message.dart';
import 'package:hudhud/features/chat/presentation/view/widgets/chat_view_body.dart';
import 'package:hudhud/features/home/data/chat_model.dart';
import 'package:hudhud/core/widgets/background_shapes.dart';

class ChatView extends StatelessWidget {
  const ChatView({
    super.key,
    required this.chatModel,
    this.chatMessageEntity,
  });

  static const routeName = '/chat';

  final ChatModel chatModel;
  final MessageEntity? chatMessageEntity; // ممكن تكون null

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const BackgroundShapes(),
            ChatViewBody(
              chatApp: chatModel,
              chat: chatMessageEntity,
            ),
          ],
        ),
      ),
    );
  }
}
