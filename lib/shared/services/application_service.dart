import 'package:cloud_firestore/cloud_firestore.dart';

class ApplicationService {
  final _db = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> watchApplicants(String jobId) {
    return _db
        .collection('applications')
        .where('jobId', isEqualTo: jobId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((qs) => qs.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  Stream<List<Map<String, dynamic>>> watchMyApplications(String workerId) {
    return _db
        .collection('applications')
        .where('workerId', isEqualTo: workerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((qs) => qs.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  Future<void> apply({
    required String jobId,
    required String employerId,
    required String workerId,
  }) async {
    final existing = await _db
        .collection('applications')
        .where('jobId', isEqualTo: jobId)
        .where('workerId', isEqualTo: workerId)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      throw Exception('Ya postulaste a esta chamba.');
    }

    await _db.collection('applications').add({
      'jobId': jobId,
      'employerId': employerId,
      'workerId': workerId,
      'status': 'applied',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setStatus({
    required String applicationId,
    required String status,
  }) async {
    await _db.collection('applications').doc(applicationId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// ✅ compatibilidad: tu job_detail_screen llama completeAcceptedApplication
  Future<void> completeAcceptedApplication({
    required String applicationId,
  }) async {
    await _db.collection('applications').doc(applicationId).update({
      'status': 'completed',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
