// lib/features/home/presentation/controller/home_controller.dart

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hudhud/controllers/chat_controller.dart';
import 'package:hudhud/core/Service/xmpp_service.dart';
import 'package:hudhud/features/home/data/chat_model.dart';
import 'package:hudhud/domain/entities/message.dart';

class HomeController extends GetxController {
  final GetStorage _storage = GetStorage();

  final ChatController chatController =
      Get.isRegistered<ChatController>()
          ? Get.find<ChatController>()
          : Get.put(
              ChatController(xmppService: Get.find<XmppService>()));

  var activeChats = <ChatModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    ever(chatController.chatMessages, (_) => updateActiveChats());
    ever(chatController.unreadMessageIds, (_) => updateActiveChats());
    chatController.initializeXmppConnection();
    updateActiveChats();
  }

  String _normalizeJid(String jid) {
    if (jid.contains('/')) jid = jid.split('/')[0];
    if (jid.contains('@')) jid = jid.split('@')[0];
    return jid;
  }

  // [FIX] Look up the stored ChatModel from GetStorage by local JID key
  // This is the source of truth for display name, isGroup, roomJid, etc.
  ChatModel? _getStoredChat(String localKey) {
    try {
      final List<dynamic> stored = _storage.read('home_chats') ?? [];
      for (final c in stored) {
        final model = ChatModel.fromMap(c as Map<String, dynamic>);
        final String storedLocal = model.roomJid.isNotEmpty
            ? model.roomJid.split('@')[0]
            : _normalizeJid(model.name);
        if (storedLocal == localKey || _normalizeJid(model.name) == localKey) {
          return model;
        }
      }
    } catch (_) {}
    return null;
  }

  void updateActiveChats() {
    try {
      List<Map<String, dynamic>> sortableList = [];

      chatController.chatMessages.forEach((rawChatId, messages) {
        if (messages.isNotEmpty) {
          var sortedMessages = List<MessageEntity>.from(messages);
          sortedMessages.sort((a, b) => b.time.compareTo(a.time));
          var lastMsg = sortedMessages.first;

          int unreadCount = sortedMessages
              .where((m) =>
                  !m.isSender &&
                  chatController.unreadMessageIds.contains(m.id))
              .length;

          String status = lastMsg.status.name;
          // local key e.g. "group_96559" or "mom"
          String localKey = _normalizeJid(rawChatId);

          // [FIX] Try to get stored chat for display name, isGroup, roomJid
          final ChatModel? stored = _getStoredChat(localKey);

          final bool isGroup = stored?.isGroup ??
              rawChatId.contains('conference') ||
              localKey.startsWith('group_');

          // [FIX] Use stored display name — never fall back to raw local key
          final String displayName = (stored != null &&
                  stored.name.isNotEmpty &&
                  !stored.name.startsWith('group_'))
              ? stored.name
              : (stored?.name ?? localKey);

          final String roomJid = stored?.roomJid ?? '';
          final String profileImage = stored?.profileImage ?? '';
          final bool isPinned = stored?.isPinned ?? false;

          final chatModel = ChatModel(
            name: displayName,         // ← Arabic display name
            profileImage: profileImage,
            message: _getDisplayMessage(lastMsg),
            time: _formatTime(lastMsg.time),
            unreadCount: unreadCount,
            isSentByMe: lastMsg.isSender,
            isRead: status == 'read',
            status: status,
            isGroup: isGroup,
            roomJid: roomJid,
            isPinned: isPinned,
          );

          sortableList.add({
            'model': chatModel,
            'realTime': lastMsg.time,
            'isPinned': isPinned,
          });
        }
      });

      // Sort: pinned first, then by time descending
      sortableList.sort((a, b) {
        final bool pinA = a['isPinned'] as bool;
        final bool pinB = b['isPinned'] as bool;
        if (pinA && !pinB) return -1;
        if (!pinA && pinB) return 1;
        return (b['realTime'] as DateTime)
            .compareTo(a['realTime'] as DateTime);
      });

      activeChats.assignAll(
        sortableList.map((e) => e['model'] as ChatModel).toList(),
      );
    } catch (e) {
      print("⚠️ Error updating active chats: $e");
    }
  }

  // ── Pin / Unpin ───────────────────────────────────────────────────────────
  void togglePin(ChatModel chat) {
    _updateStoredChat(chat, isPinned: !chat.isPinned);
    updateActiveChats();
  }

  // ── Delete chat ───────────────────────────────────────────────────────────
  void deleteChat(ChatModel chat) {
    try {
      // 1. Remove from storage
      final List<dynamic> stored = _storage.read('home_chats') ?? [];
      final List<ChatModel> list = stored
          .map((e) => ChatModel.fromMap(e as Map<String, dynamic>))
          .toList();
      list.removeWhere((c) {
        if (chat.isGroup && chat.roomJid.isNotEmpty) {
          return c.roomJid == chat.roomJid;
        }
        return _normalizeJid(c.name) == _normalizeJid(chat.name);
      });
      _storage.write('home_chats', list.map((e) => e.toMap()).toList());

      // 2. Remove messages from memory
      final String key = chat.isGroup && chat.roomJid.isNotEmpty
          ? chat.roomJid.split('@')[0]
          : _normalizeJid(chat.name);
      chatController.chatMessages.remove(key);
      chatController.chatMessages.refresh();

      updateActiveChats();
    } catch (e) {
      print("❌ deleteChat error: $e");
    }
  }

  void _updateStoredChat(ChatModel chat, {bool? isPinned}) {
    try {
      final List<dynamic> stored = _storage.read('home_chats') ?? [];
      final List<ChatModel> list = stored
          .map((e) => ChatModel.fromMap(e as Map<String, dynamic>))
          .toList();
      final int idx = list.indexWhere((c) {
        if (chat.isGroup && chat.roomJid.isNotEmpty) {
          return c.roomJid == chat.roomJid;
        }
        return _normalizeJid(c.name) == _normalizeJid(chat.name);
      });
      if (idx != -1) {
        final old = list[idx];
        list[idx] = ChatModel(
          name: old.name,
          message: old.message,
          time: old.time,
          profileImage: old.profileImage,
          isGroup: old.isGroup,
          roomJid: old.roomJid,
          unreadCount: old.unreadCount,
          isRead: old.isRead,
          isSentByMe: old.isSentByMe,
          status: old.status,
          isPinned: isPinned ?? old.isPinned,
        );
        _storage.write('home_chats', list.map((e) => e.toMap()).toList());
      }
    } catch (e) {
      print("❌ _updateStoredChat error: $e");
    }
  }

  String _getDisplayMessage(MessageEntity msg) {
    if (msg.type == 'image') return '📷 صورة';
    if (msg.type == 'voice') return '🎤 رسالة صوتية';
    if (msg.type == 'file') return '📄 ملف';
    if (msg.content is TextContent) {
      // [FIX] Collapse newlines for home list preview
      return (msg.content as TextContent).text.replaceAll('\n', ' ');
    }
    return 'رسالة';
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    try {
      if (now.day == time.day &&
          now.month == time.month &&
          now.year == time.year) {
        int hour = time.hour > 12
            ? time.hour - 12
            : (time.hour == 0 ? 12 : time.hour);
        String amPm = time.hour >= 12 ? 'م' : 'ص';
        String minute = time.minute.toString().padLeft(2, '0');
        return "$hour:$minute $amPm";
      } else {
        return "${time.day}/${time.month}";
      }
    } catch (e) {
      return "";
    }
  }
}