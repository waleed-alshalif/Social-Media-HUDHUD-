// lib/controllers/call_controller.dart

import 'dart:async';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hudhud/controllers/call_controller.dart';
import 'package:hudhud/data/datasources/xmpp_data_source.dart';
import 'package:image_picker/image_picker.dart';
import 'package:xmpp_stone/xmpp_stone.dart' as xmpp;
import '../../domain/entities/message.dart';
import '../../../../../core/Service/xmpp_service.dart';
import '../../../../../core/server_config.dart';
import '../../features/home/data/chat_model.dart';
import 'package:hudhud/controllers/incoming_call_controller.dart';
import 'package:hudhud/features/call/presentation/views/ringing_screen.dart';

class ChatController extends GetxController {
  final XmppService xmppService;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  XmppDataSource get xmppDataSource => Get.find<XmppDataSource>();

  String currentChatJid = '';
  final GetStorage _storage = GetStorage();
  final ScrollController scrollController = ScrollController();
  final TextEditingController textController = TextEditingController();
  StreamSubscription? _messageSubscription;

  var chatMessages = <String, RxList<MessageEntity>>{}.obs;
  var isConnected = false.obs;
  var connectionError = ''.obs;

  var unreadMessageIds = <String>{}.obs;
  var showScrollButton = false.obs;

  ChatController({required this.xmppService});

  String get currentUser => ServerConfig.currentUser;

  @override
  void onInit() {
    super.onInit();
    _loadMessagesFromStorage();
    initializeXmppConnection();

    scrollController.addListener(() {
      if (scrollController.hasClients) {
        // showScrollButton.value =
        //     scrollController.position.pixels <
        //     scrollController.position.maxScrollExtent - 200;
        showScrollButton.value = scrollController.position.pixels > 500;
      }
    });
  }

  Future<void> initializeXmppConnection() async {
    // ✅✅✅ 1. شرط الأمان لمنع التكرار (الحل لمشكلة الانهيار)
    if (xmppService.connection != null) {
      if (xmppService.connection!.state == xmpp.XmppConnectionState.Ready ||
          xmppService.connection!.state == xmpp.XmppConnectionState.Resumed) {
        print("✅ Connection is already READY. Skipping init to prevent loop.");

        // للتأكيد فقط، نعيد تفعيل الاستماع في حال انقطع لسبب ما
        if (!isConnected.value) {
          isConnected.value = true;
          xmppDataSource.listenToMessages();
          _listenToIncomingMessages();
        }
        return; // 🛑 توقف هنا! لا تكمل الكود
      }
    }

    print("🔄 Initializing XMPP Connection logic...");
    try {
      final password = await _secureStorage.read(key: 'user_password');
      if (password == null) {
        print("❌ No password found.");
        return;
      }

      // 2. الاتصال (فقط إذا لم يكن موجوداً)
      if (xmppService.connection == null) {
        print("🔌 Connection object is null, connecting now...");
        await xmppService.connect(
          currentUser,
          password,
          ServerConfig.xmppHost,
          ServerConfig.xmppPort,
        );
      }

      // 3. التحقق والتشغيل
      if (xmppService.connection != null) {
        // تشغيل فوري إذا أصبح جاهزاً
        if (xmppService.connection!.state == xmpp.XmppConnectionState.Ready ||
            xmppService.connection!.state == xmpp.XmppConnectionState.Resumed) {
          print("✅ State is ALREADY active. Starting Listener.");
          isConnected.value = true;
          xmppDataSource.listenToMessages();
          _listenToIncomingMessages();
        }

        // الاستماع للتغيرات (مرة واحدة فقط)
        // ✅ نتأكد أننا لم نستمع من قبل لتجنب التكرار
        // (مكتبة xmpp_stone قد لا توفر طريقة سهلة للتحقق من المستمعين، لذا نعتمد على المنطق أعلاه)
        xmppService.connection!.connectionStateStream.listen((state) {
          print("🌐 Connection State Changed to: $state");

          if (state == xmpp.XmppConnectionState.Ready ||
              state == xmpp.XmppConnectionState.Resumed) {
            // تحقق إضافي لعدم تكرار التفعيل
            if (!isConnected.value) {
              print(
                "✅ Connection is Active ($state). Re-attaching Listener...",
              );
              isConnected.value = true;
              xmppDataSource.listenToMessages();
              _listenToIncomingMessages();
            }
          } else if (state == xmpp.XmppConnectionState.Closed) {
            print("❌ State is CLOSED.");
            isConnected.value = false;
          }
        });
      }
    } catch (e) {
      print("❌ Connection Error: $e");
      isConnected.value = false;
    }
  }

