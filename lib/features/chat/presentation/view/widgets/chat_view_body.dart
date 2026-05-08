// lib/features/chat/presentation/view/widgets/chat_view_body.dart

// import 'dart:convert'; // ✅ ضروري لتحويل الملفات
// import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hudhud/controllers/chat_controller.dart';
import 'package:hudhud/domain/entities/message.dart';
import 'package:hudhud/features/chat/presentation/view/widgets/app_bar_chat_view.dart';
import 'package:hudhud/features/chat/presentation/view/widgets/input_message_chat_view.dart';
import 'package:hudhud/core/widgets/background_shapes.dart';
import 'package:hudhud/features/home/data/chat_model.dart';

// ✅ استيراد المكونات المفصولة
import 'package:hudhud/features/chat/presentation/view/widgets/chat_separators.dart';
import 'package:hudhud/features/chat/presentation/view/widgets/chat_scroll_button.dart';
import 'package:hudhud/features/chat/presentation/view/widgets/chat_message_item.dart';

class ChatViewBody extends StatefulWidget {
  final ChatModel chatApp;
  final MessageEntity? chat;
  const ChatViewBody({super.key, required this.chatApp, this.chat});

  @override
  State<ChatViewBody> createState() => _ChatViewBodyState();
}

class _ChatViewBodyState extends State<ChatViewBody> {
  final TextEditingController _controller = TextEditingController();
  late ChatController chatController;
  // String? _currentChatId;

  bool _initialScrollDone = false;
  String? _sessionFirstUnreadId;

  static final Map<String, double> _savedScrollPositions = {};
  final Map<String, GlobalObjectKey> _unreadMessageKeys = {};
  final GlobalKey _inputKey = GlobalKey();

  // Add this helper to _ChatViewBodyState:
  String get _chatKey {
    // For groups, use the roomJid local part as the storage key
    // since that's what _addMessageToUi uses (_normalizeJid)
    if (widget.chatApp.isGroup && widget.chatApp.roomJid.isNotEmpty) {
      return widget.chatApp.roomJid.split('@')[0]; // e.g. "new_group_19365"
    }
    return widget.chatApp.name; // for p2p, name IS the key
  }

