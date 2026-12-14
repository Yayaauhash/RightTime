import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    this.type = 'text',
    this.mediaPath,
    this.createdAt,
  });

  final String id;
  final String senderId;
  final String text;
  final String type;
  final String? mediaPath;
  final DateTime? createdAt;

  factory ChatMessage.fromMap(String id, Map<String, dynamic> data) =>
      ChatMessage(
        id: id,
        senderId: data['senderId'] as String? ?? '',
        text: data['text'] as String? ?? '',
        type: data['type'] is String ? data['type'] as String : 'text',
        mediaPath:
            data['mediaPath'] is String ? data['mediaPath'] as String : null,
        createdAt: data['createdAt'] is String
            ? DateTime.tryParse(data['createdAt'] as String)
            : _dateFrom(data['createdAt']),
      );

  static DateTime? _dateFrom(Object? value) {
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    return null;
  }
}
