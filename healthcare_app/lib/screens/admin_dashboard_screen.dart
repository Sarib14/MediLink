import 'package:flutter/material.dart';

import '../services/admin_token_storage.dart';
import 'admin_management_screen.dart';
import 'admin_reports_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),

      appBar: AppBar(
        title: const Text(
          'Administrator Dashboard',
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
              await AdminTokenStorage.deleteToken();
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
            const Text(
              'Welcome, Administrator!',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF102F50),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Manage healthcare facilities, users and system operations.',
              style: TextStyle(fontSize: 15, color: Colors.black54),
            ),

            const SizedBox(height: 25),

            const Text(
              'Administration Services',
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
                  'Hospitals',
                  'View registered hospitals',
                ),

                serviceCard(
                  context,
                  Icons.people_outline,
                  'Patients',
                  'Manage patient records',
                ),

                serviceCard(
                  context,
                  Icons.medical_services_outlined,
                  'Staff',
                  'Manage healthcare staff',
                ),

                serviceCard(
                  context,
                  Icons.calendar_month,
                  'Appointments',
                  'Monitor appointments',
                ),

                serviceCard(
                  context,
                  Icons.verified_user_outlined,
                  'Accreditation',
                  'View hospital credentials',
                ),

                serviceCard(
                  context,
                  Icons.analytics_outlined,
                  'Reports',
                  'View system information',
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
        if (title == 'Hospitals') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const AdminManagementScreen(section: 'Hospitals'),
            ),
          );
        } else if (title == 'Patients') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const AdminManagementScreen(section: 'Patients'),
            ),
          );
        } else if (title == 'Staff') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const AdminManagementScreen(section: 'Staff'),
            ),
          );
        } else if (title == 'Accreditation') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const AdminManagementScreen(section: 'Accreditation'),
            ),
          );
        } else if (title == 'Appointments') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const AdminManagementScreen(section: 'Appointments'),
            ),
          );
        } else if (title == 'Reports') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AdminReportsScreen()),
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