  void _listenToIncomingMessages() {
    print("🔗 Linking DataSource to Controller UI...");
    _messageSubscription?.cancel();

    // Ensure IncomingCallController is always available
    if (!Get.isRegistered<IncomingCallController>()) {
      Get.put(IncomingCallController(), permanent: true);
    }

    _messageSubscription = xmppDataSource.onMessageReceived.listen((
      message,
    ) async {
      String senderJid = _normalizeJid(message.sender);

      // ── Group invite ─────────────────────────────────────────────
      if (message.type == 'group_invite') {
        print("📩 Group Invite from: ${message.sender}");

        final String fullRoomJid = message.sender;

        // [FIX] Display name is carried in content as "name:<displayName>"
        String displayName = fullRoomJid.split('@')[0]; // safe fallback
        if (message.content is TextContent) {
          final raw = (message.content as TextContent).text;
          if (raw.startsWith('name:')) {
            displayName = raw.substring(5);
          }
        }

        // Join the room with the FULL JID
        xmppDataSource.joinRoom(fullRoomJid);

        // Add to home list as a GROUP chat with the correct display name
        final welcomeMsg = MessageEntity(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          sender: fullRoomJid,
          receiver: currentUser,
          type: 'text',
          content: TextContent('تمت دعوتك للمجموعة'),
          time: DateTime.now(),
          isSender: false,
          status: MessageStatus.read,
        );
        _addMessageToUi(welcomeMsg);
        // [FIX] Pass the correct human-readable displayName, not the ASCII room id
        _updateHomeListGroup(fullRoomJid, displayName, 'تمت دعوتك للمجموعة');
        return;
      }

      // ── WebRTC signaling ─────────────────────────────────────────────────
      if (message.content is TextContent) {
        final body = (message.content as TextContent).text;

        if (body.contains('signal_type') && body.contains('webrtc')) {
          print("📞 WebRTC Signal from: $senderJid");
          try {
            final signalMap = jsonDecode(body) as Map<String, dynamic>;
            final String type = signalMap['type'];
            final incomingCtrl = Get.find<IncomingCallController>();

            switch (type) {
              case 'offer':
                // ── NEW INCOMING CALL ──────────────────────────────────────
                final String media =
                    (signalMap['data'] as Map?)?['media'] ?? 'video';
                final bool isVideo = media == 'video';

                print("🔔 Incoming $media call from $senderJid");

                // FIX: Don't show ringing screen if already ringing or in a call
                if (incomingCtrl.isRinging.value) {
                  print("📵 Already ringing — ignoring duplicate offer");
                  break;
                }
                if (Get.currentRoute.contains('Call') ||
                    Get.currentRoute.contains('Ringing')) {
                  print("📵 Already in call — ignoring new offer");
                  break;
                }

                // Clean up stale CallController from a previous call
                if (Get.isRegistered<CallController>()) {
                  final stale = Get.find<CallController>();
                  if (stale.peerConnection == null && !stale.callActive) {
                    Get.delete<CallController>(force: true);
                  }
                }

                incomingCtrl.onIncomingCall(
                  fromJid: senderJid,
                  isVideo: isVideo,
                  firstSignal: signalMap,
                );

                // Navigate to ringing screen
                Get.toNamed(RingingScreen.routeName);
                break;

              case 'bye':
                // FIX: bye must be handled BEFORE default so it reaches
                // CallController which will pop the screen stack correctly.
                // Also reset IncomingCallController in case we were ringing.
                if (incomingCtrl.isRinging.value) {
                  // Caller cancelled before we answered — stop ringing without sending bye back
                  incomingCtrl.cancelRinging();
                  try {
                    Get.until((route) {
                      final name = (route.settings.name ?? '').toLowerCase();
                      return name.isNotEmpty &&
                          !name.contains('call') &&
                          !name.contains('ringing');
                    });
                  } catch (_) {
                    final r = Get.currentRoute.toLowerCase();
                    if (r.contains('call') || r.contains('ringing')) {
                      Get.back();
                    }
                  }
                } else {
                  incomingCtrl.forwardSignalToActiveCall(senderJid, signalMap);
                }
                break;

              case 'candidate':
                if (incomingCtrl.isRinging.value) {
                  // Still ringing — buffer the ICE candidate
                  incomingCtrl.queueSignal(signalMap);
                } else {
                  // Call is live — forward directly
                  incomingCtrl.forwardSignalToActiveCall(senderJid, signalMap);
                }
                break;

              default:
                // answer and anything else go straight to CallController
                incomingCtrl.forwardSignalToActiveCall(senderJid, signalMap);
                break;
            }
          } catch (e) {
            print("❌ Error parsing WebRTC signal: $e");
          }
          return; // Never treat signaling messages as chat
        }
      }

      // ── Regular chat message ─────────────────────────────────────────────
      print("🎉 Chat Message from: $senderJid");
      _addMessageToUi(message);
      _updateHomeList(message);
    });
  }

