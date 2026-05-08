// import 'dart:async';
// import 'package:hudhud/data/datasources/xmpp_data_source.dart';

// enum MessageType { text, file }

// class MessageModel {
//   final String from;
//   final String? body;
//   final String? fileUrl;
//   final MessageType type;

//   MessageModel({required this.from, this.body, this.fileUrl, required this.type});
// }

// class XmppChatService {
//   final XmppDataSource xmppDataSource;
//   final StreamController<MessageModel> _messageStreamController = StreamController.broadcast();
//   Stream<MessageModel> get messages => _messageStreamController.stream;

//   XmppChatService({required this.xmppDataSource}) {
//     xmppDataSource.messages.listen((msg) {
//       _messageStreamController.add(MessageModel(
//         from: msg.from,
//         body: msg.body,
//         fileUrl: msg.fileUrl,
//         type: msg.fileUrl != null ? MessageType.file : MessageType.text,
//       ));
//     });
//   }

//   void sendText(String receiverJid, String text) {
//     xmppDataSource.sendTextMessage(receiverJid, text);
//   }

//   void sendFile(String receiverJid, String filePath) {
//     xmppDataSource.sendFileMessage(receiverJid, filePath);
//   }

//   void dispose() {
//     _messageStreamController.close();
//   }
// }
