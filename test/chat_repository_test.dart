import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_peer_tutoring/repositories/auth_repository.dart';
import 'package:campus_peer_tutoring/repositories/chat_repository.dart';

void main() {
  test('creates an information group with the signed-in user included once',
      () async {
    final auth = AuthRepository(
      MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'student-1', email: 'student@example.com'),
      ),
    );
    await auth.restoreSession();
    final firestore = FakeFirebaseFirestore();
    final repository = ChatRepository(firestore, auth);

    final id = await repository.createGroup(
      name: 'Study group',
      memberIds: ['student-1', 'student-2'],
    );
    final group = await firestore.collection('conversations').doc(id).get();

    expect(group.data()?['name'], 'Study group');
    expect(group.data()?['type'], 'group');
    expect(group.data()?['participantIds'], ['student-1', 'student-2']);

    auth.dispose();
  });

  test('rejects a group without another member', () async {
    final auth = AuthRepository(
      MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'student-1', email: 'student@example.com'),
      ),
    );
    await auth.restoreSession();
    final repository = ChatRepository(FakeFirebaseFirestore(), auth);

    await expectLater(
      repository.createGroup(name: 'Solo', memberIds: const []),
      throwsArgumentError,
    );

    auth.dispose();
  });

  test('sends an image message with a conversation-scoped media path',
      () async {
    final firestore = FakeFirebaseFirestore();
    final auth = await _authFor('student-1');
    final repository = ChatRepository(firestore, auth);
    const conversationId = 'student-1_student-2';
    await firestore.collection('conversations').doc(conversationId).set({
      'participantIds': ['student-1', 'student-2'],
      'type': 'direct',
    });

    await repository.sendMediaMessage(
      conversationId: conversationId,
      type: 'image',
      storagePath: '$conversationId/student-1/photo.jpg',
    );

    final messages = await firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .get();
    expect(messages.docs, hasLength(1));
    expect(messages.docs.single.data(), containsPair('type', 'image'));
    expect(
      messages.docs.single.data(),
      containsPair('mediaPath', '$conversationId/student-1/photo.jpg'),
    );
    expect(messages.docs.single.data()['senderId'], 'student-1');
    expect(
      (await firestore.collection('conversations').doc(conversationId).get())
          .data()?['lastMessage'],
      'Photo message',
    );

    auth.dispose();
  });

  test('rejects media paths outside the sender conversation folder', () async {
    final auth = await _authFor('student-1');
    final repository = ChatRepository(FakeFirebaseFirestore(), auth);

    await expectLater(
      repository.sendMediaMessage(
        conversationId: 'student-1_student-2',
        type: 'audio',
        storagePath: 'another-conversation/student-1/voice.m4a',
      ),
      throwsArgumentError,
    );

    auth.dispose();
  });

  test('lets another signed-in user join a supplied information group',
      () async {
    final firestore = FakeFirebaseFirestore();
    final firstAuth = await _authFor('student-1');
    final firstRepository = ChatRepository(firestore, firstAuth);
    final groupId = await firstRepository.joinAvailableGroup(
      ChatRepository.availableGroups.first.id,
    );

    final secondAuth = await _authFor('student-2');
    final secondRepository = ChatRepository(firestore, secondAuth);
    await secondRepository.joinAvailableGroup(groupId);

    final group =
        await firestore.collection('conversations').doc(groupId).get();
    expect(group.data()?['isPublic'], isTrue);
    expect(group.data()?['participantIds'], ['student-1', 'student-2']);

    firstAuth.dispose();
    secondAuth.dispose();
  });
}

Future<AuthRepository> _authFor(String uid) async {
  final auth = AuthRepository(
    MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: uid, email: '$uid@example.com'),
    ),
  );
  await auth.restoreSession();
  return auth;
}
