import 'package:flutter/material.dart';

import '../services/doctor_auth_service.dart';
import '../screens/doctor_dashboard_screen.dart';

class DoctorLoginScreen extends StatefulWidget {
  const DoctorLoginScreen({super.key});

  @override
  State<DoctorLoginScreen> createState() => _DoctorLoginScreenState();
}

class _DoctorLoginScreenState extends State<DoctorLoginScreen> {
  final TextEditingController staffIdController = TextEditingController();

  final TextEditingController registrationController = TextEditingController();

  bool isLoading = false;
  String? errorMessage;

  @override
  void dispose() {
    staffIdController.dispose();
    registrationController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    final staffId = int.tryParse(staffIdController.text.trim());
    final registrationNo = registrationController.text.trim();

    if (staffId == null || registrationNo.isEmpty) {
      setState(() {
        errorMessage = 'Enter a valid Staff ID and registration number.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await DoctorAuthService.loginDoctor(
        staffId: staffId,
        registrationNo: registrationNo,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DoctorDashboardScreen(
            staffId: (result['staffID'] as num).toInt(),
            doctorName: result['fullName']?.toString(),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text('Doctor Login'),
        backgroundColor: const Color(0xFF648C78),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.medical_services,
                    size: 65,
                    color: Color(0xFF648C78),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Doctor Portal',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF294D3B),
                    ),
                  ),
                  const SizedBox(height: 25),
                  TextField(
                    controller: staffIdController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Staff ID',
                      prefixIcon: Icon(Icons.badge),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: registrationController,
                    decoration: const InputDecoration(
                      labelText: 'Professional Registration Number',
                      prefixIcon: Icon(Icons.verified_user),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (errorMessage != null)
                    Text(
                      errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: isLoading ? null : login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF648C78),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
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
