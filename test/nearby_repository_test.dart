import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_peer_tutoring/core/utils/geohash.dart';
import 'package:campus_peer_tutoring/repositories/auth_repository.dart';
import 'package:campus_peer_tutoring/repositories/nearby_repository.dart';
import 'package:campus_peer_tutoring/repositories/profile_repository.dart';

void main() {
  test('suggestions rank students by shared campus and study interests',
      () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('current').set({
      'uid': 'current',
      'university': 'Campus University',
      'major': 'Physics',
      'subjectsToLearn': ['Calculus'],
    });
    await firestore.collection('directory').doc('current').set({
      'uid': 'current',
      'displayName': 'Current student',
      'locationEnabled': true,
    });
    await firestore.collection('directory').doc('suggested').set({
      'uid': 'suggested',
      'displayName': 'Ari Student',
      'university': 'Campus University',
      'major': 'Physics',
      'subjectsToTeach': ['Calculus'],
      'locationEnabled': true,
    });
    await firestore.collection('directory').doc('other').set({
      'uid': 'other',
      'displayName': 'Budi Student',
      'university': 'Different University',
      'major': 'History',
      'locationEnabled': true,
    });
    await firestore.collection('directory').doc('hidden').set({
      'uid': 'hidden',
      'displayName': 'Hidden student',
      'locationEnabled': false,
    });

    final auth = AuthRepository(
      MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'current'),
      ),
    );
    await auth.restoreSession();
    final repository = NearbyRepository(ProfileRepository(firestore), auth);

    final suggestions = await repository.findSuggested();

    expect(suggestions.map((item) => item.profile.uid), ['suggested', 'other']);
    auth.dispose();
  });

  test(
      'GPS search filters unshared locations and sorts by approximate distance',
      () async {
    final firestore = FakeFirebaseFirestore();
    final origin = GeoHash.encode(37.7749, -122.4194, precision: 5);
    await firestore.collection('directory').doc('near').set({
      'uid': 'near',
      'displayName': 'Nearby student',
      'locationEnabled': true,
      'locationSharingEnabled': true,
      'locationGeohash': origin,
    });
    await firestore.collection('directory').doc('far').set({
      'uid': 'far',
      'displayName': 'Far student',
      'locationEnabled': true,
      'locationSharingEnabled': true,
      'locationGeohash': GeoHash.encode(40.7128, -74.0060, precision: 5),
    });
    await firestore.collection('directory').doc('hidden').set({
      'uid': 'hidden',
      'displayName': 'Hidden location',
      'locationEnabled': true,
      'locationSharingEnabled': false,
      'locationGeohash': '',
    });

    final auth = AuthRepository(
      MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'current'),
      ),
    );
    await auth.restoreSession();
    final repository = NearbyRepository(ProfileRepository(firestore), auth);

    final results = await repository.findNearby(
      latitude: 37.7749,
      longitude: -122.4194,
    );

    expect(results.map((result) => result.profile.uid), ['near', 'far']);
    expect(results.first.distanceKm, lessThan(results.last.distanceKm!));
    auth.dispose();
  });
}
