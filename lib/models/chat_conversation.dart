import 'package:cloud_firestore/cloud_firestore.dart';

class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.participantIds,
    this.lastMessage = '',
    this.lastMessageAt,
    this.name = '',
    this.type = 'direct',
  });

  final String id;
  final List<String> participantIds;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final String name;
  final String type;

  factory ChatConversation.fromMap(Map<String, dynamic> data) =>
      ChatConversation(
        id: data['id'] as String? ?? '',
        participantIds: List<String>.from(data['participantIds'] ?? const []),
        lastMessage: data['lastMessage'] as String? ?? '',
        lastMessageAt: data['lastMessageAt'] is String
            ? DateTime.tryParse(data['lastMessageAt'] as String)
            : _dateFrom(data['lastMessageAt']),
        name: data['name'] as String? ?? '',
        type: data['type'] as String? ?? 'direct',
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'participantIds': participantIds,
        'lastMessage': lastMessage,
        'lastMessageAt': lastMessageAt?.toIso8601String(),
        'name': name,
        'type': type,
      };

  static DateTime? _dateFrom(Object? value) {
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    return null;
  }
}
