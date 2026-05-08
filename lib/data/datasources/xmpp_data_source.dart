// lib/data/datasources/xmpp_data_source.dart

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/material.dart';
import 'package:hudhud/core/Service/encryption_service.dart';
import 'package:xmpp_stone/xmpp_stone.dart' as xmpp;
import 'package:path/path.dart' as p;
import 'package:mime/mime.dart';

import '../../core/Service/xmpp_service.dart';
import '../../core/server_config.dart';
import '../../domain/entities/message.dart';
import '../../domain/entities/user.dart';

class XmppDataSource {
  final XmppService xmppService;
  final EncryptionService encryptionService;
  final StreamController<MessageEntity> _messageController =
      StreamController.broadcast();
  final Dio _dio = Dio();
  StreamSubscription? _stanzaSubscription;

  Stream<MessageEntity> get onMessageReceived => _messageController.stream;

  XmppDataSource({required this.xmppService, required this.encryptionService}) {
    _setupDioSecurity();
  }
  // Sanitize room name: keep only lowercase ASCII letters, numbers, hyphens.
  // Arabic display name is stored separately in ChatModel.name.
  String _sanitizeRoomName(String displayName) {
    // Try to keep ASCII letters/numbers/underscores
    String ascii = displayName
        .trim()
        .toLowerCase()
        .replaceAll(' ', '_')
        .replaceAll(RegExp(r'[^a-z0-9_\-]'), '');

    // If nothing usable survived (e.g. pure Arabic), use a timestamp-based name
    if (ascii.replaceAll('_', '').isEmpty) {
      ascii = 'group';
    }

    // Append short timestamp to guarantee uniqueness across rooms
    final String suffix = (DateTime.now().millisecondsSinceEpoch % 100000)
        .toString();
    return ascii + '_' + suffix; // e.g. "group_12345" or "test_group_12345"
  }

  void _setupDioSecurity() {
    (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      return client;
    };
  }

  xmpp.Connection get connection {
    if (xmppService.connection == null) {
      throw Exception('NotConnected: Connection is null');
    }
    return xmppService.connection!;
  }

  void listenToMessages() {
    _stanzaSubscription?.cancel();
    if (xmppService.connection == null) return;

    _stanzaSubscription = connection.inStanzasStream.listen((
      xmpp.AbstractStanza? stanza,
    ) async {
      try {
        // ← wrap everything
        if (stanza is xmpp.MessageStanza) {
          if (stanza.type == xmpp.MessageStanzaType.ERROR) return;

          bool isInvite = false;
          String? roomJid = stanza.fromJid?.userAtDomain;
          String inviteDisplayName = '';

          for (var child in stanza.children) {
            if (child.name == 'x' &&
                child.getAttribute('xmlns')?.value ==
                    'http://jabber.org/protocol/muc#user') {
              for (var grandChild in child.children) {
                if (grandChild.name == 'invite') {
                  isInvite = true;
                  for (var gc in grandChild.children) {
                    if (gc.name == 'reason') {
                      final raw = gc.textValue ?? '';
                      if (raw.startsWith('name:')) {
                        inviteDisplayName = raw.substring(5);
                      }
                    }
                  }
                  break;
                }
              }
            }
          }

          if (isInvite && roomJid != null) {
            print(
              "📨 [MUC] INVITATION DETECTED from $roomJid"
              " displayName='$inviteDisplayName'",
            );

            final String displayName = inviteDisplayName.isNotEmpty
                ? inviteDisplayName
                : roomJid.split('@')[0];

            final inviteMsg = MessageEntity(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              sender: roomJid,
              receiver: ServerConfig.currentUser,
              type: 'group_invite',
              content: TextContent('name:$displayName'),
              time: DateTime.now(),
              isSender: false,
              status: MessageStatus.read,
            );
            _messageController.add(inviteMsg);
            return;
          }

          final message = await _mapStanzaToEntity(stanza);
          if (message != null) {
            _messageController.add(message);
          }
        }
      } catch (e, stack) {
        // ← catch so one bad stanza never kills the whole listener
        print("❌ listenToMessages error (stanza dropped): $e");
        print(stack);
      }
    });
  }

