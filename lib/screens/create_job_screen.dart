import 'package:flutter/material.dart';
import '../shared/services/auth_service.dart';
import '../shared/services/job_service.dart';

class CreateJobScreen extends StatefulWidget {
  const CreateJobScreen({super.key});

  @override
  State<CreateJobScreen> createState() => _CreateJobScreenState();
}

class _CreateJobScreenState extends State<CreateJobScreen> {
  final title = TextEditingController();
  final desc = TextEditingController();
  final city = TextEditingController();
  final category = TextEditingController();
  final payCtrl = TextEditingController(text: '50');

  bool loading = false;

  @override
  void dispose() {
    title.dispose();
    desc.dispose();
    city.dispose();
    category.dispose();
    payCtrl.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    final user = AuthService().currentUser;
    if (user == null) return;

    setState(() => loading = true);
    try {
      final pay = double.tryParse(payCtrl.text.trim()) ?? 0.0;

      await JobService().createJob(
        employerId: user.uid,
        title: title.text.trim(),
        description: desc.text.trim(),
        city: city.text.trim(),
        category: category.text.trim(),
        pay: pay,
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
      appBar: AppBar(title: const Text('Crear chamba')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Título'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: desc,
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
                decoration: const InputDecoration(
                  labelText: 'Categoría (limpieza, mudanza, etc.)',
                ),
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
                  onPressed: loading ? null : _publish,
                  child: loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Publicar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
