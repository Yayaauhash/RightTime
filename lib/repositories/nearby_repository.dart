import '../models/student_profile.dart';
import '../core/utils/geohash.dart';
import 'auth_repository.dart';
import 'profile_repository.dart';

class NearbyStudent {
  const NearbyStudent(this.profile, {this.distanceKm});
  final StudentProfile profile;
  final double? distanceKm;
}

class NearbyRepository {
  NearbyRepository(this._profiles, this._auth);

  final ProfileRepository _profiles;
  final AuthRepository _auth;

  Future<List<NearbyStudent>> findSuggested() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Sign in to view suggested profiles.');
    }

    final currentProfile = await _profiles.getProfile(uid);
    final profiles = await _profiles.searchDirectory('').first;
    final ranked = profiles
        .where((profile) => profile.uid != uid)
        .map((profile) => (
              profile: profile,
              score: _recommendationScore(currentProfile, profile),
            ))
        .toList()
      ..sort((first, second) {
        final scoreOrder = second.score.compareTo(first.score);
        if (scoreOrder != 0) return scoreOrder;
        return first.profile.displayName
            .toLowerCase()
            .compareTo(second.profile.displayName.toLowerCase());
      });

    return ranked.take(5).map((entry) => NearbyStudent(entry.profile)).toList();
  }

  Future<List<NearbyStudent>> findNearby({
    String subject = '',
    String query = '',
    String university = '',
    String preference = '',
    double? latitude,
    double? longitude,
  }) async {
    final profiles = await _profiles.searchDirectory('').first;
    final results = <NearbyStudent>[];
    final useDistance = latitude != null && longitude != null;
    for (final profile in profiles) {
      if (profile.uid == _auth.currentUser?.uid) continue;
      if (useDistance &&
          (!profile.locationSharingEnabled ||
              profile.locationGeohash.isEmpty)) {
        continue;
      }
      if (query.isNotEmpty && !_matches(profile, query)) continue;
      if (subject.isNotEmpty &&
          !profile.subjectsToTeach.any(
              (item) => item.toLowerCase().contains(subject.toLowerCase()))) {
        continue;
      }
      if (university.isNotEmpty &&
          !profile.university
              .toLowerCase()
              .contains(university.toLowerCase())) {
        continue;
      }
      if (preference.isNotEmpty && profile.tutoringPreference != preference) {
        continue;
      }
      final distance = useDistance
          ? GeoHash.distanceToHashKm(
              latitude,
              longitude,
              profile.locationGeohash,
            )
          : null;
      if (useDistance && distance == null) continue;
      results.add(NearbyStudent(profile, distanceKm: distance));
    }
    if (useDistance) {
      results.sort(
          (first, second) => first.distanceKm!.compareTo(second.distanceKm!));
    }
    return results;
  }

  int _recommendationScore(
    StudentProfile? current,
    StudentProfile candidate,
  ) {
    if (current == null) return 0;

    var score = 0;
    if (_sameNonEmpty(current.university, candidate.university)) score += 3;
    if (_sameNonEmpty(current.major, candidate.major)) score += 2;
    if (_sharesSubject(current.subjectsToLearn, candidate.subjectsToTeach)) {
      score += 3;
    }
    if (_sharesSubject(current.subjectsToTeach, candidate.subjectsToLearn)) {
      score += 1;
    }
    return score;
  }

  bool _sameNonEmpty(String first, String second) =>
      first.trim().isNotEmpty &&
      first.trim().toLowerCase() == second.trim().toLowerCase();

  bool _sharesSubject(List<String> first, List<String> second) {
    final subjects = second.map((value) => value.trim().toLowerCase()).toSet();
    return first.any((value) => subjects.contains(value.trim().toLowerCase()));
  }

  bool _matches(StudentProfile profile, String query) {
    final term = query.toLowerCase();
    return profile.displayName.toLowerCase().contains(term) ||
        profile.university.toLowerCase().contains(term) ||
        profile.major.toLowerCase().contains(term) ||
        profile.subjectsToTeach
            .any((value) => value.toLowerCase().contains(term)) ||
        profile.subjectsToLearn
            .any((value) => value.toLowerCase().contains(term));
  }
}