  Future<void> sendMessage({
    required String toJid,
    required String body,
    required String type,
  }) async {
    final String id = DateTime.now().millisecondsSinceEpoch.toString();
    final stanzaType = type == 'groupchat'
        ? xmpp.MessageStanzaType.GROUPCHAT
        : xmpp.MessageStanzaType.CHAT;

    // ── Encrypt for 1-to-1 only (groups handled separately later) ──
    String outBody = body.replaceAll('\n', '\\n');
    if (type != 'groupchat') {
      final peerUsername = toJid.contains('@') ? toJid.split('@')[0] : toJid;
      final encrypted = await encryptionService.encryptForUser(
        outBody,
        peerUsername,
      );
      outBody = encrypted;
    }

    final stanza = xmpp.MessageStanza(id, stanzaType);
    stanza.toJid = xmpp.Jid.fromFullJid(toJid);
    stanza.fromJid = connection.fullJid;
    stanza.body = outBody;

    try {
      connection.writeStanza(stanza);
    } catch (e) {
      throw Exception('SocketError');
    }
  }
  // ==========================================
  // ✅ دوال المجموعات (MUC - Multi User Chat)
  // ==========================================

  Future<bool> createRoom(
    String roomNameOrDisplayName, {
    String displayName = '',
  }) async {
    // [FIX] added displayName param
    try {
      final String mucService = 'conference.' + ServerConfig.xmppDomain;
      final bool alreadySanitized = RegExp(
        r'^[a-z0-9_-]+$',
      ).hasMatch(roomNameOrDisplayName);
      final String safeRoomName = alreadySanitized
          ? roomNameOrDisplayName
          : _sanitizeRoomName(roomNameOrDisplayName);
      final String roomJid = safeRoomName + '@' + mucService;
      final String myNick = ServerConfig.currentUser.split('@')[0];
      final String fullJidStr = roomJid + '/' + myNick;

      final String presenceXml =
          '<presence to="$fullJidStr">'
          '<x xmlns="http://jabber.org/protocol/muc"/>'
          '</presence>';
      connection.write(presenceXml);
      print('[MUC] Creating room: $roomJid as $myNick');

      final bool joined = await _waitForRoomJoin(roomJid, myNick);
      if (!joined) {
        print('❌ Room join timed out');
        return false;
      }

      // [FIX] Pass Arabic display name so Openfire shows it correctly
      final String nameToSet = displayName.isNotEmpty
          ? displayName
          : roomNameOrDisplayName;
      return await _configureRoom(roomJid, displayName: nameToSet);
    } catch (e) {
      print('Error creating room: $e');
      return false;
    }
  }

  void joinRoom(String roomJid) {
    try {
      final String myNick = ServerConfig.currentUser.split('@')[0];
      final String bare = roomJid.contains('/')
          ? roomJid.split('/')[0]
          : roomJid;
      final String fullJidStr = bare + '/' + myNick;

      // [FIX] Write raw XML to preserve /nickname
      final String presenceXml =
          '<presence to="$fullJidStr">'
          '<x xmlns="http://jabber.org/protocol/muc"/>'
          '</presence>';
      connection.write(presenceXml);
      print('[MUC] Joining: $fullJidStr');
    } catch (e) {
      print('Error joining room: $e');
    }
  }

  // [NEW] Wait for the server to echo our own presence back, confirming we joined
  Future<bool> _waitForRoomJoin(String roomJid, String myNick) async {
    final completer = Completer<bool>();
    StreamSubscription? sub;

    sub = connection.inStanzasStream.listen((stanza) {
      if (stanza is xmpp.PresenceStanza) {
        final from = stanza.fromJid?.fullJid ?? '';
        // Server echoes: room@conference.domain/ournick  with no type="error"
        if (from.startsWith(roomJid) &&
            from.contains('/$myNick') &&
            stanza.type != 'error') {
          sub?.cancel();
          if (!completer.isCompleted) completer.complete(true);
        }
      }
    });

    // Timeout after 8 seconds
    Future.delayed(const Duration(seconds: 8), () {
      sub?.cancel();
      if (!completer.isCompleted) completer.complete(false);
    });

    return completer.future;
  }