  @override
  void initState() {
    super.initState();
    chatController = Get.find<ChatController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMessagesForChat();
    });
    // _loadMessagesForChat();
  }

  void _loadMessagesForChat() {
    // التأكد من وجود ChatModel
    final chatId = _chatKey;

    if (chatId.isNotEmpty) {
      chatController.loadMessages(chatId);

      // ✅ 1. نلتقط مكان أول رسالة غير مقروءة (Snapshot)
      _calculateFirstUnreadId(chatId);

      // ✅ 2. نطلب تصفير العداد بعد انتهاء بناء الواجهة
      // استخدام addPostFrameCallback يمنع الأخطاء أثناء البناء
      WidgetsBinding.instance.addPostFrameCallback((_) {
        chatController.markChatAsRead(chatId);
      });
    }
  }

  // ✅ الدالة الجديدة لحساب مكان الفاصل
  void _calculateFirstUnreadId(String chatId) {
    // 1. التأكد من وجود رسائل
    if (chatController.chatMessages.containsKey(chatId)) {
      final msgs = chatController.chatMessages[chatId]!;

      // 2. تصفية الرسائل: نأخذ فقط (الواردة) و (الموجودة في قائمة غير المقروء)
      final unreadMsgs = msgs
          .where(
            (m) =>
                !m.isSender && chatController.unreadMessageIds.contains(m.id),
          )
          .toList();

      if (unreadMsgs.isNotEmpty) {
        // 3. الترتيب: نريد "أقدم" رسالة زمنياً
        // بما أن DateTime compareTo يرتب (الأقدم -> الأحدث)
        // فإن unreadMsgs.first ستكون هي الأقدم
        unreadMsgs.sort((a, b) => a.time.compareTo(b.time));

        setState(() {
          _sessionFirstUnreadId = unreadMsgs.first.id;
        });

        print(
          "📍 Separator set above OLD message: $_sessionFirstUnreadId time: ${unreadMsgs.first.time}",
        );
      } else {
        _sessionFirstUnreadId = null;
      }
    }
  }

  void _checkUnreadMessagesVisibility() {
    final keysToCheck = Map<String, GlobalObjectKey>.from(_unreadMessageKeys);
    keysToCheck.removeWhere(
      (id, key) => !chatController.unreadMessageIds.contains(id),
    );

    if (keysToCheck.isEmpty) return;

    final double screenHeight = MediaQuery.of(context).size.height;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final double inputHeight = 90.0;
    final double visibilityThreshold = screenHeight - bottomInset - inputHeight;

    for (var entry in keysToCheck.entries) {
      final String msgId = entry.key;
      final GlobalObjectKey key = entry.value;

      if (key.currentContext != null) {
        final RenderBox? box =
            key.currentContext!.findRenderObject() as RenderBox?;
        if (box != null) {
          final Offset position = box.localToGlobal(Offset.zero);
          final double itemBottomY = position.dy + box.size.height;

          if (itemBottomY < visibilityThreshold + 20) {
            chatController.markMessageAsSeen(msgId, widget.chatApp.name);
            _unreadMessageKeys.remove(msgId);
          }
        }
      }
    }
  }

  void _calculateInitialScrollPosition(List<MessageEntity> messages) {
    if (_initialScrollDone || messages.isEmpty) return;

    final firstUnreadIndex = messages.indexWhere(
      (msg) =>
          !msg.isSender && chatController.unreadMessageIds.contains(msg.id),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !chatController.scrollController.hasClients) return;

      // بما أن القائمة معكوسة (reverse: true):
      // الاندكس 0 هو أحدث رسالة (في الأسفل - offset 0.0)
      // الاندكس الأكبر هو أقدم رسالة (في الأعلى - maxScrollExtent)

      if (firstUnreadIndex != -1) {
        _sessionFirstUnreadId = messages[firstUnreadIndex].id;

        // حساب المسافة: كلما زاد الاندكس، زادت المسافة عن الأسفل
        // المعادلة بسيطة: رقم الرسالة × ارتفاع تقريبي
        double targetOffset = (firstUnreadIndex * 75.0);

        chatController.scrollController.jumpTo(targetOffset);
        _savedScrollPositions.remove(widget.chatApp.name);
      } else if (_savedScrollPositions.containsKey(widget.chatApp.name)) {
        // استعادة الموقع المحفوظ
        final saved = _savedScrollPositions[widget.chatApp.name]!;
        chatController.scrollController.jumpTo(saved);
      } else {
        // ✅✅✅ الحل لمشكلة التمرير:
        // الوضع الافتراضي هو الذهاب للأسفل تماماً، وهو الآن 0.0
        chatController.scrollController.jumpTo(0.0);
      }

      setState(() {
        _initialScrollDone = true;
      });
    });
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    // [FIX] For groups use roomJid as receiver so sendMessage finds it in storage
    final String receiver =
        widget.chatApp.isGroup && widget.chatApp.roomJid.isNotEmpty
        ? widget.chatApp.roomJid
        : widget.chatApp.name;

    final message = MessageEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: chatController.currentUser,
      receiver: receiver,
      type: 'text',
      content: TextContent(text),
      time: DateTime.now(),
      isSender: true,
    );

    chatController.sendMessage(message);
    _controller.clear();
    _scrollToBottom();
  }

  // ✅ التعديل الجوهري: إرسال الصوت كملف (FileContent) لتجاوز خطأ النوع
  // ✅ الدالة الصحيحة والنهائية
  void _handleAttachmentSent(String type, dynamic content) {
    print("🔔 ChatViewBody: Received attachment: $type");

    // هذا السطر هو الوحيد المطلوب!
    // الكونترولر سيقوم بالرفع لـ Openfire ثم الإرسال
    chatController.sendAttachment(type, content);

    // تحريك الشاشة للأسفل لجمالية الواجهة
    _scrollToBottom();
  }

  void _handleScrollButtonAction() {
    final messages = chatController.chatMessages[widget.chatApp.name] ?? [];
    final firstUnreadIndex = messages.indexWhere(
      (msg) =>
          !msg.isSender && chatController.unreadMessageIds.contains(msg.id),
    );

    if (firstUnreadIndex != -1) {
      _scrollToIndex(firstUnreadIndex);
    } else {
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (chatController.scrollController.hasClients) {
        try {
          chatController.scrollController.animateTo(
            // 0.0,
            chatController.scrollController.position.minScrollExtent,
            // chatController.scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        } catch (e) {
          print("⚠️ Scroll Error ignored: $e");
        }
      }
    });
  }

  void _scrollToIndex(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (chatController.scrollController.hasClients) {
        double offset =
            (index * 75.0) - (MediaQuery.of(context).size.height / 3);
        final maxScroll =
            chatController.scrollController.position.maxScrollExtent;
        if (offset < 0) offset = 0;
        if (offset > maxScroll) offset = maxScroll;

        chatController.scrollController.animateTo(
          offset,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          const Positioned.fill(child: BackgroundShapes()),

          Column(
            children: [
              AppBarChatView(chat: widget.chatApp),
              const SizedBox(height: 10),

              Expanded(
                child: Obx(() {
                  final messages =
                      chatController.chatMessages[_chatKey]?.toList() ?? [];
                  print(
                    "👀 ChatViewBody Obx: Found ${messages.length} messages for ${_chatKey}",
                  );
                  messages.sort((a, b) => b.time.compareTo(a.time));

                  if (!_initialScrollDone && messages.isNotEmpty) {
                    _calculateInitialScrollPosition(messages);
                  }

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _checkUnreadMessagesVisibility();
                  });

                  return NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification is ScrollUpdateNotification) {
                        _checkUnreadMessagesVisibility();
                      }

                      if (notification is ScrollEndNotification) {
                        if (chatController.scrollController.hasClients) {
                          _savedScrollPositions[widget.chatApp.name] =
                              chatController.scrollController.offset;
                        }
                        _checkUnreadMessagesVisibility();
                      }
                      return false;
                    },
                    child: ListView.builder(
                      key: PageStorageKey('chat_list_${widget.chatApp.name}'),
                      controller: chatController.scrollController,
                      reverse: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];

                        // ---------------------------------------------
                        // 1️⃣ منطق التاريخ (Date Separator)
                        // ---------------------------------------------
                        bool showDate = false;

                        // في القائمة المعكوسة: index == length-1 هي الرسالة الأقدم (في الأعلى)
                        if (index == messages.length - 1) {
                          showDate = true;
                        } else {
                          // نقارن بالرسالة التي تليها في القائمة (الأقدم زمنياً)
                          final nextMsg = messages[index + 1];
                          if (!_isSameDay(nextMsg.time, msg.time)) {
                            showDate = true;
                          }
                        }

                        // ---------------------------------------------
                        // 2️⃣ منطق فاصل الرسائل غير المقروءة (Unread Separator)
                        // ---------------------------------------------
                        bool showUnreadSeparator = false;

                        // ✅✅ التعديل الجوهري:
                        // بدلاً من فحص الحالة الحية (التي يتم تصفيرها)، نفحص المتغير الذي حفظناه عند الدخول
                        if (_sessionFirstUnreadId != null &&
                            msg.id == _sessionFirstUnreadId) {
                          showUnreadSeparator = true;
                        }

                        // ---------------------------------------------
                        // 3️⃣ تتبع مفاتيح العناصر (للنزول إليها لاحقاً)
                        // ---------------------------------------------
                        // هنا يمكننا استخدام شرط بسيط: هل هذه الرسالة هي بداية غير المقروء؟
                        if (showUnreadSeparator) {
                          if (!_unreadMessageKeys.containsKey(msg.id)) {
                            _unreadMessageKeys[msg.id] = GlobalObjectKey(
                              msg.id,
                            );
                          }
                        }

                        return Column(
                          children: [
                            // التاريخ
                            if (showDate) DateSeparator(date: msg.time),

                            // فاصل الرسائل غير المقروءة (سيظهر الآن بثبات)
                            if (showUnreadSeparator)
                              const UnreadMessagesSeparator(),

                            Container(
                              key: showUnreadSeparator
                                  ? _unreadMessageKeys[msg.id]
                                  : null,
                              child: ChatMessageItem(message: msg),
                            ),
                          ],
                        );
                      },
                    ),
                  );
                }),
              ),

              InputMessageChatView(
                key: _inputKey,
                controller: _controller,
                onSend: _sendMessage,
                onAttachmentSent: _handleAttachmentSent,
              ),
            ],
          ),

          Positioned(
            bottom: 100,
            right: 20,
            child: ChatScrollButton(onPressed: _handleScrollButtonAction),
          ),
        ],
      ),
    );
  }

  @override
  void didUpdateWidget(covariant ChatViewBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chatApp.name != widget.chatApp.name) {
      if (chatController.scrollController.hasClients) {
        // [FIX] save by display name (unique per chat in navigation)
        _savedScrollPositions[oldWidget.chatApp.name] =
            chatController.scrollController.offset;
      }
      _loadMessagesForChat();
    }
  }

  @override
  void dispose() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (chatController.scrollController.hasClients) {
      _savedScrollPositions[widget.chatApp.name] =
          chatController.scrollController.offset;
    }
    _controller.dispose();
    if (_chatKey.isNotEmpty) {
      chatController.markChatAsRead(_chatKey); // [FIX] use storage key
    }
    chatController.currentChatJid = '';
    super.dispose();
  }
}
