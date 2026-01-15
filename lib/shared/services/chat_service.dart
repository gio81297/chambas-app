import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  final _db = FirebaseFirestore.instance;

  /// Lista de chats del usuario usando participants[]
  Stream<QuerySnapshot<Map<String, dynamic>>> watchMyChats({
    required String myUid,
  }) {
    return _db
        .collection('chats')
        .where('participants', arrayContains: myUid)
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  String buildChatId({
    required String jobId,
    required String uidA,
    required String uidB,
  }) {
    final pair = [uidA, uidB]..sort();
    return '${jobId}_${pair[0]}_${pair[1]}';
  }

  Future<void> ensureChat({
    required String chatId,
    required String jobId,
    required String employerId,
    required String workerId,
  }) async {
    final ref = _db.collection('chats').doc(chatId);
    final snap = await ref.get();
    if (snap.exists) return;

    await ref.set({
      'jobId': jobId,
      'employerId': employerId,
      'workerId': workerId,
      'participants': [employerId, workerId],
      'lastMessage': '',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchMessages({
    required String chatId,
  }) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
  }) async {
    final msgRef =
        _db.collection('chats').doc(chatId).collection('messages').doc();

    await msgRef.set({
      'senderId': senderId,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _db.collection('chats').doc(chatId).update({
      'lastMessage': text,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
