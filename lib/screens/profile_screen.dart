import 'package:flutter/material.dart';
import '../shared/services/auth_service.dart';
import '../shared/services/rating_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('No autenticado')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            user.email ?? 'Sin email',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text('UID: ${user.uid}', style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 18),

          // ⭐ Promedio con estrellas visuales
          FutureBuilder<double>(
            future: RatingService().getAverageStars(user.uid),
            builder: (context, snap) {
              final avg = snap.data ?? 0.0;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Reputación',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          ...List.generate(5, (i) {
                            final filled = avg >= i + 1;
                            return Icon(
                              filled ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                            );
                          }),
                          const SizedBox(width: 8),
                          Text(
                            avg.toStringAsFixed(2),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),
          const Text(
            'Calificaciones recibidas',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),

          StreamBuilder<List<Map<String, dynamic>>>(
            stream: RatingService().watchRatingsForUser(user.uid),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snap.hasError) {
                return Text('Error: ${snap.error}');
              }

              final ratings = snap.data ?? [];
              if (ratings.isEmpty) {
                return const Text('Aún no tienes calificaciones.');
              }

              return Column(
                children: ratings.map((r) {
                  final stars = (r['stars'] ?? 0) as int;
                  final comment = (r['comment'] ?? '').toString();
                  final fromUserId = (r['fromUserId'] ?? '').toString();

                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.rate_review_outlined),
                      title: Text('⭐ $stars / 5'),
                      subtitle:
                          Text(comment.isEmpty ? 'Sin comentario' : comment),
                      trailing: Text(
                        fromUserId.length > 6
                            ? fromUserId.substring(0, 6)
                            : fromUserId,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 18),

          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: () async {
                await AuthService().signOut();
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Cerrar sesión'),
            ),
          ),
        ],
      ),
    );
  }
}
