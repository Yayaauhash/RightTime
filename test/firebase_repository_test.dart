import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_peer_tutoring/models/demo_user.dart';
import 'package:campus_peer_tutoring/models/student_profile.dart';
import 'package:campus_peer_tutoring/repositories/profile_repository.dart';

void main() {
  test('profile and discovery record are written together', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = ProfileRepository(firestore);

    await repository.saveProfile(const StudentProfile(
      uid: 'student-1',
      email: 'student@example.edu',
      displayName: 'Ari Student',
      locationEnabled: true,
    ));

    final user = await firestore.collection('users').doc('student-1').get();
    final directory =
        await firestore.collection('directory').doc('student-1').get();

    expect(user.data()?['email'], 'student@example.edu');
    expect(directory.data()?['displayName'], 'Ari Student');
    expect(directory.data()?['locationEnabled'], isTrue);
  });

  test('custom occupation is saved to private and discovery profiles',
      () async {
    final firestore = FakeFirebaseFirestore();
    final repository = ProfileRepository(firestore);

    await repository.saveProfile(const StudentProfile(
      uid: 'student-1',
      displayName: 'Ari Student',
      occupation: 'other',
      customOccupation: 'Research assistant',
    ));

    final user = await firestore.collection('users').doc('student-1').get();
    final directory =
        await firestore.collection('directory').doc('student-1').get();
    expect(user.data()?['occupation'], 'other');
    expect(user.data()?['customOccupation'], 'Research assistant');
    expect(directory.data()?['occupation'], 'other');
    expect(directory.data()?['customOccupation'], 'Research assistant');
  });

  test('approximate location sharing can be enabled and cleared', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = ProfileRepository(firestore);
    await repository.saveProfile(const StudentProfile(
      uid: 'student-1',
      displayName: 'Ari Student',
    ));

    await repository.setApproximateLocation(
      'student-1',
      enabled: true,
      geohash: '9q8yy',
    );
    var directory =
        await firestore.collection('directory').doc('student-1').get();
    expect(directory.data()?['locationGeohash'], '9q8yy');
    expect(directory.data()?['locationSharingEnabled'], isTrue);

    await repository.setApproximateLocation('student-1', enabled: false);
    directory = await firestore.collection('directory').doc('student-1').get();
    expect(directory.data()?['locationGeohash'], '');
    expect(directory.data()?['locationSharingEnabled'], isFalse);
    expect(directory.data()?['locationEnabled'], isFalse);
    expect(directory.data()?['displayName'], 'Ari Student');
  });

  test('new accounts get a complete profile document', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = ProfileRepository(firestore);

    await repository.createInitialProfile(
      const DemoUser(uid: 'student-2', email: 'new@example.edu'),
    );

    final user = await firestore.collection('users').doc('student-2').get();
    final directory =
        await firestore.collection('directory').doc('student-2').get();

    expect(user.data()?['email'], 'new@example.edu');
    expect(user.data()?['createdAt'], isNotNull);
    expect(directory.data()?['locationEnabled'], isTrue);
    expect(directory.data()?['displayName'], 'Pengguna #studen');
    expect(directory.data()?['occupation'], 'student');
    expect(directory.data()?.containsKey('email'), isFalse);
  });
}
