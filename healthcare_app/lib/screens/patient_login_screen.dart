import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'patient_otp_screen.dart';

class PatientLoginScreen extends StatefulWidget {
  const PatientLoginScreen({super.key});

  @override
  State<PatientLoginScreen> createState() => _PatientLoginScreenState();
}

class _PatientLoginScreenState extends State<PatientLoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController mrnController = TextEditingController();

  final TextEditingController contactController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    mrnController.dispose();
    contactController.dispose();
    super.dispose();
  }

  // REQUEST OTP FROM BACKEND
  Future<void> requestOtp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await ApiService.requestPatientOtp(
        mrn: mrnController.text.trim(),
        contact: contactController.text.trim(),
      );

      final otp = response['developmentOtp'];

      if (otp == null) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'If your details match, a verification code will be sent. SMS delivery is not configured yet.',
            ),
          ),
        );

        return;
      }

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PatientOtpScreen(
            mrn: mrnController.text.trim(),
            contact: contactController.text.trim(),
            developmentOtp: otp.toString(),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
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
          'Patient Login',
          style: TextStyle(
            color: Color(0xFF102F50),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF102F50)),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 25),

                Center(
                  child: Container(
                    height: 95,
                    width: 95,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5F4F5),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Icon(
                      Icons.health_and_safety_outlined,
                      size: 55,
                      color: Color(0xFF087F83),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                const Center(
                  child: Text(
                    'Welcome Back!',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF102F50),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Enter your Medical Record Number and '
                  'registered contact number to access '
                  'your healthcare account.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 35),

                const Text(
                  'Medical Record Number (MRN)',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF102F50),
                  ),
                ),

                const SizedBox(height: 9),

                TextFormField(
                  controller: mrnController,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    hintText: 'Enter your MRN',
                    prefixIcon: const Icon(
                      Icons.badge_outlined,
                      color: Color(0xFF087F83),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your MRN';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 22),

                const Text(
                  'Registered Contact Number',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF102F50),
                  ),
                ),

                const SizedBox(height: 9),

                TextFormField(
                  controller: contactController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    hintText: 'Enter your registered number',
                    prefixIcon: const Icon(
                      Icons.phone_android,
                      color: Color(0xFF087F83),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your contact number';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : requestOtp,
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
                            'Continue',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                const Center(
                  child: Text(
                    'Your medical information is protected.',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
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
