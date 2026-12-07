import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/token_storage.dart';
import 'patient_dashboard_screen.dart';

class PatientOtpScreen extends StatefulWidget {
  final String mrn;
  final String contact;
  final String? developmentOtp;

  const PatientOtpScreen({
    super.key,
    required this.mrn,
    required this.contact,
    this.developmentOtp,
  });

  @override
  State<PatientOtpScreen> createState() => _PatientOtpScreenState();
}

class _PatientOtpScreenState extends State<PatientOtpScreen> {
  final TextEditingController otpController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  // VERIFY OTP WITH BACKEND
  Future<void> verifyOtp() async {
    if (otpController.text.trim().length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the six-digit OTP.')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await ApiService.verifyPatientOtp(
        mrn: widget.mrn,
        contact: widget.contact,
        otp: otpController.text.trim(),
      );

      if (!mounted) return;

      if (response['status'] == 'Verified') {
        // GET PATIENT INFORMATION
        final int patientId = (response['patientID'] as num).toInt();

        final String patientName = response['fullName'] as String;

        // GET JWT TOKEN
        final String? accessToken = response['accessToken'] as String?;

        if (accessToken == null || accessToken.isEmpty) {
          throw Exception('Authentication token was not received.');
        }

        // SAVE TOKEN SECURELY
        await TokenStorage.saveToken(accessToken);

        if (!mounted) return;

        // OPEN PATIENT DASHBOARD
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => PatientDashboardScreen(
              patientId: patientId,
              patientName: patientName,
            ),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Verification failed: $e')));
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
      backgroundColor: const Color(0xFFF5FAFA),

      appBar: AppBar(
        title: const Text(
          'OTP Verification',
          style: TextStyle(
            color: Color(0xFF102F50),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF102F50)),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            children: [
              const SizedBox(height: 40),

              const Icon(
                Icons.verified_user_outlined,
                size: 85,
                color: Color(0xFF087F83),
              ),

              const SizedBox(height: 25),

              const Text(
                'Verify Your Identity',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF102F50),
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Enter the six-digit verification code '
                'to continue to your patient dashboard.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 25),

              // DEVELOPMENT OTP
              if (widget.developmentOtp != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),

                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4D9),
                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: Text(
                    'Development OTP: ${widget.developmentOtp}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF765000),
                    ),
                  ),
                ),

              const SizedBox(height: 25),

              // OTP INPUT
              TextField(
                controller: otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,

                decoration: InputDecoration(
                  hintText: 'Enter 6-digit OTP',
                  counterText: '',
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                    color: Color(0xFF087F83),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // VERIFY BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton(
                  onPressed: isLoading ? null : verifyOtp,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF087F83),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Verify OTP',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
