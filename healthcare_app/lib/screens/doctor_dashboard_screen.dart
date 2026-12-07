import 'package:flutter/material.dart';

import 'doctor_appointments_screen.dart';
import 'doctor_patient_records_screen.dart';
import 'doctor_prescriptions_screen.dart';
import 'doctor_lab_orders_screen.dart';
import 'doctor_referrals_screen.dart';
import 'hospital_list_screen.dart';
import 'doctor_encounters_screen.dart';
import '../services/doctor_token_storage.dart';

class DoctorDashboardScreen extends StatelessWidget {
  const DoctorDashboardScreen({super.key, this.staffId, this.doctorName});

  final int? staffId;
  final String? doctorName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),

      appBar: AppBar(
        title: const Text(
          'Doctor Dashboard',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF102F50),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: () async {
              await DoctorTokenStorage.deleteToken();
              if (!context.mounted) return;
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              doctorName == null || doctorName!.isEmpty
                  ? 'Welcome, Doctor!'
                  : 'Welcome, Dr. ${doctorName!}!',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF102F50),
              ),
            ),
            if (staffId != null) ...[
              const SizedBox(height: 4),
              Text(
                'Staff ID: $staffId',
                style: const TextStyle(color: Colors.black54),
              ),
            ],

            const SizedBox(height: 8),

            const Text(
              'Manage your healthcare activities and patient services.',
              style: TextStyle(fontSize: 15, color: Colors.black54),
            ),

            const SizedBox(height: 25),

            const Text(
              'Doctor Services',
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
                  Icons.medical_information_outlined,
                  'Encounters',
                  'Create visits and diagnoses',
                ),

                serviceCard(
                  context,
                  Icons.calendar_month,
                  'Appointments',
                  'Manage patient visits',
                ),

                serviceCard(
                  context,
                  Icons.people_outline,
                  'Patient Records',
                  'View authorized records',
                ),

                serviceCard(
                  context,
                  Icons.medication_outlined,
                  'Prescriptions',
                  'Manage medicines',
                ),

                serviceCard(
                  context,
                  Icons.science_outlined,
                  'Lab Orders',
                  'Manage laboratory tests',
                ),

                serviceCard(
                  context,
                  Icons.send_outlined,
                  'Referrals',
                  'Manage patient referrals',
                ),

                serviceCard(
                  context,
                  Icons.local_hospital_outlined,
                  'Hospitals',
                  'Browse hospitals',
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
        if (title == 'Encounters') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const DoctorEncountersScreen(),
            ),
          );
        } else if (title == 'Appointments') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const DoctorAppointmentsScreen(),
            ),
          );
        } else if (title == 'Patient Records') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const DoctorPatientRecordsScreen(),
            ),
          );
        } else if (title == 'Prescriptions') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const DoctorPrescriptionsScreen(),
            ),
          );
        } else if (title == 'Lab Orders') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const DoctorLabOrdersScreen(),
            ),
          );
        } else if (title == 'Referrals') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const DoctorReferralsScreen(),
            ),
          );
        } else if (title == 'Hospitals') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const HospitalListScreen()),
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
