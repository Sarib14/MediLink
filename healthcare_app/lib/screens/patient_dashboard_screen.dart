import 'package:flutter/material.dart';

import 'patient_profile_screen.dart';
import 'hospital_list_screen.dart';
import 'medical_records_screen.dart';
import 'prescriptions_screen.dart';
import 'lab_results_screen.dart';
import 'appointments_screen.dart';
import 'patient_referrals_screen.dart';

class PatientDashboardScreen extends StatelessWidget {
  final int patientId;
  final String patientName;

  const PatientDashboardScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),

      appBar: AppBar(
        title: const Text(
          'Patient Dashboard',
          style: TextStyle(
            color: Color(0xFF102F50),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, $patientName!\nPatient ID: $patientId',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Manage your healthcare services in one place.',
              style: TextStyle(fontSize: 15, color: Colors.black54),
            ),

            const SizedBox(height: 25),

            const Text(
              'Healthcare Services',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF102F50),
              ),
            ),

            const SizedBox(height: 15),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.15,

              children: [
                serviceCard(
                  context,
                  Icons.local_hospital,
                  'Find Hospitals',
                  'Browse hospitals',
                ),

                serviceCard(
                  context,
                  Icons.calendar_month,
                  'Appointments',
                  'Manage visits',
                ),

                serviceCard(
                  context,
                  Icons.folder_shared,
                  'Medical Records',
                  'View health records',
                ),

                serviceCard(
                  context,
                  Icons.medication,
                  'Prescriptions',
                  'Medicine details',
                ),

                serviceCard(
                  context,
                  Icons.science,
                  'Lab Results',
                  'Laboratory reports',
                ),

                serviceCard(
                  context,
                  Icons.person,
                  'My Profile',
                  'Patient information',
                ),

                serviceCard(
                  context,
                  Icons.send,
                  'Referrals',
                  'View referral information',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget serviceCard(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),

      onTap: () {
        Widget? destination;

        if (title == 'Find Hospitals') {
          destination = const HospitalListScreen();
        } else if (title == 'Appointments') {
          destination = const AppointmentsScreen();
        } else if (title == 'Medical Records') {
          destination = const MedicalRecordsScreen();
        } else if (title == 'Prescriptions') {
          destination = const PrescriptionsScreen();
        } else if (title == 'Lab Results') {
          destination = const LabResultsScreen();
        } else if (title == 'My Profile') {
          destination = const PatientProfileScreen();
        } else if (title == 'Referrals') {
          destination = const PatientReferralsScreen();
        }

        if (destination != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination!),
          );
        }
      },

      child: Container(
        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDCEBEC)),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 35, color: const Color(0xFF087F83)),

            const SizedBox(height: 10),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF102F50),
              ),
            ),

            const SizedBox(height: 5),

            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
