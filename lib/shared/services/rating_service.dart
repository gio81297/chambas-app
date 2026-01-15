import 'package:cloud_firestore/cloud_firestore.dart';

class RatingService {
  final _db = FirebaseFirestore.instance;

  String _docId(String jobId, String fromUserId) => '${jobId}_$fromUserId';

  Future<void> submitRating({
    required String jobId,
    required String fromUserId,
    required String toUserId,
    required int stars, // 1..5
    required String comment,
  }) async {
    final s = stars.clamp(1, 5);

    final ref = _db.collection('ratings').doc(_docId(jobId, fromUserId));
    await ref.set({
      'jobId': jobId,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'stars': s,
      'comment': comment.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<bool> hasRated({
    required String jobId,
    required String fromUserId,
  }) async {
    final doc =
        await _db.collection('ratings').doc(_docId(jobId, fromUserId)).get();
    return doc.exists;
  }

  Stream<List<Map<String, dynamic>>> watchRatingsForUser(String userId) {
    return _db
        .collection('ratings')
        .where('toUserId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((qs) => qs.docs
            .map((d) => <String, dynamic>{'id': d.id, ...d.data()})
            .toList());
  }

  Future<double> getAverageStars(String userId) async {
    final qs = await _db
        .collection('ratings')
        .where('toUserId', isEqualTo: userId)
        .get();
    if (qs.docs.isEmpty) return 0.0;
    final sum = qs.docs
        .fold<int>(0, (acc, d) => acc + ((d.data()['stars'] ?? 0) as int));
    return sum / qs.docs.length;
  }
}
