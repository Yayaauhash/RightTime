import 'package:cloud_firestore/cloud_firestore.dart';

class TutoringRequest {
  const TutoringRequest({
    required this.id,
    required this.requesterId,
    required this.tutorId,
    required this.subject,
    required this.preferredTime,
    required this.sessionFormat,
    required this.status,
    this.createdAt,
  });

  final String id;
  final String requesterId;
  final String tutorId;
  final String subject;
  final String preferredTime;
  final String sessionFormat;
  final String status;
  final DateTime? createdAt;

  factory TutoringRequest.fromMap(String id, Map<String, dynamic> data) =>
      TutoringRequest(
        id: id,
        requesterId: data['requesterId'] as String? ?? '',
        tutorId: data['tutorId'] as String? ?? '',
        subject: data['subject'] as String? ?? '',
        preferredTime: data['preferredTime'] as String? ?? '',
        sessionFormat: data['sessionFormat'] as String? ?? 'Online',
        status: data['status'] as String? ?? 'pending',
        createdAt: data['createdAt'] is String
            ? DateTime.tryParse(data['createdAt'] as String)
            : _dateFrom(data['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'requesterId': requesterId,
        'tutorId': tutorId,
        'subject': subject,
        'preferredTime': preferredTime,
        'sessionFormat': sessionFormat,
        'status': status,
        'createdAt': createdAt?.toIso8601String(),
      };

  static DateTime? _dateFrom(Object? value) {
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    return null;
  }
}
