import 'package:flutter/material.dart';
import '../shared/services/rating_service.dart';

class RateScreen extends StatefulWidget {
  final String jobId;
  final String fromUserId;
  final String toUserId;

  const RateScreen({
    super.key,
    required this.jobId,
    required this.fromUserId,
    required this.toUserId,
  });

  @override
  State<RateScreen> createState() => _RateScreenState();
}

class _RateScreenState extends State<RateScreen> {
  int stars = 5;
  final comment = TextEditingController();
  bool saving = false;

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => saving = true);
    try {
      await RatingService().submitRating(
        jobId: widget.jobId,
        fromUserId: widget.fromUserId,
        toUserId: widget.toUserId,
        stars: stars,
        comment: comment.text,
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calificar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Selecciona estrellas (1 a 5)'),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (i) {
              final s = i + 1;
              final selected = s <= stars;
              return IconButton(
                onPressed: () => setState(() => stars = s),
                icon: Icon(selected ? Icons.star : Icons.star_border),
              );
            }),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: comment,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Comentario (opcional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: saving ? null : _submit,
              child: saving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Enviar calificación'),
            ),
          ),
        ],
      ),
    );
  }
}
