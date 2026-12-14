import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_peer_tutoring/repositories/auth_repository.dart';
import 'package:campus_peer_tutoring/repositories/righttime_repository.dart';

void main() {
  test('publishes a validated announcement with the signed-in author',
      () async {
    final firestore = FakeFirebaseFirestore();
    final auth = await _signedInAuth();
    final repository = RightTimeRepository(firestore, auth);

    final id = await repository.createAnnouncement(
      title: '  Jadwal kelas baru  ',
      details: '  Kelas dimulai pukul 09.00.  ',
    );
    final snapshot = await firestore.collection('announcements').doc(id).get();

    expect(snapshot.data(), containsPair('title', 'Jadwal kelas baru'));
    expect(
      snapshot.data(),
      containsPair('details', 'Kelas dimulai pukul 09.00.'),
    );
    expect(snapshot.data(), containsPair('category', 'Komunitas'));
    expect(snapshot.data(), containsPair('authorId', 'student-1'));
    expect(snapshot.data(), containsPair('status', 'published'));
    expect(snapshot.data(), containsPair('isImportant', false));
    expect(snapshot.data()?['createdAt'], isA<Timestamp>());

    auth.dispose();
  });

  test('rejects invalid announcement data before writing', () async {
    final firestore = FakeFirebaseFirestore();
    final auth = await _signedInAuth();
    final repository = RightTimeRepository(firestore, auth);

    await expectLater(
      repository.createAnnouncement(title: ' ', details: 'Detail'),
      throwsArgumentError,
    );
    await expectLater(
      repository.createAnnouncement(
        title: 'Judul',
        details: 'Detail',
        category: 'Semua',
      ),
      throwsArgumentError,
    );
    expect(
      (await firestore.collection('announcements').get()).docs,
      isEmpty,
    );

    auth.dispose();
  });

  test('saves and removes announcements under the signed-in user', () async {
    final firestore = FakeFirebaseFirestore();
    final auth = await _signedInAuth();
    final repository = RightTimeRepository(firestore, auth);

    await repository.setAnnouncementSaved(
      'announcement-1',
      isSaved: true,
    );
    var saved = await firestore
        .collection('users')
        .doc('student-1')
        .collection('savedAnnouncements')
        .doc('announcement-1')
        .get();
    expect(saved.data()?['announcementId'], 'announcement-1');
    expect(saved.data()?['savedAt'], isA<Timestamp>());

    await repository.setAnnouncementSaved(
      'announcement-1',
      isSaved: false,
    );
    saved = await firestore
        .collection('users')
        .doc('student-1')
        .collection('savedAnnouncements')
        .doc('announcement-1')
        .get();
    expect(saved.exists, isFalse);

    auth.dispose();
  });
}

Future<AuthRepository> _signedInAuth() async {
  final auth = AuthRepository(
    MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'student-1', email: 'student@example.com'),
    ),
  );
  await auth.restoreSession();
  return auth;
}
