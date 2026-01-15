import 'package:flutter/material.dart';
import '../shared/services/application_service.dart';
import '../shared/services/auth_service.dart';
import '../shared/services/job_service.dart';
import 'job_detail_screen.dart';

class MyApplicationsScreen extends StatelessWidget {
  const MyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final me = AuthService().currentUser;
    if (me == null) {
      return const Scaffold(body: Center(child: Text('No autenticado')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Mis postulaciones')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: ApplicationService().watchMyApplications(me.uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }

          final apps = snap.data ?? [];
          if (apps.isEmpty) {
            return const Center(child: Text('Aún no postulaste a trabajos.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: apps.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final app = apps[i];
              final jobId = (app['jobId'] ?? '').toString();
              final status = (app['status'] ?? 'applied').toString();

              return FutureBuilder<Map<String, dynamic>?>(
                future: JobService().getJob(jobId),
                builder: (context, jobSnap) {
                  final job = jobSnap.data;
                  final title = job?['title']?.toString() ?? 'Trabajo';
                  final city = job?['city']?.toString() ?? '';

                  return Card(
                    child: ListTile(
                      title: Text(title),
                      subtitle: Text('Estado: $status  •  $city'),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => JobDetailScreen(jobId: jobId),
                        ),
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
