import 'dart:convert'; // ✅ ضروري لفك تشفير JSON

enum MessageStatus { sending, sent, delivered, read, failed }

sealed class MessageContent {}

class TextContent extends MessageContent {
  final String text;
  TextContent(this.text);
}

class FileContent extends MessageContent {
  final String url;
  final String fileName;
  final String fileSize;
  FileContent({
    required this.url,
    required this.fileName,
    required this.fileSize,
  });
}

class VoiceContent extends MessageContent {
  final String url;
  final String duration;
  final bool isViewOnce;
  VoiceContent({
    required this.url,
    required this.duration,
    this.isViewOnce = false,
  });
}

class LocationContent extends MessageContent {
  final double latitude;
  final double longitude;
  LocationContent({required this.latitude, required this.longitude});
}

class PollContent extends MessageContent {
  final String question;
  final List<String> options;
  PollContent({required this.question, required this.options});
}

class ContactContent extends MessageContent {
  final String name;
  final String phone;
  ContactContent({required this.name, required this.phone});
}

class MessageEntity {
  final String id;
  final String sender;
  final String receiver;
  final String type;
  final MessageContent content;
  final DateTime time;
  final bool isSender;
  final MessageStatus status;
  final String senderName;

  MessageEntity({
    required this.id,
    required this.sender,
    required this.receiver,
    required this.type,
    required this.content,
    required this.time,
    required this.isSender,
    // this.status = MessageStatus.read, // the original
    this.status = MessageStatus.sending,
    this.senderName = '',
  });

  // ✅ 1. تحديث toMap ليحفظ تفاصيل الملفات كـ JSON
  Map<String, dynamic> toMap() {
    String body = '';

    if (content is TextContent) {
      body = (content as TextContent).text;
    } else if (content is FileContent) {
      // تحويل بيانات الملف إلى نص JSON للحفظ
      final file = content as FileContent;
      body = jsonEncode({
        'url': file.url,
        'name': file.fileName,
        'size': file.fileSize,
        'type': type,
        'duration': '00:00', // حقل احتياطي
      });
    } else if (content is VoiceContent) {
      final voice = content as VoiceContent;
      body = jsonEncode({
        'url': voice.url,
        'duration': voice.duration,
        'type': 'voice',
      });
    }

    return {
      'id': id,
      'sender': sender,
      'receiver': receiver,
      'type': type,
      'body': body,
      'time': time.millisecondsSinceEpoch,
      'isSender': isSender,
      'status': status.name,
      'senderName': senderName,
    };
  }

  // ✅✅✅ التعديل الجوهري: تحويل JSON إلى FileContent/VoiceContent
  factory MessageEntity.fromMap(Map<String, dynamic> map) {
    String rawBody =
        map['body']?.toString() ?? map['content']?.toString() ?? '';
    String type = map['type']?.toString() ?? 'text';
    MessageContent content;

    if (rawBody.trim().startsWith('{') && rawBody.trim().endsWith('}')) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(rawBody);

        String jsonType = decoded['type']?.toString() ?? '';
        String fileName = decoded['name']?.toString().toLowerCase() ?? '';
        String url = decoded['url']?.toString() ?? '';

        // ✅ تحسين اكتشاف الصوت: نفحص كل الاحتمالات الممكنة
        bool isVoice =
            jsonType == 'voice' ||
            type == 'voice' ||
            fileName.contains('voice_record') ||
            fileName.contains('audio') ||
            fileName.endsWith('.m4a') ||
            fileName.endsWith('.mp3') ||
            fileName.endsWith('.aac') ||
            fileName.endsWith('.opus') ||
            fileName.endsWith('.wav');

        if (isVoice) {
          type = 'voice'; // ✅ إجبار النوع
          content = VoiceContent(
            url: url,
            duration: decoded['duration'] ?? '00:00',
          );
        } else if (jsonType == 'image' || type == 'image') {
          type = 'image';
          content = FileContent(
            url: url,
            fileName: decoded['name'] ?? 'image.jpg',
            fileSize: decoded['size']?.toString() ?? '',
          );
        } else if (jsonType == 'file' || type == 'file') {
          type = 'file';
          content = FileContent(
            url: url,
            fileName: decoded['name'] ?? 'ملف',
            fileSize: decoded['size']?.toString() ?? '',
          );
        } else {
          // JSON نصي عادي
          content = TextContent(rawBody);
        }
      } catch (e) {
        // إذا فشل تحليل JSON، نعتبره نصاً عادياً
        content = TextContent(rawBody);
      }
    } else {
      content = TextContent(rawBody);
    }

    return MessageEntity(
      id: map['id']?.toString() ?? '',
      sender: map['sender']?.toString() ?? '',
      receiver: map['receiver']?.toString() ?? '',
      type: type, // ✅ نستخدم النوع المحدث
      content: content,
      time: map['time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              map['time'] is int ? map['time'] : 0,
            )
          : DateTime.now(),
      isSender: map['isSender'] == true,
      status: MessageStatus.read,
      senderName: map['senderName']?.toString() ?? '',       
    );
  }
}
