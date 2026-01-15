import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../shared/services/auth_service.dart';
import '../shared/services/application_service.dart';
import '../shared/services/job_service.dart';
import '../shared/services/rating_service.dart';
import 'applicants_screen.dart';
import 'edit_job_screen.dart';
import 'chat_screen.dart';
import 'rate_screen.dart';

class JobDetailScreen extends StatelessWidget {
  final String jobId;
  const JobDetailScreen({super.key, required this.jobId});

  Widget statusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'completed':
        color = Colors.green;
        text = 'COMPLETADO';
        break;
      case 'in_progress':
        color = Colors.orange;
        text = 'EN PROGRESO';
        break;
      default:
        color = Colors.blue;
        text = 'ABIERTO';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle')),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: JobService().getJob(jobId),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final job = snap.data;
          if (job == null) {
            return const Center(child: Text('Chamba no encontrada'));
          }

          final employerId = (job['employerId'] ?? '').toString();
          if (employerId.isEmpty) {
            return const Center(
              child: Text('Este trabajo no tiene employerId.'),
            );
          }

          final isOwner = user != null && employerId == user.uid;
          final status = (job['status'] ?? 'open').toString();
          final acceptedAppId = (job['acceptedApplicationId'] ?? '').toString();

          final canComplete =
              isOwner && status == 'in_progress' && acceptedAppId.isNotEmpty;
          final canRate = user != null && status == 'completed';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                (job['title'] ?? '').toString(),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              statusBadge(status),
              const SizedBox(height: 10),
              Text(
                '${(job['city'] ?? '')} • ${(job['category'] ?? '')} • S/ ${(job['pay'] ?? 0)}',
              ),
              const SizedBox(height: 12),
              Text((job['description'] ?? '').toString()),
              const SizedBox(height: 18),

              if (user == null) const Text('Inicia sesión para postular.'),

              // ✅ POSTULAR (con try/catch bonito)
              if (user != null && !isOwner && status == 'open')
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: () async {
                      try {
                        await ApplicationService().apply(
                          jobId: jobId,
                          employerId: employerId,
                          workerId: user.uid,
                        );

                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('¡Postulación enviada!'),
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              e.toString().replaceAll('Exception: ', ''),
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('Postular a esta chamba'),
                  ),
                ),

              if (user != null && !isOwner) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 48,
                  child: FilledButton.tonal(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            jobId: jobId,
                            otherUserId: employerId,
                          ),
                        ),
                      );
                    },
                    child: const Text('Escribir al empleador (chat)'),
                  ),
                ),
              ],

              // ================= OWNER =================
              if (isOwner) ...[
                const SizedBox(height: 18),
                SizedBox(
                  height: 48,
                  child: FilledButton.tonal(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ApplicantsScreen(jobId: jobId),
                      ),
                    ),
                    child: const Text('Ver postulantes'),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (status != 'completed')
                      Expanded(
                        child: FilledButton.tonal(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditJobScreen(jobId: jobId, job: job),
                            ),
                          ),
                          child: const Text('Editar'),
                        ),
                      ),
                    if (status != 'completed') const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          await JobService().deleteJob(jobId);
                          if (!context.mounted) return;
                          Navigator.pop(context);
                        },
                        child: const Text('Eliminar'),
                      ),
                    ),
                  ],
                ),
                if (canComplete) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: () async {
                        await JobService().completeJob(jobId);

                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('✅ Chamba marcada como COMPLETADA'),
                          ),
                        );
                      },
                      child: const Text('Marcar como COMPLETADA'),
                    ),
                  ),
                ],
              ],

              // ================= RATING =================
              if (canRate) ...[
                const SizedBox(height: 14),
                FutureBuilder<bool>(
                  future: RatingService()
                      .hasRated(jobId: jobId, fromUserId: user.uid),
                  builder: (context, ratedSnap) {
                    if (ratedSnap.data == true) {
                      return const Text(
                        '✅ Ya enviaste tu calificación.',
                      );
                    }

                    // trabajador → empleador
                    if (!isOwner) {
                      return SizedBox(
                        height: 48,
                        child: FilledButton.tonal(
                          onPressed: () async {
                            final ok = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RateScreen(
                                  jobId: jobId,
                                  fromUserId: user.uid,
                                  toUserId: employerId,
                                ),
                              ),
                            );
                            if (ok == true && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('⭐ Gracias por calificar'),
                                ),
                              );
                            }
                          },
                          child: const Text('Calificar al empleador'),
                        ),
                      );
                    }

                    // owner → trabajador
                    if (acceptedAppId.isEmpty) {
                      return const Text(
                        'No se encontró postulación aceptada.',
                      );
                    }

                    return FutureBuilder<Map<String, dynamic>?>(
                      future: FirebaseFirestore.instance
                          .collection('applications')
                          .doc(acceptedAppId)
                          .get()
                          .then((d) => d.exists ? d.data() : null),
                      builder: (context, appSnap) {
                        final workerId =
                            (appSnap.data?['workerId'] ?? '').toString();

                        if (workerId.isEmpty) {
                          return const Text(
                            'No se pudo obtener trabajador.',
                          );
                        }

                        return SizedBox(
                          height: 48,
                          child: FilledButton.tonal(
                            onPressed: () async {
                              final ok = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RateScreen(
                                    jobId: jobId,
                                    fromUserId: user.uid,
                                    toUserId: workerId,
                                  ),
                                ),
                              );
                              if (ok == true && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('⭐ Gracias por calificar'),
                                  ),
                                );
                              }
                            },
                            child: const Text('Calificar al trabajador'),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
