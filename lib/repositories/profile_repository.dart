import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/demo_user.dart';
import '../models/student_profile.dart';

class ProfileRepository {
  ProfileRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');
  CollectionReference<Map<String, dynamic>> get _directory =>
      _firestore.collection('directory');

  Stream<StudentProfile?> watchProfile(String uid) =>
      _users.doc(uid).snapshots().map((snapshot) => snapshot.exists
          ? StudentProfile.fromMap(uid, snapshot.data()!)
          : null);

  Future<StudentProfile?> getProfile(String uid) async {
    final snapshot = await _users.doc(uid).get();
    return snapshot.exists
        ? StudentProfile.fromMap(uid, snapshot.data()!)
        : null;
  }

  Future<StudentProfile?> getPublicProfile(String uid) async {
    final snapshot = await _directory.doc(uid).get();
    return snapshot.exists
        ? StudentProfile.fromMap(uid, snapshot.data()!)
        : null;
  }

  Future<void> createInitialProfile(DemoUser user) async {
    if (await getProfile(user.uid) != null) return;
    final shortId = user.uid.length <= 6 ? user.uid : user.uid.substring(0, 6);
    await saveProfile(StudentProfile(
      uid: user.uid,
      displayName: 'Pengguna #$shortId',
      email: user.email,
      locationEnabled: true,
    ));
  }

  Future<void> saveProfile(StudentProfile profile) async {
    final userRef = _users.doc(profile.uid);
    final directoryRef = _directory.doc(profile.uid);
    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(userRef);
      final createdAt =
          existing.data()?['createdAt'] ?? FieldValue.serverTimestamp();
      final now = FieldValue.serverTimestamp();
      transaction
        ..set(userRef, {
          'uid': profile.uid,
          'displayName': profile.displayName.trim(),
          'email': profile.email,
          'photoUrl': profile.photoUrl,
          'university': profile.university.trim(),
          'major': profile.major.trim(),
          'academicYear': profile.academicYear,
          'occupation': profile.occupation,
          'customOccupation': profile.customOccupation.trim(),
          'bio': profile.bio.trim(),
          'subjectsToTeach': profile.subjectsToTeach,
          'subjectsToLearn': profile.subjectsToLearn,
          'tutoringPreference': profile.tutoringPreference,
          'locationEnabled': profile.locationEnabled,
          'locationSharingEnabled': profile.locationSharingEnabled,
          'locationGeohash': profile.locationGeohash,
          'createdAt': createdAt,
          'updatedAt': now,
        })
        ..set(directoryRef, {
          'uid': profile.uid,
          'displayName': profile.displayName.trim(),
          'photoUrl': profile.photoUrl,
          'university': profile.university.trim(),
          'major': profile.major.trim(),
          'academicYear': profile.academicYear,
          'occupation': profile.occupation,
          'customOccupation': profile.customOccupation.trim(),
          'bio': profile.bio.trim(),
          'subjectsToTeach': profile.subjectsToTeach,
          'subjectsToLearn': profile.subjectsToLearn,
          'tutoringPreference': profile.tutoringPreference,
          'locationEnabled': profile.locationEnabled,
          'locationSharingEnabled': profile.locationSharingEnabled,
          'locationGeohash':
              profile.locationSharingEnabled ? profile.locationGeohash : '',
          'updatedAt': now,
        });
    });
  }

  Future<void> setApproximateLocation(
    String uid, {
    required bool enabled,
    String geohash = '',
  }) async {
    final userData = <String, Object>{
      'uid': uid,
      'locationSharingEnabled': enabled,
      'locationGeohash': enabled ? geohash : '',
      'updatedAt': FieldValue.serverTimestamp(),
    };
    final directoryData = <String, Object>{
      'uid': uid,
      'locationEnabled': enabled,
      'locationSharingEnabled': enabled,
      'locationGeohash': enabled ? geohash : '',
      'updatedAt': FieldValue.serverTimestamp(),
    };
    userData['locationEnabled'] = enabled;

    final batch = _firestore.batch()
      ..set(_users.doc(uid), userData, SetOptions(merge: true))
      ..set(_directory.doc(uid), directoryData, SetOptions(merge: true));
    await batch.commit();
  }

  Stream<List<StudentProfile>> searchDirectory(String query) {
    final term = query.trim().toLowerCase();
    return _directory
        .where('locationEnabled', isEqualTo: true)
        .limit(100)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((document) =>
                StudentProfile.fromMap(document.id, document.data()))
            .where((profile) => _matches(profile, term))
            .toList());
  }

  bool _matches(StudentProfile profile, String term) {
    if (term.isEmpty) return true;
    return profile.displayName.toLowerCase().contains(term) ||
        profile.university.toLowerCase().contains(term) ||
        profile.major.toLowerCase().contains(term) ||
        profile.subjectsToTeach
            .any((subject) => subject.toLowerCase().contains(term)) ||
        profile.subjectsToLearn
            .any((subject) => subject.toLowerCase().contains(term));
  }
}
