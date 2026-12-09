enum MessageStatus { pending, sent, failed }

class Message {
  final String id;
  final String clientId;
  final String groupId;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime sentAt;
  final MessageStatus status;

  const Message({
    required this.id,
    required this.clientId,
    required this.groupId,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.sentAt,
    required this.status,
  });

  Message copyWith({
    String? id,
    MessageStatus? status,
  }) {
    return Message(
      id: id ?? this.id,
      clientId: clientId,
      groupId: groupId,
      senderId: senderId,
      senderName: senderName,
      text: text,
      sentAt: sentAt,
      status: status ?? this.status,
    );
  }

  factory Message.fromMap(Map<String, dynamic> map, {String? docId}) {
    final rawDate = map['sentAt'];
    DateTime sentAt;
    if (rawDate is DateTime) {
      sentAt = rawDate;
    } else if (rawDate is String) {
      sentAt = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else {
      sentAt = DateTime.now();
    }

    final statusName = (map['status'] ?? 'sent') as String;
    final status = MessageStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => MessageStatus.sent,
    );

    return Message(
      id: docId ?? (map['id'] ?? map['clientId'] ?? '') as String,
      clientId: (map['clientId'] ?? '') as String,
      groupId: (map['groupId'] ?? '') as String,
      senderId: (map['senderId'] ?? '') as String,
      senderName: (map['senderName'] ?? '') as String,
      text: (map['text'] ?? '') as String,
      sentAt: sentAt,
      status: status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientId': clientId,
      'groupId': groupId,
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'sentAt': sentAt.toIso8601String(),
      'status': status.name,
    };
  }
}
