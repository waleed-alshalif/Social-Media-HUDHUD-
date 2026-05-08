

import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:xmpp_stone/xmpp_stone.dart' as xmpp;

import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';
import '../../../core/server_config.dart';
import '../../../core/Service/xmpp_service.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;
  final XmppService xmppService;
  final Map<String, StreamController<MessageEntity>> _streamControllers = {};

  ChatRepositoryImpl({
    required this.remoteDataSource,
    required this.xmppService,
  }) {
    // الاستماع للرسائل الواردة عندما يكون الاتصال متاحاً
    _initializeXmppListener();
  }

  void _initializeXmppListener() {
    // انتظر حتى يكون الاتصال جاهزاً ثم استمع للرسائل
    if (xmppService.connection != null) {
      xmppService.connection!.inStanzasStream.listen(_handleXmppStanza);
    } else {
      // إعادة المحاولة بعد فترة إذا لم يكن الاتصال جاهزاً بعد
      Future.delayed(const Duration(seconds: 2), () {
        if (xmppService.connection != null) {
          xmppService.connection!.inStanzasStream.listen(_handleXmppStanza);
        }
      });
    }
  }

  // --- استقبال الرسائل ---
  void _handleXmppStanza(xmpp.AbstractStanza? stanza) {
    if (stanza == null || !(stanza is xmpp.MessageStanza) || stanza.body == null) return;

    final from = stanza.fromJid?.userAtDomain ?? '';
    final to = stanza.toJid?.userAtDomain ?? '';
    if (from.isEmpty || to.isEmpty) return;

    print('📨 [XMPP] Received message from: $from to: $to');

    MessageEntity msg;
    try {
      final Map<String, dynamic> data = jsonDecode(stanza.body!);

      msg = MessageEntity(
        id: stanza.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        sender: from,
        receiver: to,
        type: data['type'],
        content: FileContent(
          url: data['url'],
          fileName: data['fileName'],
          fileSize: data['fileSize'],
        ),
        time: DateTime.now(),
        isSender: from == ServerConfig.currentUser,
      );
    } catch (_) {
      // نص عادي
      msg = MessageEntity(
        id: stanza.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        sender: from,
        receiver: to,
        type: 'text',
        content: TextContent(stanza.body!),
        time: DateTime.now(),
        isSender: from == ServerConfig.currentUser,
      );
    }

    final chatId = to == ServerConfig.currentUser ? from : to;
    _streamControllers.putIfAbsent(chatId, () => StreamController<MessageEntity>.broadcast());
    _streamControllers[chatId]!.add(msg);
    
    print('✅ [XMPP] Message processed for chat: $chatId');
  }

  // --- جلب الرسائل من الأرشيف ---
  @override
  Future<List<MessageEntity>> getMessages(String chatId) async {
    print('📨 [REPOSITORY] Loading messages for: $chatId');
    try {
      return await remoteDataSource.fetchMessages(chatId);
    } catch (e) {
      print('❌ [REPOSITORY] Failed to load messages: $e');
      return []; // إرجاع قائمة فارغة بدلاً من throw exception
    }
  }

  // --- إرسال الرسائل ---
  @override
  Future<void> sendMessage(MessageEntity message) async {
    print('🚀 [REPOSITORY] Starting message send process');
    print('👤 Receiver: ${message.receiver}');
    print('📧 Sender: ${ServerConfig.currentUser}');
    print('🔗 XMPP Connected: ${xmppService.connection != null}');

    // ⚠️ استخدم XMPP فقط - لا حاجة لـ REST API للإرسال الفوري
    // await remoteDataSource.sendMessage(message);

    if (xmppService.connection == null) {
      print('❌ [XMPP] No connection available');
      throw Exception('لا يوجد اتصال XMPP نشط');
    }

    String messageBody;

    if (message.content is TextContent) {
      messageBody = (message.content as TextContent).text;
      print('📝 [XMPP] Sending text message: $messageBody');
    } else if (message.content is FileContent) {
      final content = message.content as FileContent;
      final payload = {
        'type': message.type,
        'url': content.url,
        'fileName': content.fileName,
        'fileSize': content.fileSize,
      };
      messageBody = jsonEncode(payload);
      print('📎 [XMPP] Sending file message');
    } else {
      print('❌ [XMPP] Unsupported content type');
      return;
    }

    // تأكد من تنسيق JID الصحيح
    final senderJid = ServerConfig.currentUser;
    final receiverJid = '${message.receiver}@${ServerConfig.xmppDomain}';
    
    print('🎯 [XMPP] From: $senderJid');
    print('🎯 [XMPP] To: $receiverJid');

    final stanzaId = DateTime.now().millisecondsSinceEpoch.toString();
    final messageStanza = xmpp.MessageStanza(stanzaId, xmpp.MessageStanzaType.CHAT);
    messageStanza.toJid = xmpp.Jid.fromFullJid(receiverJid);
    messageStanza.fromJid = xmpp.Jid.fromFullJid(senderJid);
    messageStanza.body = messageBody;

    try {
      xmppService.connection!.writeStanza(messageStanza);
      print('✅ [XMPP] Message sent successfully via XMPP');
      
      // إضافة الرسالة للقائمة المحلية فوراً
      _addMessageToLocalStream(message);
      
    } catch (e) {
      print('❌ [XMPP] Failed to send via XMPP: $e');
      throw Exception('فشل في إرسال الرسالة عبر XMPP: $e');
    }
  }

  // إضافة الرسالة للقائمة المحلية
  void _addMessageToLocalStream(MessageEntity message) {
    final chatId = message.receiver;
    _streamControllers.putIfAbsent(chatId, () => StreamController<MessageEntity>.broadcast());
    _streamControllers[chatId]!.add(message);
    print('💾 [REPOSITORY] Message added to local stream for: $chatId');
  }

  // --- رفع الملفات ---
  Future<String> _uploadFile(File file) async {
    print('📤 [REPOSITORY] Uploading file: ${file.path}');
    
    final uploadUrl = Uri.parse('https://api.yourserver.com/upload');
    final request = http.MultipartRequest('POST', uploadUrl);
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    
    try {
      final response = await request.send();
      
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final fileUrl = jsonDecode(responseBody)['url'];
        print('✅ [REPOSITORY] File uploaded successfully: $fileUrl');
        return fileUrl;
      } else {
        print('❌ [REPOSITORY] File upload failed with status: ${response.statusCode}');
        throw Exception('Failed to upload file: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [REPOSITORY] File upload error: $e');
      throw Exception('Failed to upload file: $e');
    }
  }

  @override
  Stream<MessageEntity> incomingMessages(String chatId) {
    print('🎧 [REPOSITORY] Setting up message stream for: $chatId');
    _streamControllers.putIfAbsent(chatId, () => StreamController<MessageEntity>.broadcast());
    return _streamControllers[chatId]!.stream;
  }

  void disposeStream(String chatId) {
    print('🗑️ [REPOSITORY] Disposing stream for: $chatId');
    _streamControllers[chatId]?.close();
    _streamControllers.remove(chatId);
  }

  void disposeAllStreams() {
    print('🧹 [REPOSITORY] Disposing all streams');
    for (var controller in _streamControllers.values) {
      controller.close();
    }
    _streamControllers.clear();
  }

  // دالة لفحص حالة الاتصال
  bool get isConnected => xmppService.connection != null;
  
  // دالة لإعادة تهيئة المستمع
  void reinitializeListener() {
    print('🔄 [REPOSITORY] Reinitializing XMPP listener');
    _initializeXmppListener();
  }
}