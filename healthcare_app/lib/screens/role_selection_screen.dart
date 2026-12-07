import 'package:flutter/material.dart';

import 'patient_login_screen.dart';
import '../services/doctor_login_screen.dart';
import 'admin_login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF5FAFA),
        elevation: 0,
        title: const Text(
          'Select Your Role',
          style: TextStyle(
            color: Color(0xFF102F50),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF102F50)),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              const Text(
                'Welcome!',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF102F50),
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Please select how you want to use '
                'the National Healthcare System.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 35),

              // PATIENT ROLE
              roleCard(
                context,
                Icons.person_outline,
                'Patient',
                'Access your healthcare records, '
                    'appointments and medical information.',
              ),

              const SizedBox(height: 18),

              // DOCTOR ROLE
              roleCard(
                context,
                Icons.medical_services_outlined,
                'Doctor',
                'Manage appointments and view '
                    'authorized patient records.',
              ),

              const SizedBox(height: 18),

              // ADMINISTRATOR ROLE
              roleCard(
                context,
                Icons.admin_panel_settings_outlined,
                'Administrator',
                'Manage hospitals, healthcare staff '
                    'and system operations.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget roleCard(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),

      // ROLE NAVIGATION
      onTap: () {
        if (title == 'Patient') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PatientLoginScreen()),
          );
        } else if (title == 'Doctor') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const DoctorLoginScreen()),
          );
        } else if (title == 'Administrator') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AdminLoginScreen()),
          );
        }
      },

      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),

          border: Border.all(color: const Color(0xFFDCEBEC)),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Row(
          children: [
            Container(
              height: 60,
              width: 60,

              decoration: BoxDecoration(
                color: const Color(0xFFE5F4F5),
                borderRadius: BorderRadius.circular(15),
              ),

              child: Icon(icon, size: 32, color: const Color(0xFF087F83)),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF102F50),
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: Color(0xFF087F83),
            ),
          ],
        ),
      ),
    );
  }
}
