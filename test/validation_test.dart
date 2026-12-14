import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_peer_tutoring/models/chat_message.dart';
import 'package:campus_peer_tutoring/models/tutoring_request.dart';
import 'package:campus_peer_tutoring/models/student_profile.dart';
import 'package:campus_peer_tutoring/core/utils/form_validators.dart';
import 'package:campus_peer_tutoring/core/utils/geohash.dart';

void main() {
  group('Firestore model parsing', () {
    test('student profile handles optional fields and missing arrays', () {
      final profile =
          StudentProfile.fromMap('student-1', {'displayName': 'Ari'});
      expect(profile.uid, 'student-1');
      expect(profile.displayName, 'Ari');
      expect(profile.subjectsToTeach, isEmpty);
      expect(profile.locationEnabled, isFalse);
    });

    test('Firestore timestamps are converted to Dart dates', () {
      final date = DateTime.utc(2025, 5, 12);
      final timestamp = Timestamp.fromDate(date);
      final profile = StudentProfile.fromMap('student-1', {
        'displayName': 'Ari',
        'updatedAt': timestamp,
      });
      final message = ChatMessage.fromMap('message-1', {
        'senderId': 'student-1',
        'text': 'Hello',
        'createdAt': timestamp,
      });

      expect(profile.updatedAt?.toUtc(), date);
      expect(message.createdAt?.toUtc(), date);
    });

    test('message model preserves sender and text', () {
      final message = ChatMessage.fromMap('message-1', {
        'senderId': 'student-1',
        'text': 'Can we review calculus?',
      });
      expect(message.id, 'message-1');
      expect(message.senderId, 'student-1');
      expect(message.text, 'Can we review calculus?');
    });

    test('tutoring request defaults missing status to pending', () {
      final request = TutoringRequest.fromMap('request-1', {
        'requesterId': 'student-1',
        'tutorId': 'student-2',
        'subject': 'Biology',
      });
      expect(request.status, 'pending');
      expect(request.sessionFormat, 'Online');
    });
  });

  group('input validation', () {
    test('validates email and password', () {
      expect(FormValidators.email('student@example.edu'), isNull);
      expect(FormValidators.email('bad-address'), isNotNull);
      expect(FormValidators.password('123456'), isNull);
      expect(FormValidators.password('123'), isNotNull);
    });

    test('rejects incomplete and self-directed tutoring requests', () {
      expect(
          FormValidators.request(
            requesterId: 'student-1',
            tutorId: 'student-2',
            subject: 'Chemistry',
            preferredTime: 'Thursday afternoon',
          ),
          isNull);
      expect(
          FormValidators.request(
            requesterId: 'student-1',
            tutorId: 'student-1',
            subject: 'Chemistry',
            preferredTime: 'Thursday afternoon',
          ),
          isNotNull);
    });
  });

  test('geohash encoder uses standard base32 geohash output', () {
    expect(GeoHash.encode(57.64911, 10.40744, precision: 11), 'u4pruydqqvj');
  });

  test('geohash center and distance use the shared coarse location', () {
    final hash = GeoHash.encode(37.7749, -122.4194, precision: 5);
    final center = GeoHash.decodeCenter(hash);

    expect(center, isNotNull);
    expect(GeoHash.distanceToHashKm(37.7749, -122.4194, hash), lessThan(5));
    expect(
      GeoHash.distanceToHashKm(48.8566, 2.3522, hash),
      greaterThan(8000),
    );
    expect(GeoHash.decodeCenter('invalid'), isNull);
  });
}
