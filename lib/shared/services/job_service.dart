import 'package:cloud_firestore/cloud_firestore.dart';

class JobService {
  final _db = FirebaseFirestore.instance;

  // =========================
  // READ (Listados)
  // =========================

  Stream<List<Map<String, dynamic>>> watchOpenJobs() {
    return _db
        .collection('jobs')
        // si no usas status en tu data, elimina estas 2 líneas:
        .where('status', whereIn: ['open', 'in_progress'])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((qs) => qs.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  // ✅ COMPATIBILIDAD: algunos screens lo llaman así
  Stream<List<Map<String, dynamic>>> watchJobsByEmployer(String employerId) {
    return _db
        .collection('jobs')
        .where('employerId', isEqualTo: employerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((qs) => qs.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  Future<Map<String, dynamic>?> getJob(String jobId) async {
    final doc = await _db.collection('jobs').doc(jobId).get();
    if (!doc.exists) return null;
    return {'id': doc.id, ...doc.data()!};
  }

  // =========================
  // CREATE (compatibilidad)
  // =========================

  /// ✅ Tu create_job_screen está llamando:
  /// JobService().createJob(employerId:..., title:..., description:..., city:..., category:..., pay:...)
  /// Entonces creamos este método exactamente.
  Future<void> createJob({
    required String employerId,
    required String title,
    required String description,
    required String city,
    required String category,
    required num pay,
  }) async {
    await _db.collection('jobs').add({
      'employerId': employerId,
      'title': title,
      'description': description,
      'city': city,
      'category': category,
      'pay': pay,
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // =========================
  // UPDATE (compatibilidad)
  // =========================

  /// ✅ Tu edit_job_screen espera updateJob(jobId:..., data:...)
  Future<void> updateJob({
    required String jobId,
    required Map<String, dynamic> data,
  }) async {
    await _db.collection('jobs').doc(jobId).update(data);
  }

  Future<void> deleteJob(String jobId) async {
    await _db.collection('jobs').doc(jobId).delete();
  }

  // =========================
  // COMPLETE JOB (compatibilidad)
  // =========================

  /// ✅ Tu job_detail_screen está pidiendo completeJob(...)
  Future<void> completeJob(String jobId) async {
    await _db.collection('jobs').doc(jobId).update({
      'status': 'completed',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
