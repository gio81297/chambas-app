import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../shared/services/job_service.dart';
import 'job_detail_screen.dart';

class MyJobsScreen extends StatelessWidget {
  const MyJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Inicia sesión para ver tus chambas')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Mis chambas')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: JobService().watchJobsByEmployer(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final jobs = snapshot.data ?? [];

          if (jobs.isEmpty) {
            return const Center(child: Text('No tienes chambas publicadas'));
          }

          return ListView.separated(
            itemCount: jobs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final job = jobs[index];
              final jobId = (job['id'] ?? '').toString();

              return ListTile(
                title: Text(job['title'] ?? ''),
                subtitle:
                    Text('${job['city'] ?? ''} • ${job['category'] ?? ''}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  if (jobId.isEmpty) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => JobDetailScreen(jobId: jobId),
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
