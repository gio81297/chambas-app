import 'package:flutter/material.dart';
import '../shared/services/auth_service.dart';
import '../shared/services/job_service.dart';
import 'job_detail_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    // 🔴 SI NO HAY SESIÓN → MANDAR A LOGIN
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      });
      return const SizedBox.shrink();
    }

    return Scaffold(
        appBar: AppBar(
          title: const Text('Chambas'),
        ),
        body: StreamBuilder<List<Map<String, dynamic>>>(
          stream: JobService().watchOpenJobs(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final jobs = snapshot.data!;
            if (jobs.isEmpty) {
              return const Center(child: Text('No hay chambas disponibles'));
            }

            return ListView.builder(
              itemCount: jobs.length,
              itemBuilder: (context, i) {
                final job = jobs[i];

                final title = (job['title'] ?? '').toString();
                final city = (job['city'] ?? '').toString();
                final category = (job['category'] ?? '').toString();
                final pay = job['pay'] ?? 0;
                final jobId = (job['id'] ?? '').toString();

                return ListTile(
                  title: Text(title),
                  subtitle: Text('$city • $category • S/ $pay'),
                  onTap: () {
                    Navigator.pushNamed(context, '/job', arguments: jobId);
                  },
                );
              },
            );
          },
        ));
  }
}