  // 2. تهيئة الغرفة (قبول الإعدادات الافتراضية)
  Future<bool> _configureRoom(String roomJid, {String displayName = ''}) async {
    try {
      final iq = xmpp.IqStanza(
        'config_${DateTime.now().millisecondsSinceEpoch}',
        xmpp.IqStanzaType.SET,
      );
      iq.toJid = xmpp.Jid.fromFullJid(roomJid);

      final query = xmpp.XmppElement();
      query.name = 'query';
      query.addAttribute(
        xmpp.XmppAttribute('xmlns', 'http://jabber.org/protocol/muc#owner'),
      );

      final x = xmpp.XmppElement();
      x.name = 'x';
      x.addAttribute(xmpp.XmppAttribute('xmlns', 'jabber:x:data'));
      x.addAttribute(xmpp.XmppAttribute('type', 'submit'));

      // [FIX] Set the human-readable room name in Openfire
      if (displayName.isNotEmpty) {
        final field = xmpp.XmppElement();
        field.name = 'field';
        field.addAttribute(
          xmpp.XmppAttribute('var', 'muc#roomconfig_roomname'),
        );
        final value = xmpp.XmppElement();
        value.name = 'value';
        value.textValue = displayName;
        field.addChild(value);
        x.addChild(field);
      }

      query.addChild(x);
      iq.addChild(query);
      connection.writeStanza(iq);
      print("⚙️ [MUC] Room configured: $roomJid name='$displayName'");
      return true;
    } catch (e) {
      print("❌ Error configuring room: $e");
      return false;
    }
  }

  // [FIX] displayName is now passed so it travels inside <reason> to the
  // invited user. The receiver reads it back and shows it as the group name.
  Future<void> inviteUsersToRoom(
    String roomJid,
    List<String> userJids, {
    String displayName = '',
  }) async {
    for (String userJid in userJids) {
      final msg = xmpp.MessageStanza(
        'invite_${DateTime.now().millisecondsSinceEpoch}',
        xmpp.MessageStanzaType.NORMAL,
      );
      msg.toJid = xmpp.Jid.fromFullJid(roomJid);

      final x = xmpp.XmppElement();
      x.name = 'x';
      x.addAttribute(
        xmpp.XmppAttribute('xmlns', 'http://jabber.org/protocol/muc#user'),
      );

      final invite = xmpp.XmppElement();
      invite.name = 'invite';

      String fullUserJid = userJid.contains('@')
          ? userJid
          : '$userJid@${ServerConfig.xmppDomain}';
      invite.addAttribute(xmpp.XmppAttribute('to', fullUserJid));

      final reason = xmpp.XmppElement();
      reason.name = 'reason';
      // [FIX] Embed display name so invitee shows correct group name.
      // Format: "name:<displayName>"
      reason.textValue = displayName.isNotEmpty
          ? 'name:$displayName'
          : 'Join my new group!';
      invite.addChild(reason);

      x.addChild(invite);
      msg.addChild(x);

      connection.writeStanza(msg);
      print("📨 [MUC] Invited $fullUserJid to $roomJid (name: $displayName)");
    }
  }

  Future<Map<String, String>?> requestUploadSlot(String filePath) async {
    final completer = Completer<Map<String, String>?>();
    final file = File(filePath);
    if (!file.existsSync()) return null;

    final size = await file.length();
    final filename = p.basename(filePath);
    final mimeType = lookupMimeType(filePath) ?? 'application/octet-stream';

    final uploadServiceJid = xmpp.Jid.fromFullJid(
      'httpfileupload.${ServerConfig.xmppDomain}',
    );
    final id = 'upload_${DateTime.now().millisecondsSinceEpoch}';

    final iq = xmpp.IqStanza(id, xmpp.IqStanzaType.GET);
    iq.toJid = uploadServiceJid;
    iq.fromJid = connection.fullJid;

    final request = xmpp.XmppElement();
    request.name = 'request';
    request.addAttribute(xmpp.XmppAttribute('xmlns', 'urn:xmpp:http:upload:0'));
    request.addAttribute(xmpp.XmppAttribute('filename', filename));
    request.addAttribute(xmpp.XmppAttribute('size', size.toString()));
    request.addAttribute(xmpp.XmppAttribute('content-type', mimeType));

    iq.addChild(request);

    StreamSubscription? subscription;
    subscription = connection.inStanzasStream.listen((stanza) {
      if (stanza != null && stanza.id == id) {
        // ✅ التصحيح هنا: التحقق من النوع أولاً قبل قراءة type
        if (stanza is xmpp.IqStanza) {
          if (stanza.type == xmpp.IqStanzaType.RESULT) {
            subscription?.cancel();
            completer.complete(_parseSlotResponse(stanza));
          } else if (stanza.type == xmpp.IqStanzaType.ERROR) {
            subscription?.cancel();
            print("❌ Server refused upload slot");
            completer.complete(null);
          }
        }
      }
    });

    connection.writeStanza(iq);

    Future.delayed(const Duration(seconds: 10), () {
      if (!completer.isCompleted) {
        subscription?.cancel();
        completer.complete(null);
      }
    });

    return completer.future;
  }

