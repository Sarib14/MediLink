import 'package:flutter/material.dart';

import '../services/admin_auth_service.dart';
import 'admin_dashboard_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final staffController = TextEditingController();
  final registrationController = TextEditingController();
  bool loading = false;
  String? error;

  @override
  void dispose() {
    staffController.dispose();
    registrationController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final staffId = int.tryParse(staffController.text.trim());
    final registration = registrationController.text.trim();

    if (staffId == null || registration.isEmpty) {
      setState(() => error = 'Enter a valid Staff ID and registration number.');
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      await AdminAuthService.login(
        staffId: staffId,
        registrationNo: registration,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => this.error = error.toString());
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrator Login'),
        backgroundColor: const Color(0xFF087F83),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.admin_panel_settings,
                    size: 65,
                    color: Color(0xFF087F83),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: staffController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Staff ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: registrationController,
                    decoration: const InputDecoration(
                      labelText: 'Professional Registration Number',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: loading ? null : _login,
                    child: loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(),
                          )
                        : const Text('Login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
