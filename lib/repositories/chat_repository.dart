import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_conversation.dart';
import '../models/chat_message.dart';
import 'auth_repository.dart';

class ChatRepository {
  ChatRepository(this._firestore, this._auth);

  static const availableGroups =
      <({String id, String name, String description})>[
    (
      id: 'public-campus-info',
      name: 'Informasi Umum',
      description: 'Berbagi informasi dan kabar bermanfaat.',
    ),
    (
      id: 'public-study-help',
      name: 'Tanya Jawab',
      description: 'Ajukan pertanyaan dan berbagi jawaban.',
    ),
    (
      id: 'public-scholarships',
      name: 'Peluang & Layanan',
      description: 'Berbagi peluang, kegiatan, dan layanan.',
    ),
  ];

  final FirebaseFirestore _firestore;
  final AuthRepository _auth;
  String get _uid => _auth.currentUser!.uid;
  CollectionReference<Map<String, dynamic>> get _conversations =>
      _firestore.collection('conversations');

  String _conversationId(String first, String second) {
    final ids = [first, second]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  Future<String> startConversation(String peerId) async {
    if (peerId == _uid) throw ArgumentError('You cannot message yourself.');
    final ids = [_uid, peerId]..sort();
    final id = _conversationId(_uid, peerId);
    final reference = _conversations.doc(id);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) {
        transaction.set(reference, {
          'participantIds': ids,
          'type': 'direct',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });
    return id;
  }

  Future<String> createGroup({
    required String name,
    required List<String> memberIds,
  }) async {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty || normalizedName.length > 60) {
      throw ArgumentError('Nama grup harus berisi 1 sampai 60 karakter.');
    }
    final members =
        <String>{_uid, ...memberIds.where((id) => id != _uid)}.toList();
    if (members.length < 2) {
      throw ArgumentError('Pilih minimal satu anggota untuk grup.');
    }
    if (members.length > 50) {
      throw ArgumentError('Grup hanya dapat memiliki maksimal 50 anggota.');
    }
    final reference = _conversations.doc();
    await reference.set({
      'name': normalizedName,
      'type': 'group',
      'participantIds': members,
      'lastMessage': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return reference.id;
  }

  Future<String> joinAvailableGroup(String groupId) async {
    final group = availableGroups.where((item) => item.id == groupId);
    if (group.isEmpty) throw ArgumentError('Grup tidak tersedia.');
    final details = group.first;
    final reference = _conversations.doc(details.id);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) {
        transaction.set(reference, {
          'name': details.name,
          'description': details.description,
          'type': 'group',
          'isPublic': true,
          'participantIds': [_uid],
          'lastMessage': '',
          'createdAt': FieldValue.serverTimestamp(),
        });
        return;
      }

      final data = snapshot.data()!;
      final participants =
          List<String>.from(data['participantIds'] ?? const []);
      if (participants.contains(_uid)) return;
      if (participants.length >= 50) {
        throw StateError('Grup sudah mencapai batas 50 anggota.');
      }
      transaction.update(reference, {
        'participantIds': FieldValue.arrayUnion([_uid]),
      });
    });
    return reference.id;
  }

  Stream<List<ChatConversation>> watchConversations() => _conversations
          .where('participantIds', arrayContains: _uid)
          .limit(100)
          .snapshots()
          .map((snapshot) {
        final conversations = snapshot.docs
            .map((document) => ChatConversation.fromMap({
                  ...document.data(),
                  'id': document.id,
                }))
            .toList();
        conversations.sort((first, second) =>
            (second.lastMessageAt ?? DateTime(0))
                .compareTo(first.lastMessageAt ?? DateTime(0)));
        return conversations;
      });

  Stream<List<ChatMessage>> watchMessages(String conversationId) =>
      _conversations
          .doc(conversationId)
          .collection('messages')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((document) =>
                  ChatMessage.fromMap(document.id, document.data()))
              .toList());

  Future<void> sendMessage(String conversationId, String text) async {
    final body = text.trim();
    if (body.isEmpty || body.length > 4000) {
      throw ArgumentError('Message must contain 1 to 4000 characters.');
    }
    await _writeMessage(conversationId, body);
  }

  Future<void> sendMediaMessage({
    required String conversationId,
    required String type,
    required String storagePath,
  }) async {
    if (type != 'image' && type != 'audio') {
      throw ArgumentError.value(type, 'type');
    }
    final path = storagePath.split('/');
    if (path.length != 3 ||
        path[0] != conversationId ||
        path[1] != _uid ||
        path[2].isEmpty) {
      throw ArgumentError.value(storagePath, 'storagePath');
    }
    await _writeMessage(
      conversationId,
      type == 'image' ? 'Photo message' : 'Voice message',
      type: type,
      storagePath: storagePath,
    );
  }

  Future<void> _writeMessage(
    String conversationId,
    String text, {
    String? type,
    String? storagePath,
  }) async {
    final conversation = _conversations.doc(conversationId);
    final message = conversation.collection('messages').doc();
    final metadata = conversation.collection('metadata').doc('lastMessage');
    final timestamp = FieldValue.serverTimestamp();
    final messageData = <String, Object>{
      'senderId': _uid,
      'text': text,
      'createdAt': timestamp,
    };
    if (type != null && storagePath != null) {
      messageData['type'] = type;
      messageData['mediaPath'] = storagePath;
    }

    final batch = _firestore.batch()
      ..set(message, {
        ...messageData,
      })
      ..set(metadata, {
        'messageId': message.id,
        'senderId': _uid,
        'text': text,
        'createdAt': timestamp,
      })
      ..update(conversation, {
        'lastMessage': text,
        'lastMessageAt': timestamp,
        'lastSenderId': _uid,
      });
    await batch.commit();
  }
}
