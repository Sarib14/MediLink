import 'package:flutter/material.dart';

import '../services/admin_auth_service.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  late Future<Map<String, dynamic>> _summaryFuture;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  void _loadSummary() {
    _summaryFuture = AdminAuthService.fetchReportSummary();
  }

  void _refresh() {
    setState(_loadSummary);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Reports'),
        backgroundColor: const Color(0xFF087F83),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _refresh,
            tooltip: 'Refresh reports',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _summaryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final summary = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async {
              _refresh();
              await _summaryFuture;
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Current system totals',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _reportTile(
                  'Hospitals',
                  summary['hospitalCount'],
                  Icons.local_hospital,
                ),
                _reportTile(
                  'Patients',
                  summary['patientCount'],
                  Icons.people_outline,
                ),
                _reportTile(
                  'Staff',
                  summary['staffCount'],
                  Icons.badge_outlined,
                ),
                _reportTile(
                  'Active staff',
                  summary['activeStaffCount'],
                  Icons.verified_user_outlined,
                ),
                _reportTile(
                  'Appointments',
                  summary['appointmentCount'],
                  Icons.calendar_month,
                ),
                _reportTile(
                  'Completed appointments',
                  summary['completedAppointmentCount'],
                  Icons.task_alt,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _reportTile(String label, dynamic value, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF087F83)),
        title: Text(label),
        trailing: Text(
          value?.toString() ?? 'N/A',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
