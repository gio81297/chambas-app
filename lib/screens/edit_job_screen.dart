import 'package:flutter/material.dart';
import '../shared/services/job_service.dart';

class EditJobScreen extends StatefulWidget {
  final String jobId;
  final Map<String, dynamic> job;

  const EditJobScreen({
    super.key,
    required this.jobId,
    required this.job,
  });

  @override
  State<EditJobScreen> createState() => _EditJobScreenState();
}

class _EditJobScreenState extends State<EditJobScreen> {
  late final TextEditingController title;
  late final TextEditingController description;
  late final TextEditingController city;
  late final TextEditingController category;
  late final TextEditingController payCtrl;

  bool loading = false;

  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: (widget.job['title'] ?? '').toString());
    description = TextEditingController(
        text: (widget.job['description'] ?? '').toString());
    city = TextEditingController(text: (widget.job['city'] ?? '').toString());
    category =
        TextEditingController(text: (widget.job['category'] ?? '').toString());
    payCtrl = TextEditingController(text: (widget.job['pay'] ?? 0).toString());
  }

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    city.dispose();
    category.dispose();
    payCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => loading = true);
    try {
      final pay = double.tryParse(payCtrl.text.trim()) ?? 0.0;

      await JobService().updateJob(
        jobId: widget.jobId,
        data: {
          'title': title.text.trim(),
          'description': description.text.trim(),
          'city': city.text.trim(),
          'category': category.text.trim(),
          'pay': pay,
        },
      );

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar chamba')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Título'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: description,
            decoration: const InputDecoration(labelText: 'Descripción'),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: city,
            decoration: const InputDecoration(labelText: 'Ciudad'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: category,
            decoration: const InputDecoration(labelText: 'Categoría'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: payCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Pago (S/)'),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: loading ? null : _save,
              child: loading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Guardar'),
            ),
          ),
        ],
      ),
    );
  }
}
