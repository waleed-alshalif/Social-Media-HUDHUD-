// lib/features/group/controller/group_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hudhud/controllers/chat_controller.dart';
import 'package:hudhud/core/server_config.dart';
import 'package:hudhud/data/datasources/xmpp_data_source.dart';
import 'package:hudhud/domain/entities/message.dart';
import 'package:hudhud/domain/entities/user.dart';
import 'package:hudhud/features/home/data/chat_model.dart';
import 'package:hudhud/features/home/presentation/controller/home_controller.dart';
import 'package:get_storage/get_storage.dart';

class GroupController extends GetxController {
  final XmppDataSource xmppDataSource = Get.find<XmppDataSource>();
  final ChatController chatController = Get.find<ChatController>();
  final HomeController homeController = Get.find<HomeController>();
  final GetStorage _storage = GetStorage();

  final TextEditingController groupNameController = TextEditingController();

  var contacts = <UserEntity>[].obs;
  var selectedUserJids = <String>{}.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadRecentContacts();
  }

void loadRecentContacts() {
  contacts.clear();
  final recentChats = homeController.activeChats;
  final List<UserEntity> loadedUsers = [];
  final Set<String> processedJids = {};
  final String myUsername = ServerConfig.currentUser.split('@')[0];

  for (var chat in recentChats) {
    if (chat.isGroup) continue;
    if (chat.roomJid.isNotEmpty) continue; // extra guard
    if (chat.name.contains(myUsername)) continue;

    final String jid = chat.name.split('@')[0];
    if (!processedJids.contains(jid)) {
      processedJids.add(jid);
      loadedUsers.add(
        UserEntity(
          username: jid,
          name: chat.name, // [FIX] use chat display name, not raw jid
          avatar: chat.profileImage ?? '',
        ),
      );
    }
  }
  contacts.value = loadedUsers;
}

  void toggleSelection(String jid) {
    if (selectedUserJids.contains(jid)) {
      selectedUserJids.remove(jid);
    } else {
      selectedUserJids.add(jid);
    }
    selectedUserJids.refresh();
    contacts.refresh();
    update();
  }

  Future<void> searchUsers(String query) async {
    if (query.trim().isEmpty) {
      loadRecentContacts();
      return;
    }
    isLoading.value = true;
    try {
      List<UserEntity> results = await xmppDataSource.searchUsersXmpp(query);
      results.removeWhere(
        (u) => u.username == ServerConfig.currentUser.split('@')[0],
      );
      contacts.value = results;
    } catch (e) {
      print("❌ Search Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

Future<void> createGroup() async {
  final String groupName = groupNameController.text.trim();

  if (selectedUserJids.isEmpty) {
    Get.snackbar("تنبيه", "يجب اختيار شخص واحد على الأقل");
    return;
  }
  if (groupName.isEmpty) {
    Get.snackbar("تنبيه", "يجب كتابة اسم للمجموعة");
    return;
  }

  isLoading.value = true;
  try {
    final String mucService = 'conference.${ServerConfig.xmppDomain}';
    String ascii = groupName
        .trim()
        .toLowerCase()
        .replaceAll(' ', '_')
        .replaceAll(RegExp(r'[^a-z0-9_-]'), '');
    if (ascii.replaceAll('_', '').isEmpty) ascii = 'group';
    final String safeRoomName =
        ascii + '_' + (DateTime.now().millisecondsSinceEpoch % 100000).toString();
    final String fullRoomJid = safeRoomName + '@' + mucService;

    // [FIX] Pass Arabic groupName as displayName so Openfire and the app
    // both store the correct human-readable name
    final bool created = await xmppDataSource.createRoom(
      safeRoomName,
      displayName: groupName,
    );
    if (!created) {
      Get.snackbar("فشل", "لم يتمكن السيرفر من إنشاء الغرفة");
      return;
    }

    await Future.delayed(const Duration(milliseconds: 500));

    await xmppDataSource.inviteUsersToRoom(
      fullRoomJid,
      selectedUserJids.toList(),
      displayName: groupName,
    );

    // Write to storage FIRST before addNewMessage triggers _updateHomeList
    _addGroupToHomeList(fullRoomJid, groupName);
    await Future.delayed(const Duration(milliseconds: 100));

    final systemMsg = MessageEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: fullRoomJid,
      receiver: ServerConfig.currentUser,
      time: DateTime.now(),
      type: 'groupchat',
      isSender: false,
      content: TextContent('تم إنشاء المجموعة 🎉'),
      status: MessageStatus.read,
    );
    chatController.addNewMessage(systemMsg);

    Get.back();
    Get.snackbar("نجاح ✅", "تم إنشاء مجموعة \"$groupName\"");
  } catch (e) {
    print("❌ createGroup error: $e");
    Get.snackbar("خطأ", e.toString());
  } finally {
    isLoading.value = false;
  }
}


  void _addGroupToHomeList(String fullRoomJid, String displayName) {
    try {
      List<dynamic> currentChats = _storage.read('home_chats') ?? [];
      List<ChatModel> chatList = currentChats
          .map((e) => ChatModel.fromMap(e as Map<String, dynamic>))
          .toList();

      // Remove if already exists
      chatList.removeWhere((c) => c.roomJid == fullRoomJid);

      chatList.insert(
        0,
        ChatModel(
          name: displayName,
          message: 'تم إنشاء المجموعة',
          time: DateTime.now().toString(),
          profileImage: '',
          isGroup: true,
          roomJid: fullRoomJid,
          unreadCount: 0,
          isRead: true,
          isSentByMe: true,
        ),
      );

      _storage.write('home_chats', chatList.map((e) => e.toMap()).toList());
      print("✅ Group added to home list: $displayName");
    } catch (e) {
      print("❌ _addGroupToHomeList error: $e");
    }
  }

  @override
  void onClose() {
    groupNameController.dispose();
    contacts.clear();
    selectedUserJids.clear();
    super.onClose();
  }
}
