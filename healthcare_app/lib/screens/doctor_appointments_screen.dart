import 'package:flutter/material.dart';

import '../models/doctor_appointment.dart';
import '../services/api_service.dart';

class DoctorAppointmentsScreen extends StatefulWidget {
  const DoctorAppointmentsScreen({super.key});

  @override
  State<DoctorAppointmentsScreen> createState() =>
      _DoctorAppointmentsScreenState();
}

class _DoctorAppointmentsScreenState extends State<DoctorAppointmentsScreen> {
  late Future<List<DoctorAppointment>> appointmentsFuture;

  @override
  void initState() {
    super.initState();
    appointmentsFuture = ApiService.fetchDoctorAppointments();
  }

  void refreshAppointments() {
    setState(() {
      appointmentsFuture = ApiService.fetchDoctorAppointments();
    });
  }

  Future<void> updateStatus(
    DoctorAppointment appointment,
    String status,
  ) async {
    try {
      await ApiService.updateDoctorAppointmentStatus(
        appointmentId: appointment.appointmentId,
        status: status,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Appointment marked $status.')));
      refreshAppointments();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Color getStatusColor(String? status) {
    final value = status?.toLowerCase() ?? '';

    if (value.contains('confirm') || value.contains('complete')) {
      return Colors.green;
    }

    if (value.contains('cancel') || value.contains('reject')) {
      return Colors.red;
    }

    return Colors.orange;
  }

  Widget buildAppointmentCard(DoctorAppointment appointment) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_month, color: Color(0xFF648C78)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Appointment #${appointment.appointmentId}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: getStatusColor(appointment.status)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    appointment.status ?? 'Pending',
                    style: TextStyle(
                      color: getStatusColor(appointment.status),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _detailRow(Icons.person, 'Patient', appointment.patientName),
            _detailRow(
              Icons.badge,
              'Patient ID',
              appointment.patientId.toString(),
            ),
            _detailRow(
              Icons.local_hospital,
              'Hospital',
              appointment.hospitalName,
            ),
            _detailRow(
              Icons.location_on,
              'Location',
              [appointment.hospitalDistrict, appointment.hospitalProvince]
                  .where((value) => value != null && value.trim().isNotEmpty)
                  .join(', '),
            ),
            _detailRow(
              Icons.access_time,
              'Date and Time',
              appointment.appointmentDateTime.toLocal().toString().substring(
                0,
                16,
              ),
            ),
            const SizedBox(height: 4),
            if (appointment.status?.toLowerCase() != 'completed' &&
                appointment.status?.toLowerCase() != 'cancelled')
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (appointment.status?.toLowerCase() != 'confirmed')
                    ElevatedButton.icon(
                      onPressed: () => updateStatus(appointment, 'Confirmed'),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Confirm'),
                    ),
                  if (appointment.status?.toLowerCase() == 'confirmed')
                    ElevatedButton.icon(
                      onPressed: () => updateStatus(appointment, 'Completed'),
                      icon: const Icon(Icons.task_alt),
                      label: const Text('Complete'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => updateStatus(appointment, 'Cancelled'),
                    icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                    label: const Text(
                      'Cancel',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: const Color(0xFF648C78)),
          const SizedBox(width: 10),
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value.isEmpty ? 'Not available' : value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text('My Appointments'),
        backgroundColor: const Color(0xFF648C78),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: refreshAppointments,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<DoctorAppointment>>(
        future: appointmentsFuture,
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
                      size: 50,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: refreshAppointments,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final appointments = snapshot.data ?? [];

          if (appointments.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                refreshAppointments();
                await appointmentsFuture;
              },
              child: ListView(
                children: const [
                  SizedBox(height: 180),
                  Icon(Icons.event_busy, size: 65, color: Colors.grey),
                  SizedBox(height: 15),
                  Center(
                    child: Text(
                      'No appointments assigned to you.',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              refreshAppointments();
              await appointmentsFuture;
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Total Appointments: ${appointments.length}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF294D3B),
                  ),
                ),
                const SizedBox(height: 16),
                ...appointments.map(buildAppointmentCard),
              ],
            ),
          );
        },
      ),
    );
  }
}