  Future<void> sendMessage(MessageEntity message) async {
    print("🚀 Sending: ${(message.content as TextContent).text}");
    _addMessageToUi(message);
    textController.clear();

    if (xmppService.connection == null) {
      await initializeXmppConnection();
      if (xmppService.connection == null) {
        connectionError.value = 'خطأ: لا يوجد اتصال';
        return;
      }
    }

    try {
      if (message.content is TextContent) {
        // [FIX] Start from the receiver as-is, don't append domain yet
        // String toJid = receiver;
        // In sendMessage, replace the toJid building logic with this:
        String toJid = message.receiver;
        String msgType = 'chat';

        final List<dynamic> storedChats = _storage.read('home_chats') ?? [];
        for (final c in storedChats) {
          try {
            final model = ChatModel.fromMap(c as Map<String, dynamic>);
            if (model.isGroup && model.roomJid.isNotEmpty) {
              final String localPart = model.roomJid.split('@')[0];
              // Match by roomJid local part OR by full roomJid
              if (localPart == _normalizeJid(message.receiver) ||
                  model.roomJid == message.receiver) {
                msgType = 'groupchat';
                toJid = model.roomJid; // full: group_98006@conference.brhum
                break;
              }
            }
          } catch (_) {}
        }

        // Fallback for regular chats
        if (msgType == 'chat' && !toJid.contains('@')) {
          toJid = '$toJid@${ServerConfig.xmppDomain}';
        }

        // [FIX] Safety net: if still wrong domain for group, correct it
        if (msgType == 'groupchat' && !toJid.contains('conference.')) {
          final local = toJid.split('@')[0];
          toJid = '$local@conference.${ServerConfig.xmppDomain}';
        }

        print("📤 Sending to: $toJid type=$msgType");
        try {
          await xmppDataSource.sendMessage(
            toJid: toJid,
            body: (message.content as TextContent).text,
            type: msgType,
          );
          print("✅ Sent!");
          _updateMessageStatus(
            message.id,
            message.receiver,
            MessageStatus.sent,
          );
        } catch (e) {
          print("❌ Send failed: $e");
          _updateMessageStatus(
            message.id,
            message.receiver,
            MessageStatus.failed,
          );
        }
      }
    } catch (e) {
      print("❌ sendMessage error: $e");
    }
  }

