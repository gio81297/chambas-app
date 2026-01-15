import 'package:flutter/material.dart';
import '../shared/services/auth_service.dart';
import '../shared/services/application_service.dart';
import '../shared/services/job_service.dart';
import 'chat_screen.dart';

class ApplicantsScreen extends StatelessWidget {
  final String jobId;
  const ApplicantsScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    // Si no hay sesión, no debería entrar aquí
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Inicia sesión.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Postulantes')),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: JobService().getJob(jobId),
        builder: (context, jobSnap) {
          if (!jobSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final job = jobSnap.data;
          if (job == null) {
            return const Center(child: Text('Chamba no encontrada.'));
          }

          final employerId = (job['employerId'] ?? '').toString();

          // ✅ Solo el dueño del job puede ver postulantes
          if (employerId != user.uid) {
            return const Center(
              child: Text(
                  'No tienes permisos para ver postulantes de esta chamba.'),
            );
          }

          return StreamBuilder<List<Map<String, dynamic>>>(
            stream: ApplicationService().watchApplicants(jobId),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(child: Text('Error: ${snap.error}'));
              }

              final applicants = snap.data!;
              if (applicants.isEmpty) {
                return const Center(child: Text('Aún no hay postulantes.'));
              }

              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: applicants.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final app = applicants[i];
                  final appId = (app['id'] ?? '').toString();
                  final workerId = (app['workerId'] ?? '').toString();
                  final status = (app['status'] ?? 'applied').toString();

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Trabajador: $workerId',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text('Estado: $status'),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton(
                                  onPressed: status == 'applied'
                                      ? () async {
                                          await ApplicationService().setStatus(
                                            applicationId: appId,
                                            status: 'accepted',
                                          );
                                        }
                                      : null,
                                  child: const Text('Aceptar'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton.tonal(
                                  onPressed: status == 'applied'
                                      ? () async {
                                          await ApplicationService().setStatus(
                                            applicationId: appId,
                                            status: 'rejected',
                                          );
                                        }
                                      : null,
                                  child: const Text('Rechazar'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.tonal(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    jobId: jobId,
                                    otherUserId: workerId,
                                  ),
                                ),
                              ),
                              child: const Text('Abrir chat'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
