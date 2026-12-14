import 'package:cloud_firestore/cloud_firestore.dart';

class StudentProfile {
  const StudentProfile({
    required this.uid,
    required this.displayName,
    this.email = '',
    this.photoUrl = '',
    this.university = '',
    this.major = '',
    this.academicYear = '',
    this.occupation = 'student',
    this.customOccupation = '',
    this.bio = '',
    this.subjectsToTeach = const [],
    this.subjectsToLearn = const [],
    this.tutoringPreference = 'Online',
    this.locationEnabled = false,
    this.locationSharingEnabled = false,
    this.locationGeohash = '',
    this.updatedAt,
  });

  final String uid;
  final String displayName;
  final String email;
  final String photoUrl;
  final String university;
  final String major;
  final String academicYear;
  final String occupation;
  final String customOccupation;
  final String bio;
  final List<String> subjectsToTeach;
  final List<String> subjectsToLearn;
  final String tutoringPreference;
  final bool locationEnabled;
  final bool locationSharingEnabled;
  final String locationGeohash;
  final DateTime? updatedAt;

  factory StudentProfile.fromMap(String uid, Map<String, dynamic> data) {
    return StudentProfile(
      uid: uid,
      displayName: data['displayName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      photoUrl: data['photoUrl'] as String? ?? '',
      university: data['university'] as String? ?? '',
      major: data['major'] as String? ?? '',
      academicYear: data['academicYear'] as String? ?? '',
      occupation: data['occupation'] as String? ?? 'student',
      customOccupation: data['customOccupation'] as String? ?? '',
      bio: data['bio'] as String? ?? '',
      subjectsToTeach: List<String>.from(data['subjectsToTeach'] ?? const []),
      subjectsToLearn: List<String>.from(data['subjectsToLearn'] ?? const []),
      tutoringPreference: data['tutoringPreference'] as String? ?? 'Online',
      locationEnabled: data['locationEnabled'] as bool? ?? false,
      locationSharingEnabled: data['locationSharingEnabled'] as bool? ?? false,
      locationGeohash: data['locationGeohash'] as String? ?? '',
      updatedAt: _dateFrom(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'displayName': displayName.trim(),
        'email': email,
        'photoUrl': photoUrl,
        'university': university.trim(),
        'major': major.trim(),
        'academicYear': academicYear,
        'occupation': occupation,
        'customOccupation': customOccupation.trim(),
        'bio': bio.trim(),
        'subjectsToTeach': subjectsToTeach,
        'subjectsToLearn': subjectsToLearn,
        'tutoringPreference': tutoringPreference,
        'locationEnabled': locationEnabled,
        'locationSharingEnabled': locationSharingEnabled,
        'locationGeohash': locationGeohash,
        'updatedAt': DateTime.now().toIso8601String(),
      };

  static DateTime? _dateFrom(Object? value) {
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
