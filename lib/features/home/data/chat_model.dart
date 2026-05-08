// lib/features/home/data/chat_model.dart

class ChatModel {
  final String name;
  final String message;
  final String time;
  final bool isRead;
  final bool isPinned;
  final int? unreadCount;
  final String profileImage;
  final String status;
  final bool hasStory;
  final bool isStorySeen;
  final bool isSentByMe;

  // FIX: added isGroup so the UI can differentiate groups from normal chats
  // and sendMessage knows to use groupchat stanza type.
  final bool isGroup;

  // FIX: store the full room JID (e.g. mygroup@conference.domain) separately
  // so we always have the full JID for joining/sending, while 'name' is display-only.
  final String roomJid;

  ChatModel({
    required this.name,
    required this.message,
    required this.time,
    this.isRead = false,
    this.isPinned = false,
    this.unreadCount = 0,
    required this.profileImage,
    this.hasStory = false,
    this.isStorySeen = false,
    this.status = 'read',
    this.isSentByMe = false,
    this.isGroup = false,
    this.roomJid = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'message': message,
      'time': time,
      'isRead': isRead,
      'isPinned': isPinned,
      'unreadCount': unreadCount,
      'profileImage': profileImage,
      'hasStory': hasStory,
      'isStorySeen': isStorySeen,
      'status': status,
      'isSentByMe': isSentByMe,
      'isGroup': isGroup,
      'roomJid': roomJid,
    };
  }

  factory ChatModel.fromMap(Map<String, dynamic> json) {
    final name = json['name']?.toString() ?? 'مستخدم';
    // Auto-detect group from name if isGroup not stored yet (backward compat)
    final isGroup = json['isGroup'] == true ||
        json['isGroup'].toString() == 'true' ||
        name.contains('conference') ||
        name.contains('@conference');

    return ChatModel(
      name: name,
      message: json['message']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      isRead: json['isRead'] == true || json['isRead'].toString() == 'true',
      isPinned: json['isPinned'] == true || json['isPinned'].toString() == 'true',
      unreadCount: int.tryParse(json['unreadCount']?.toString() ?? '0') ?? 0,
      profileImage: json['profileImage']?.toString() ?? '',
      hasStory: json['hasStory'] == true,
      isStorySeen: json['isStorySeen'] == true,
      status: json['status']?.toString() ?? 'sent',
      isSentByMe: json['isSentByMe'] == true || json['isSentByMe'].toString() == 'true',
      isGroup: isGroup,
      roomJid: json['roomJid']?.toString() ?? '',
    );
  }
}