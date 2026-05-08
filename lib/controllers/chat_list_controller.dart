// lib/controllers/chat_list_controller.dart

import 'package:get/get.dart';
import 'package:hudhud/controllers/chat_controller.dart';
import 'package:hudhud/domain/entities/message.dart';
import 'package:hudhud/features/home/data/chat_model.dart';
import 'package:get_storage/get_storage.dart';

class ChatListController extends GetxController {
  final ChatController _chatController = Get.find<ChatController>();
  final GetStorage _storage = GetStorage();

  // القائمة الديناميكية
  final RxList<ChatModel> chatList = <ChatModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    // نستمع للتغييرات في الرسائل
    ever(_chatController.chatMessages, (_) => _updateChatList());
    // نستمع أيضاً للتغييرات في قائمة غير المقروء (لتحديث العداد فوراً)
    ever(_chatController.unreadMessageIds, (_) => _updateChatList());

    // استدعاء أولي
    _updateChatList();
  }

  void _updateChatList() {
    final List<ChatModel> updatedList = [];

    // ✅ 1. Load saved chats from storage to find proper display names
    List<dynamic> savedChatsRaw = _storage.read('home_chats') ?? [];
    Map<String, String> savedNames = {};
    for (var rawChat in savedChatsRaw) {
      final chatMap = rawChat as Map<String, dynamic>;
      final String roomJid = chatMap['roomJid'] ?? '';
      final String niceName = chatMap['name'] ?? '';
      if (roomJid.isNotEmpty && niceName.isNotEmpty) {
        savedNames[roomJid] = niceName;
      }
    }

    _chatController.chatMessages.forEach((chatId, messages) {
      if (messages.isNotEmpty) {
        final sortedMessages = List<MessageEntity>.from(messages);
        sortedMessages.sort((a, b) => b.time.compareTo(a.time)); // الأحدث أولاً

        final MessageEntity lastMessage = sortedMessages.first;

        String displayMessage;
        String type = lastMessage.type;

        if (type == 'image') {
          displayMessage = '📷 صورة';
        } else if (type == 'voice') {
          displayMessage = '🎤 رسالة صوتية';
        } else if (type == 'file') {
          displayMessage = '📎 ملف';
        } else {
          if (lastMessage.content is TextContent) {
            displayMessage = (lastMessage.content as TextContent).text;
          } else {
            displayMessage = 'رسالة';
          }
        }

        int unreadCount = messages
            .where((m) => _chatController.unreadMessageIds.contains(m.id))
            .length;

        // ✅ 2. Get the correct name: Check storage first, fallback to JID splitting
        String displayName = '';
        if (savedNames.containsKey(chatId)) {
          displayName =
              savedNames[chatId]!; // Use the saved Arabic/English name
        } else {
          displayName = chatId.contains('@') ? chatId.split('@')[0] : chatId;
        }

        // Determine if it's a group chat based on the JID format
        bool isGroup = chatId.contains('conference');

        final chatModel = ChatModel(
          name: displayName,
          profileImage: '',
          message: displayMessage,
          time: lastMessage.time.toString(),
          unreadCount: unreadCount,
          isGroup: isGroup,
          roomJid: isGroup ? chatId : '',
        );

        updatedList.add(chatModel);
      }
    });

    _sortAndAssignList(updatedList);
  }

  void _sortAndAssignList(List<ChatModel> list) {
    // Sort by time
    list.sort((a, b) {
      DateTime timeA = DateTime.tryParse(a.time) ?? DateTime.now();
      DateTime timeB = DateTime.tryParse(b.time) ?? DateTime.now();
      return timeB.compareTo(timeA); // الأحدث أولاً
    });
    chatList.assignAll(list);
  }
}
