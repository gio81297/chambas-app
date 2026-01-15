import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> userRef(String uid) =>
      _db.collection('users').doc(uid);

  Future<void> ensureUserProfile(
      {required String uid, required String email}) async {
    final ref = userRef(uid);
    final snap = await ref.get();

    if (!snap.exists) {
      await ref.set({
        'uid': uid,
        'email': email,
        'role': 'worker', // default
        'name': '',
        'phone': '',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchProfile(String uid) {
    return userRef(uid).snapshots();
  }

  Future<void> updateMyProfile({
    required String uid,
    required String name,
    required String phone,
  }) async {
    await userRef(uid).update({
      'name': name,
      'phone': phone,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setRole({required String uid, required String role}) async {
    await userRef(uid).update({
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