  // دالة خاصة لإرسال بيانات المكالمة (SDP/Candidates)
  Future<void> sendSignalingMessage(String toJid, String jsonBody) async {
    try {
      String fullJid = toJid.contains('@')
          ? toJid
          : '$toJid@${ServerConfig.xmppDomain}';

      await xmppDataSource.sendMessage(
        toJid: fullJid,
        body: jsonBody,
        type: 'chat', // نرسلها كـ chat عادي مؤقتاً
      );
      print("📡 Signaling sent: $jsonBody");
    } catch (e) {
      print("❌ Error sending signal: $e");
    }
  }

  // ✅ دالة مساعدة جديدة لتحديث حالة رسالة معينة في القائمة
  void _updateMessageStatus(
    String msgId,
    String chatId,
    MessageStatus newStatus,
  ) {
    chatId = _normalizeJid(chatId);

    if (chatMessages.containsKey(chatId)) {
      final index = chatMessages[chatId]!.indexWhere((m) => m.id == msgId);
      if (index != -1) {
        final oldMsg = chatMessages[chatId]![index];

        // إنشاء نسخة جديدة بالحالة الجديدة
        final newMsg = MessageEntity(
          id: oldMsg.id,
          sender: oldMsg.sender,
          receiver: oldMsg.receiver,
          type: oldMsg.type,
          content: oldMsg.content,
          time: oldMsg.time,
          isSender: oldMsg.isSender,
          status: newStatus, // ✅ الحالة الجديدة
        );

        chatMessages[chatId]![index] = newMsg;
        chatMessages.refresh(); // تحديث الواجهة
        chatMessages[chatId]!.refresh();
        _saveMessagesToStorage(); // حفظ التعديل
      }
    }
  }

  void _updateHomeListGroup(
    String fullRoomJid,
    String displayName,
    String lastMsg,
  ) {
    try {
      List<dynamic> currentChats = _storage.read('home_chats') ?? [];
      List<ChatModel> chatList = currentChats
          .map((e) => ChatModel.fromMap(e as Map<String, dynamic>))
          .toList();

      final int index = chatList.indexWhere((c) => c.roomJid == fullRoomJid);

      // [FIX] If group already exists in the list, preserve its display name
      // The stored name is the Arabic display name set during creation/invite.
      // Only use displayName param if no existing entry found.
      final String nameToUse =
          (index != -1 &&
              chatList[index].name.isNotEmpty &&
              !chatList[index].name.startsWith('group_'))
          ? chatList[index].name
          : displayName;

      final groupChat = ChatModel(
        name: nameToUse,
        message: lastMsg,
        time: DateTime.now().toString(),
        profileImage: '',
        isGroup: true,
        roomJid: fullRoomJid,
        unreadCount: 1,
        isRead: false,
      );

      if (index != -1) {
        chatList[index] = groupChat;
      } else {
        chatList.insert(0, groupChat);
      }

      _storage.write('home_chats', chatList.map((e) => e.toMap()).toList());
      print("✅ Group added to home list: $nameToUse ($fullRoomJid)");
    } catch (e) {
      print("❌ Error updating group home list: $e");
    }
  }