  Future<List<UserEntity>> searchUsersXmpp(String queryText) async {
    if (queryText.isEmpty) return [];
    final completer = Completer<List<UserEntity>>();

    try {
      final searchServiceJid = xmpp.Jid.fromFullJid(
        'search.${ServerConfig.xmppDomain}',
      );
      final String id = 'search_${DateTime.now().millisecondsSinceEpoch}';
      final iqStanza = xmpp.IqStanza(id, xmpp.IqStanzaType.SET);
      iqStanza.toJid = searchServiceJid;
      iqStanza.fromJid = connection.fullJid;

      final queryElement = xmpp.XmppElement();
      queryElement.name = 'query';
      queryElement.addAttribute(
        xmpp.XmppAttribute('xmlns', 'jabber:iq:search'),
      );
      final nickElement = xmpp.XmppElement();
      nickElement.name = 'nick';
      nickElement.textValue = queryText;
      queryElement.addChild(nickElement);
      iqStanza.addChild(queryElement);

      StreamSubscription? subscription;
      subscription = connection.inStanzasStream.listen((stanza) {
        // ✅ التصحيح هنا أيضاً: التأكد من النوع قبل استخدام type
        if (stanza != null && stanza.id == id && stanza is xmpp.IqStanza) {
          subscription?.cancel();
          if (stanza.type == xmpp.IqStanzaType.RESULT) {
            completer.complete(_parseSearchResult(stanza));
          } else {
            completer.complete([]);
          }
        }
      });
      connection.writeStanza(iqStanza);
    } catch (e) {
      return [];
    }
    return completer.future;
  }

  Future<MessageEntity?> _mapStanzaToEntity(xmpp.MessageStanza stanza) async {
    try {
      final fromBare = stanza.fromJid?.userAtDomain ?? 'Unknown';

      String senderId;
      String chatRoomId;

      if (stanza.type == xmpp.MessageStanzaType.GROUPCHAT) {
        chatRoomId = fromBare;
        senderId = stanza.fromJid?.resource ?? fromBare;
        final myNick = ServerConfig.currentUser.split('@')[0];
        if (senderId == myNick) return null;
      } else {
        final cleanFrom = fromBare.contains('/')
            ? fromBare.split('/')[0]
            : fromBare;
        senderId = cleanFrom.contains('@')
            ? cleanFrom.split('@')[0]
            : cleanFrom;
        chatRoomId = fromBare;
      }

      final String rawBody = (stanza.body ?? '').replaceAll('\\n', '\n');
      if (rawBody.isEmpty) return null;

      // ── Decrypt — if anything goes wrong, fall back to rawBody ──────────
      String body = rawBody;
      if (stanza.type != xmpp.MessageStanzaType.GROUPCHAT) {
        try {
          body = await encryptionService
              .decryptFromUser(rawBody, senderId)
              .timeout(const Duration(seconds: 5));
        } catch (e) {
          debugPrint('⚠️ Decrypt failed for $senderId, showing raw: $e');
          body = rawBody; // ← always deliver the message
        }
      }

      MessageContent content;
      String messageType = stanza.type == xmpp.MessageStanzaType.GROUPCHAT
          ? 'groupchat'
          : 'text';

      if (body.startsWith('{') && body.contains('"type"')) {
        try {
          final Map<String, dynamic> json = jsonDecode(body);
          final String attachType = json['type'] ?? '';
          final String url = json['url'] ?? '';
          final String name = json['name'] ?? 'file';
          final String size = json['size'] ?? '';
          final String duration = json['duration'] ?? '00:00';

          if (attachType == 'voice') {
            content = VoiceContent(url: url, duration: duration);
            messageType = 'voice';
          } else if (attachType == 'image') {
            content = FileContent(url: url, fileName: name, fileSize: size);
            messageType = 'image';
          } else if (attachType == 'file') {
            content = FileContent(url: url, fileName: name, fileSize: size);
            messageType = 'file';
          } else {
            content = TextContent(body);
          }
        } catch (_) {
          content = TextContent(body);
        }
      } else {
        content = TextContent(body);
      }

      return MessageEntity(
        id: stanza.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        sender: stanza.type == xmpp.MessageStanzaType.GROUPCHAT
            ? chatRoomId
            : senderId,
        receiver: ServerConfig.currentUser,
        type: messageType,
        content: content,
        time: DateTime.now(),
        isSender: false,
        status: MessageStatus.sent,
        senderName: stanza.type == xmpp.MessageStanzaType.GROUPCHAT
            ? senderId
            : '',
      );
    } catch (e) {
      print("❌ Error mapping stanza: $e");
      return null;
    }
  }

