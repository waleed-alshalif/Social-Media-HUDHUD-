
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../domain/entities/message.dart';
import '../../../core/server_config.dart';

class ChatRemoteDataSource {
  final http.Client client;

  ChatRemoteDataSource(this.client);

  Future<List<MessageEntity>> fetchMessages(String chatId) async {
    print('🌐 [REMOTE] Fetching messages from archive for: $chatId');
    
    final response = await client.get(
      Uri.parse('${ServerConfig.openfireRestApi}/archive?with=$chatId'),
      headers: {
        'Authorization': 'secret ${ServerConfig.openfireApiToken}',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    print('📡 [REMOTE] Archive response status: ${response.statusCode}');
    print('📦 [REMOTE] Archive response body: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('✅ [REMOTE] Successfully fetched archive data');
      
      final messages = _parseArchiveResponse(data, chatId);
      return messages;
    } 
    else if (response.statusCode == 401 || response.statusCode == 404) {
      print('ℹ️ [REMOTE] No messages found in archive for: $chatId');
      return [];
    } 
    else {
      print('❌ [REMOTE] Archive fetch failed: ${response.body}');
      return [];
    }
  }

  // ⚠️ أصلح دالة تحليل الاستجابة
  List<MessageEntity> _parseArchiveResponse(dynamic data, String chatId) {
    final messages = <MessageEntity>[];
    
    try {
      print('🔍 [REMOTE] Parsing archive response, type: ${data.runtimeType}');
      
      if (data is Map) {
        print('🗺️ [REMOTE] Data is Map, keys: ${data.keys}');
        
        // إذا كان هناك حقل 'message' يحتوي على القائمة
        if (data.containsKey('message') && data['message'] is List) {
          final messageList = data['message'] as List;
          print('📨 [REMOTE] Found message list with ${messageList.length} items');
          
          for (final msg in messageList) {
            try {
              final message = _parseSingleMessage(msg, chatId);
              if (message != null) {
                messages.add(message);
              }
            } catch (e) {
              print('❌ [REMOTE] Error parsing individual message: $e');
            }
          }
        }
        // إذا كان هناك حقل 'result' يحتوي على القائمة (هيكل بديل)
        else if (data.containsKey('result') && data['result'] is List) {
          final messageList = data['result'] as List;
          print('📨 [REMOTE] Found result list with ${messageList.length} items');
          
          for (final msg in messageList) {
            try {
              final message = _parseSingleMessage(msg, chatId);
              if (message != null) {
                messages.add(message);
              }
            } catch (e) {
              print('❌ [REMOTE] Error parsing individual message: $e');
            }
          }
        }
        // إذا كان هناك حقل 'chat' يحتوي على القائمة
        else if (data.containsKey('chat') && data['chat'] is List) {
          final messageList = data['chat'] as List;
          print('📨 [REMOTE] Found chat list with ${messageList.length} items');
          
          for (final msg in messageList) {
            try {
              final message = _parseSingleMessage(msg, chatId);
              if (message != null) {
                messages.add(message);
              }
            } catch (e) {
              print('❌ [REMOTE] Error parsing individual message: $e');
            }
          }
        }
        // إذا كانت البيانات في المفتاح الأساسي مباشرة
        else {
          print('🔍 [REMOTE] Searching for list in map values...');
          for (final key in data.keys) {
            final value = data[key];
            if (value is List) {
              print('📨 [REMOTE] Found list in key: $key with ${value.length} items');
              
              for (final msg in value) {
                try {
                  final message = _parseSingleMessage(msg, chatId);
                  if (message != null) {
                    messages.add(message);
                  }
                } catch (e) {
                  print('❌ [REMOTE] Error parsing individual message: $e');
                }
              }
              break; // توقف بعد العثور على أول قائمة
            }
          }
        }
      }
      // إذا كانت البيانات مباشرة في قائمة
      else if (data is List) {
        print('📋 [REMOTE] Data is direct List with ${data.length} items');
        
        for (final msg in data) {
          try {
            final message = _parseSingleMessage(msg, chatId);
            if (message != null) {
              messages.add(message);
            }
          } catch (e) {
            print('❌ [REMOTE] Error parsing individual message: $e');
          }
        }
      }
      else {
        print('❓ [REMOTE] Unknown data structure: ${data.runtimeType}');
      }
    } catch (e) {
      print('❌ [REMOTE] Error parsing archive response: $e');
    }
    
    print('📊 [REMOTE] Parsed ${messages.length} messages from archive');
    return messages;
  }

  // ⚠️ أضف دالة مساعدة لتحليل رسالة واحدة
  MessageEntity? _parseSingleMessage(dynamic msg, String chatId) {
    try {
      if (msg is! Map) {
        print('❓ [REMOTE] Message is not a Map: ${msg.runtimeType}');
        return null;
      }

      final messageMap = msg as Map;
      
      // طباعة هيكل الرسالة للتحقق
      print('🔍 [REMOTE] Message structure - keys: ${messageMap.keys}');
      
      // استخراج البيانات بطرق مختلفة (لتغطية هياكل مختلفة)
      final id = messageMap['id']?.toString() ?? 
                messageMap['stanzaId']?.toString() ?? 
                DateTime.now().millisecondsSinceEpoch.toString();
      
      final from = messageMap['from']?.toString() ?? 
                  messageMap['sender']?.toString() ?? 
                  messageMap['with']?.toString() ?? 
                  'unknown';
      
      final to = messageMap['to']?.toString() ?? 
                messageMap['receiver']?.toString() ?? 
                chatId;
      
      final body = messageMap['body']?.toString() ?? 
                  messageMap['content']?.toString() ?? 
                  messageMap['text']?.toString() ?? 
                  '';
      
      final timestamp = messageMap['timestamp']?.toString() ?? 
                       messageMap['time']?.toString() ?? 
                       messageMap['date']?.toString() ?? 
                       DateTime.now().toString();
      
      // إذا لم يكن هناك محتوى، تخطى هذه الرسالة
      if (body.isEmpty) {
        print('ℹ️ [REMOTE] Skipping message with empty body');
        return null;
      }

      final message = MessageEntity(
        id: id,
        sender: from,
        receiver: to,
        type: 'text',
        content: TextContent(body),
        time: DateTime.tryParse(timestamp) ?? DateTime.now(),
        isSender: from == ServerConfig.currentUser,
      );
      
      print('✅ [REMOTE] Parsed message: $from -> $to: $body');
      return message;
      
    } catch (e) {
      print('❌ [REMOTE] Error parsing single message: $e');
      return null;
    }
  }

  Future<void> sendMessage(MessageEntity message) async {
    print('⚠️ [REMOTE] REST API send not used for real-time messages');
    return;
  }
}