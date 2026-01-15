import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../shared/services/auth_service.dart';
import '../shared/services/chat_service.dart';
import '../shared/services/job_service.dart';

class ChatScreen extends StatefulWidget {
  final String jobId;
  final String otherUserId;

  const ChatScreen({
    super.key,
    required this.jobId,
    required this.otherUserId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  String? _chatId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initChat();
  }

  Future<void> _initChat() async {
    final me = AuthService().currentUser;
    if (me == null) {
      setState(() => _loading = false);
      return;
    }

    try {
      final job = await JobService().getJob(widget.jobId);
      final employerId = (job?['employerId'] ?? '').toString();

      final String finalEmployerId;
      final String finalWorkerId;

      if (me.uid == employerId) {
        finalEmployerId = me.uid;
        finalWorkerId = widget.otherUserId;
      } else {
        finalEmployerId = widget.otherUserId;
        finalWorkerId = me.uid;
      }

      final chatId = ChatService().buildChatId(
        jobId: widget.jobId,
        uidA: finalEmployerId,
        uidB: finalWorkerId,
      );

      await ChatService().ensureChat(
        chatId: chatId,
        jobId: widget.jobId,
        employerId: finalEmployerId,
        workerId: finalWorkerId,
      );

      setState(() {
        _chatId = chatId;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creando chat: $e')),
        );
      }
    }
  }

  Future<void> _send() async {
    final me = AuthService().currentUser;
    final chatId = _chatId;
    final text = _ctrl.text.trim();

    if (me == null || chatId == null || text.isEmpty) return;

    _ctrl.clear();
    await ChatService().sendMessage(
      chatId: chatId,
      senderId: me.uid,
      text: text,
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = AuthService().currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_chatId == null || me == null)
              ? const Center(child: Text('No se pudo abrir el chat.'))
              : Column(
                  children: [
                    Expanded(
                      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: ChatService().watchMessages(chatId: _chatId!),
                        builder: (context, snap) {
                          if (snap.hasError) {
                            return Center(child: Text('Error: ${snap.error}'));
                          }
                          if (!snap.hasData) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }

                          final docs = snap.data!.docs;
                          if (docs.isEmpty) {
                            return const Center(
                                child: Text('Escribe el primer mensaje.'));
                          }

                          return ListView.builder(
                            reverse: true,
                            padding: const EdgeInsets.all(12),
                            itemCount: docs.length,
                            itemBuilder: (context, i) {
                              final data = docs[i].data();
                              final senderId =
                                  (data['senderId'] ?? '').toString();
                              final text = (data['text'] ?? '').toString();
                              final isMe = senderId == me.uid;

                              return Align(
                                alignment: isMe
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  padding: const EdgeInsets.all(10),
                                  constraints:
                                      const BoxConstraints(maxWidth: 280),
                                  decoration: BoxDecoration(
                                    color: isMe
                                        ? Colors.blue.withOpacity(0.15)
                                        : Colors.grey.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(text),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _ctrl,
                                decoration: const InputDecoration(
                                  hintText: 'Escribe un mensaje...',
                                  border: OutlineInputBorder(),
                                ),
                                onSubmitted: (_) => _send(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: _send,
                              icon: const Icon(Icons.send),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