  Future<bool> uploadFileToOpenfire(String filePath, String putUrl) async {
    try {
      final file = File(filePath);
      final len = await file.length();
      final mimeType = lookupMimeType(filePath) ?? 'application/octet-stream';

      await _dio.put(
        putUrl,
        data: file.openRead(),
        options: Options(
          headers: {
            Headers.contentLengthHeader: len,
            Headers.contentTypeHeader: mimeType,
          },
        ),
      );
      return true;
    } catch (e) {
      print('❌ Dio Upload Error: $e');
      return false;
    }
  }

  // ✅ الدالة الناقصة: تحليل رد السيرفر للحصول على روابط الرفع
  Map<String, String>? _parseSlotResponse(xmpp.AbstractStanza stanza) {
    try {
      final slot = stanza.children.firstWhere((e) => e.name == 'slot');
      final putElement = slot.children.firstWhere((e) => e.name == 'put');
      final getElement = slot.children.firstWhere((e) => e.name == 'get');

      return {
        'putUrl': putElement.getAttribute('url')?.value ?? '',
        'getUrl': getElement.getAttribute('url')?.value ?? '',
      };
    } catch (e) {
      print("❌ Error parsing slot: $e");
      return null;
    }
  }

  // ✅ الدالة الناقصة: تحليل نتائج البحث وتحويلها لقائمة مستخدمين
  List<UserEntity> _parseSearchResult(xmpp.AbstractStanza stanza) {
    List<UserEntity> users = [];
    try {
      xmpp.XmppElement? query;
      // البحث عن عنصر query في الرد
      for (var child in stanza.children) {
        if (child.name == 'query') {
          query = child;
          break;
        }
      }

      if (query != null) {
        // المرور على كل عنصر item (مستخدم) في النتائج
        for (var item in query.children) {
          if (item.name == 'item') {
            String jid = '';
            // استخراج JID من الخصائص
            for (var attr in item.attributes) {
              if (attr.name == 'jid') {
                jid = attr.value ?? '';
                break;
              }
            }

            // استخراج الاسم (Nick/Name) من الأبناء
            String name = '';
            for (var child in item.children) {
              if (child.name == 'nick' || child.name == 'name') {
                name = child.textValue ?? '';
              }
            }

            // إضافة المستخدم للقائمة إذا كان الـ JID موجوداً
            if (jid.isNotEmpty) {
              users.add(
                UserEntity(
                  username: jid.split('@')[0], // اسم المستخدم بدون الدومين
                  name: name.isNotEmpty
                      ? name
                      : jid.split('@')[0], // الاسم الظاهر
                  avatar: '', // يمكن تطويرها لاحقاً لجلب الصورة
                ),
              );
            }
          }
        }
      }
    } catch (e) {
      print('❌ Error parsing search result: $e');
    }
    return users;
  }
}
