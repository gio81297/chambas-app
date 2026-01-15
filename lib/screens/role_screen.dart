import 'package:flutter/material.dart';
import '../shared/services/auth_service.dart';
import '../shared/services/user_service.dart';

class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  bool loading = false;

  Future<void> _setRole(String role) async {
    setState(() => loading = true);
    try {
      final user = AuthService().currentUser!;
      await UserService().setRole(uid: user.uid, role: role);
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
      appBar: AppBar(title: const Text('Elige tu rol')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('¿Cómo vas a usar Chambas?',
                    style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: loading ? null : () => _setRole('employer'),
                    child: const Text('Soy EMPLEADOR (publico chambas)'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.tonal(
                    onPressed: loading ? null : () => _setRole('worker'),
                    child: const Text('Soy TRABAJADOR (busco chamba)'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
