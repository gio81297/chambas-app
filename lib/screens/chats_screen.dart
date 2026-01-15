import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../shared/services/auth_service.dart';
import '../shared/services/chat_service.dart';
import 'chat_screen.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('No hay sesión activa.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: ChatService().watchMyChats(myUid: user.uid),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('Aún no tienes chats.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final data = docs[i].data();
              final jobId = (data['jobId'] ?? '').toString();
              final employerId = (data['employerId'] ?? '').toString();
              final workerId = (data['workerId'] ?? '').toString();

              final otherUserId =
                  employerId == user.uid ? workerId : employerId;

              return Card(
                child: ListTile(
                  title: Text('Trabajo: $jobId'),
                  subtitle: Text('Chat con: $otherUserId'),
                  onTap: (jobId.isEmpty || otherUserId.isEmpty)
                      ? null
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                jobId: jobId,
                                otherUserId: otherUserId,
                              ),
                            ),
                          ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
