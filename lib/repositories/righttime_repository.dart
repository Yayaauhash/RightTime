import 'package:cloud_firestore/cloud_firestore.dart';

import '../features/home/announcement.dart';
import 'auth_repository.dart';

class RightTimeRepository {
  RightTimeRepository(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final AuthRepository _auth;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Sign in to use RightTime.');
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _announcements =>
      _firestore.collection('announcements');

  CollectionReference<Map<String, dynamic>> get _savedAnnouncements =>
      _firestore.collection('users').doc(_uid).collection('savedAnnouncements');

  Stream<List<Announcement>> watchAnnouncements() => _announcements
      .where('status', isEqualTo: 'published')
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((document) => Announcement.fromMap(document.id, document.data()))
          .toList());

  Stream<Set<String>> watchSavedAnnouncementIds() =>
      _savedAnnouncements.limit(100).snapshots().map(
            (snapshot) => snapshot.docs.map((document) => document.id).toSet(),
          );

  Future<String> createAnnouncement({
    required String title,
    required String details,
    String category = 'Komunitas',
  }) async {
    final normalizedTitle = title.trim();
    final normalizedDetails = details.trim();
    if (normalizedTitle.isEmpty || normalizedTitle.length > 80) {
      throw ArgumentError('Judul harus berisi 1 sampai 80 karakter.');
    }
    if (normalizedDetails.isEmpty || normalizedDetails.length > 500) {
      throw ArgumentError('Detail harus berisi 1 sampai 500 karakter.');
    }
    if (!const ['Kampus', 'Komunitas', 'Pendidikan'].contains(category)) {
      throw ArgumentError('Pilih kategori informasi yang tersedia.');
    }

    final reference = _announcements.doc();
    await reference.set({
      'title': normalizedTitle,
      'details': normalizedDetails,
      'category': category,
      'authorId': _uid,
      'isImportant': false,
      'status': 'published',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return reference.id;
  }

  Future<void> setAnnouncementSaved(
    String announcementId, {
    required bool isSaved,
  }) async {
    final reference = _savedAnnouncements.doc(announcementId);
    if (isSaved) {
      await reference.set({
        'announcementId': announcementId,
        'savedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await reference.delete();
    }
  }
}
