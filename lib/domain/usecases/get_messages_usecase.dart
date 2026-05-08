import '../repositories/chat_repository.dart';
import '../entities/message.dart';

class GetMessagesUseCase {
  final ChatRepository repository;
  GetMessagesUseCase(this.repository);

  Future<List<MessageEntity>> call(String chatId) async {
    return await repository.getMessages(chatId);
  }
}
