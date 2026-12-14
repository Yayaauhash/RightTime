import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/form_validators.dart';
import '../models/tutoring_request.dart';
import 'auth_repository.dart';

class RequestRepository {
  RequestRepository(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final AuthRepository _auth;
  String get _uid => _auth.currentUser!.uid;
  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection('tutoringRequests');

  Stream<List<TutoringRequest>> watchRequests() => _requests
      .where('participantIds', arrayContains: _uid)
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((document) =>
              TutoringRequest.fromMap(document.id, document.data()))
          .toList());

  Future<void> create({
    required String tutorId,
    required String subject,
    required String preferredTime,
    required String sessionFormat,
  }) async {
    final validationError = FormValidators.request(
      requesterId: _uid,
      tutorId: tutorId,
      subject: subject,
      preferredTime: preferredTime,
    );
    if (validationError != null) throw ArgumentError(validationError);
    if (!['Online', 'In person'].contains(sessionFormat)) {
      throw ArgumentError('Choose a supported meeting format.');
    }
    final participants = [_uid, tutorId]..sort();
    await _requests.add({
      'requesterId': _uid,
      'tutorId': tutorId,
      'participantIds': participants,
      'subject': subject.trim(),
      'preferredTime': preferredTime.trim(),
      'sessionFormat': sessionFormat,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateStatus(TutoringRequest request, String status) async {
    final reference = _requests.doc(request.id);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw ArgumentError('Session request not found.');
      final current = TutoringRequest.fromMap(
        snapshot.id,
        snapshot.data()!,
      );
      final incoming = current.tutorId == _uid;
      final validTransition = current.status == 'pending' &&
              incoming &&
              (status == 'accepted' || status == 'rejected') ||
          current.status == 'pending' &&
              current.requesterId == _uid &&
              status == 'cancelled' ||
          current.status == 'accepted' &&
              (current.requesterId == _uid || incoming) &&
              status == 'completed';
      if (!validTransition) {
        throw ArgumentError('That request status change is not allowed.');
      }
      transaction.update(reference, {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