  void _updateHomeList(MessageEntity message) {
    // [FIX] Defer reactive updates to avoid "setState during build" crash
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        String otherUser = message.isSender ? message.receiver : message.sender;
        final bool isGroupMsg =
            otherUser.contains('conference') || message.type == 'groupchat';

        if (!isGroupMsg) {
          otherUser = _normalizeJid(otherUser);
        }
        // final String displayName = isGroupMsg
        //     ? otherUser.split('@')[0]
        //     : otherUser;
        // Inside _updateHomeList, replace the displayName line:
        final String displayName = isGroupMsg
            ? _getGroupDisplayName(otherUser) // [FIX] look up stored name
            : otherUser;

        String msgText = '';
        if (message.content is TextContent) {
          msgText = (message.content as TextContent).text;
        } else {
          msgText = message.type;
        }

        List<dynamic> currentChats = _storage.read('home_chats') ?? [];
        List<ChatModel> chatList = currentChats
            .map((e) => ChatModel.fromMap(e as Map<String, dynamic>))
            .toList();

        int index;
        if (isGroupMsg) {
          index = chatList.indexWhere((c) => c.roomJid == otherUser);
        } else {
          index = chatList.indexWhere(
            (c) => _normalizeJid(c.name) == otherUser,
          );
        }

        if (index != -1) {
          final oldChat = chatList[index];
          final int newUnread = message.isSender
              ? 0
              : (oldChat.unreadCount ?? 0) + 1;
          chatList[index] = ChatModel(
            name: oldChat.name,
            message: msgText,
            time: DateTime.now().toString(),
            profileImage: oldChat.profileImage,
            unreadCount: newUnread,
            isRead: message.isSender,
            status: message.isSender ? 'sent' : 'received',
            isGroup: oldChat.isGroup,
            roomJid: oldChat.roomJid,
          );
          final updated = chatList.removeAt(index);
          chatList.insert(0, updated);
        } else {
          chatList.insert(
            0,
            ChatModel(
              name: displayName,
              message: msgText,
              time: DateTime.now().toString(),
              profileImage: '',
              unreadCount: message.isSender ? 0 : 1,
              isRead: message.isSender,
              status: message.isSender ? 'sent' : 'received',
              isGroup: isGroupMsg,
              roomJid: isGroupMsg ? otherUser : '',
            ),
          );
        }

        _storage.write('home_chats', chatList.map((e) => e.toMap()).toList());
        print("✅ Home List Updated for: $displayName");
      } catch (e) {
        print("❌ Error updating home list: $e");
      }
    });
  }

  /// Returns the stored Arabic display name for a group roomJid,
  /// falling back to the local JID part only if nothing is stored yet.
  String _getGroupDisplayName(String roomJid) {
    try {
      final List<dynamic> stored = _storage.read('home_chats') ?? [];
      final String localPart = roomJid.contains('@')
          ? roomJid.split('@')[0]
          : roomJid;
      for (final c in stored) {
        final model = ChatModel.fromMap(c as Map<String, dynamic>);
        if (model.isGroup) {
          final String storedLocal = model.roomJid.contains('@')
              ? model.roomJid.split('@')[0]
              : model.roomJid;
          // Match by full roomJid OR local part
          if (model.roomJid == roomJid || storedLocal == localPart) {
            if (model.name.isNotEmpty && !model.name.startsWith('group_')) {
              return model.name;
            }
          }
        }
      }
    } catch (_) {}
    return roomJid.split('@')[0];
  }

  void _addMessageToUi(MessageEntity message) {
    // توحيد الـ JID
    String chatId = message.isSender ? message.receiver : message.sender;
    chatId = _normalizeJid(chatId);

    print("➕ Adding message to UI for chat: $chatId");

    // التأكد من تهيئة القائمة لهذا الشات
    if (!chatMessages.containsKey(chatId)) {
      chatMessages[chatId] = <MessageEntity>[].obs;
    }

    // منع التكرار وإضافة الرسالة
    if (!chatMessages[chatId]!.any((m) => m.id == message.id)) {
      // ✅ 1. نستخدم insert(0) لأن القائمة معكوسة، فالجديد يجب أن يكون في الاندكس 0
      chatMessages[chatId]!.insert(0, message);

      // ✅✅✅ 2. منطق الرسائل غير المقروءة (الذي كان ناقصاً)
      // إذا لم أكن أنا المرسل، والدردشة المفتوحة حالياً ليست هذه الدردشة
      if (!message.isSender && currentChatJid != chatId) {
        print("🔔 Marking message as unread: ${message.id}");
        unreadMessageIds.add(message.id);
      }

      print(
        "✅ Message inserted. Count is now: ${chatMessages[chatId]!.length}",
      );

      // تحديث الواجهة والتخزين
      _saveMessagesToStorage();
      chatMessages.refresh();
      chatMessages[chatId]!.refresh();
    } else {
      print("⚠️ Message already exists in list");
    }

    // منطق السكرول الذكي
    if (currentChatJid == chatId && scrollController.hasClients) {
      double currentPosition = scrollController.position.pixels;
      // نعتبره في الأسفل إذا كان قريباً من الصفر (لأن القائمة معكوسة)
      bool isUserAtBottom = currentPosition < 200.0;

      if (message.isSender || isUserAtBottom) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (scrollController.hasClients) {
            scrollController.animateTo(
              0.0, // 0.0 هو الأسفل
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    }
  }

  void addNewMessage(MessageEntity message) {
    // هذه الدالة ببساطة تمرر الرسالة للدالة الأصلية
    _addMessageToUi(message);
  }

  // استدعِ هذه الدالة عند دخول ChatViewBody (في initState)
  void markChatAsRead(String chatId) {
    chatId = _normalizeJid(chatId);

    if (chatMessages.containsKey(chatId)) {
      final idsToRemove = chatMessages[chatId]!.map((m) => m.id).toSet();
      unreadMessageIds.removeWhere((id) => idsToRemove.contains(id));

      // حفظ التغييرات
      _saveMessagesToStorage();
      update(); // تحديث GetX Builder إذا وجد
    }
  }

  // الدوال المساعدة والـ Placeholders
  void markMessageAsSeen(String messageId, String chatId) {
    unreadMessageIds.remove(messageId);
    // يمكن إضافة منطق تصفير العداد في القائمة الرئيسية هنا لاحقاً
  }

  Future<void> sendAttachment(String type, dynamic content) async {
    if (content is Map && content.containsKey('path')) {
      String path = content['path'];
      String name = content['name'] ?? 'file';
      String size = content['size']?.toString() ?? '';
      String duration = content['duration'] ?? '00:00';

      // 1. تجهيز كائن المحتوى
      MessageContent msgContent;
      if (type == 'voice') {
        msgContent = VoiceContent(url: path, duration: duration);
      } else if (type == 'image') {
        msgContent = FileContent(url: path, fileName: name, fileSize: size);
      } else {
        msgContent = FileContent(url: path, fileName: name, fileSize: size);
      }

      // 2. إنشاء رسالة محلية للعرض الفوري
      final localMessage = MessageEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: currentUser,
        receiver: currentChatJid,
        type: type,
        content: msgContent,
        time: DateTime.now(),
        isSender: true,
      );

      // 3. عرضها في الواجهة فوراً
      _addMessageToUi(localMessage);
      _updateHomeList(localMessage); // تحديث القائمة الرئيسية

      // 4. رفع الملف وإرساله
      try {
        print("📤 Requesting upload slot...");
        final slot = await xmppDataSource.requestUploadSlot(path);

        if (slot != null) {
          final putUrl = slot['putUrl']!;
          final getUrl = slot['getUrl']!;

          print("🚀 Uploading file to: $putUrl");
          final success = await xmppDataSource.uploadFileToOpenfire(
            path,
            putUrl,
          );

          if (success) {
            print("✅ Upload success! Sending message stanza...");

            // [FIX] Determine correct toJid and stanza type
            String toJid = '$currentChatJid@${ServerConfig.xmppDomain}';
            String stanzaType = 'chat';

            final List<dynamic> storedChats = _storage.read('home_chats') ?? [];
            for (final c in storedChats) {
              try {
                final model = ChatModel.fromMap(c as Map<String, dynamic>);
                if (model.isGroup && model.roomJid.isNotEmpty) {
                  final String localPart = model.roomJid.split('@')[0];
                  if (localPart == currentChatJid ||
                      model.roomJid == currentChatJid) {
                    stanzaType = 'groupchat';
                    toJid = model.roomJid; // full: group_89379@conference.brhum
                    break;
                  }
                }
              } catch (_) {}
            }

            // [FIX] Use jsonEncode to safely build the body
            final String jsonBody = jsonEncode({
              'type': type,
              'url': getUrl,
              'name': name,
              'size': size,
              'duration': duration,
            });

            print("📤 Sending attachment to: $toJid type=$stanzaType");
            await xmppDataSource.sendMessage(
              toJid: toJid,
              body: jsonBody,
              type:
                  stanzaType, // [FIX] 'chat' or 'groupchat', NOT 'voice'/'image'
            );
          } else {
            Get.snackbar('خطأ', 'فشل رفع الملف');
          }
        } else {
          Get.snackbar('خطأ', 'السيرفر لا يقبل رفع الملفات حالياً');
        }
      } catch (e) {
        print("❌ Attachment Error: $e");
        Get.snackbar('خطأ', 'حدث خطأ أثناء إرسال الملف');
      }
    }
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 70,
      );
      if (image != null) {
        // إرسال كصورة
        sendAttachment('image', {'path': image.path, 'name': image.name});
      }
    } catch (e) {
      print("❌ Pick Image Error: $e");
    }
  }

  Future<void> pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles();
      if (result != null && result.files.single.path != null) {
        final file = result.files.single;
        // إرسال كملف
        sendAttachment('file', {
          'path': file.path!,
          'name': file.name,
          'size': file.size,
        });
      }
    } catch (e) {
      print("❌ Pick File Error: $e");
    }
  }

  void deleteMessage(MessageEntity message) {
    String chatId = _normalizeJid(
      message.receiver == currentUser ? message.sender : message.receiver,
    );
    chatMessages[chatId]?.removeWhere((m) => m.id == message.id);
    chatMessages.refresh();
  }

  void _saveMessagesToStorage() {
    try {
      final toSave = <String, List<Map<String, dynamic>>>{};

      final keys = chatMessages.keys.toList();

      for (var key in keys) {
        if (chatMessages[key] != null) {
          toSave[key] = chatMessages[key]!.map((m) => m.toMap()).toList();
        }
      }
      _storage.write('chat_messages', toSave);
    } catch (e) {
      print("⚠️ Error saving messages: $e");
    }
  }

  void _loadMessagesFromStorage() {
    print("📂 Loading messages from storage...");
    final stored = _storage.read('chat_messages');

    if (stored != null && stored is Map) {
      unreadMessageIds.clear(); // تنظيف القائمة أولاً

      for (final entry in stored.entries) {
        final chatId = _normalizeJid(entry.key as String);
        final list = (entry.value as List)
            .map((e) => MessageEntity.fromMap(e))
            .toList();

        chatMessages[chatId] = list.obs;

        // 🔥 البحث عن الرسائل غير المقروءة وإضافتها للقائمة
        for (var msg in list) {
          // الشرط: ليست مني + (الحالة ليست read OR لم يتم تحديد الحالة)
          // ملاحظة: نعتمد هنا على أنك حفظت الحالة سابقاً
          if (!msg.isSender && msg.status != MessageStatus.read) {
            unreadMessageIds.add(msg.id);
          }
        }
      }
      print("🔔 Restored ${unreadMessageIds.length} unread messages.");
    }
  }

  String _normalizeJid(String jid) =>
      jid.contains('@') ? jid.split('@')[0] : jid;

  Future<void> loadMessages(String chatId) async {
    // [FIX] For group chats passed as full JID, use only the local part as key
    // so it matches what _addMessageToUi stores under
    if (chatId.contains('conference.')) {
      currentChatJid = chatId.split('@')[0];
    } else {
      currentChatJid = _normalizeJid(chatId);
    }

    if (!chatMessages.containsKey(currentChatJid)) {
      chatMessages[currentChatJid] = <MessageEntity>[].obs;
    }
    chatMessages.refresh();
  }

  void jumpToBottom() {
    if (scrollController.hasClients) {
      scrollController.jumpTo(scrollController.position.maxScrollExtent);
    }
  }

  void scrollToBottom() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void clearMessages(String chatId) {}

  // ✅ دالة جديدة لتنظيف كل شيء عند تسجيل الخروج
  void clearAllData() {
    print("🧹 Cleaning up ChatController data...");

    // 1. إيقاف الاستماع
    _messageSubscription?.cancel();

    // 2. تنظيف القوائم في الذاكرة
    chatMessages.clear();
    unreadMessageIds.clear();
    // الحل الأفضل: تفريغ المتغيرات في الذاكرة فقط، وعند الدخول مجدداً سيتم تحميل بيانات المستخدم الجديد
    chatMessages.clear();
    update();
  }

  @override
  void onClose() {
    textController.dispose();
    _messageSubscription?.cancel();
    super.onClose();
  }
}
