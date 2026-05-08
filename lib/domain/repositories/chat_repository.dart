import '../../domain/entities/message.dart';

abstract class ChatRepository {
  Future<List<MessageEntity>> getMessages(String chatId);
  Future<void> sendMessage(MessageEntity message);
  Stream<MessageEntity> incomingMessages(String chatId);
}
