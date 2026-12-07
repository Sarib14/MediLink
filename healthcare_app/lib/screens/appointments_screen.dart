import 'package:flutter/material.dart';

import '../models/appointment.dart';
import '../services/api_service.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  late Future<List<Appointment>> _appointmentsFuture;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  void _loadAppointments() {
    _appointmentsFuture = ApiService.fetchMyAppointments();
  }

  Future<void> _refreshAppointments() async {
    setState(() {
      _loadAppointments();
    });

    await _appointmentsFuture;
  }

  Future<void> _cancelAppointment(Appointment appointment) async {
    try {
      await ApiService.cancelMyAppointment(appointment.appointmentId);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Appointment cancelled.')));
      await _refreshAppointments();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _showBookingDialog() async {
    final booking =
        await showDialog<
          ({int hospitalId, int doctorStaffId, DateTime appointmentDateTime})
        >(context: context, builder: (_) => const _AppointmentBookingDialog());
    if (booking == null) return;

    try {
      await ApiService.bookMyAppointment(
        hospitalId: booking.hospitalId,
        doctorStaffId: booking.doctorStaffId,
        appointmentDateTime: booking.appointmentDateTime,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment booked successfully.')),
      );
      await _refreshAppointments();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  String _formatDate(String? date) {
    if (date == null || date.isEmpty) {
      return 'Not available';
    }

    try {
      final parsedDate = DateTime.parse(date);

      return '${parsedDate.day.toString().padLeft(2, '0')}/'
          '${parsedDate.month.toString().padLeft(2, '0')}/'
          '${parsedDate.year}';
    } catch (_) {
      return date;
    }
  }

  String _formatTime(String? date) {
    if (date == null || date.isEmpty) {
      return 'Not available';
    }

    try {
      final parsedDate = DateTime.parse(date);
      final hour = parsedDate.hour;
      final minute = parsedDate.minute.toString().padLeft(2, '0');
      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour % 12 == 0 ? 12 : hour % 12;

      return '$displayHour:$minute $period';
    } catch (_) {
      return 'Not available';
    }
  }

  Color _statusColor(String? status) {
    final value = status?.toLowerCase() ?? '';

    if (value.contains('confirm') || value.contains('complete')) {
      return Colors.green;
    }

    if (value.contains('cancel') || value.contains('reject')) {
      return Colors.red;
    }

    return Colors.orange;
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not available' : value,
              style: const TextStyle(
                color: Color(0xFF294D3B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard(Appointment appointment) {
    final status = appointment.status ?? 'Not specified';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE3EDE5),
                  child: Icon(Icons.calendar_month, color: Color(0xFF648C78)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Appointment #${appointment.appointmentId}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF294D3B),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _detailRow('Doctor', appointment.doctorName),

            if (appointment.doctorContact != null)
              _detailRow('Doctor Contact', appointment.doctorContact!),

            const Divider(height: 22),

            _detailRow('Hospital', appointment.hospitalName),

            _detailRow(
              'District',
              appointment.hospitalDistrict ?? 'Not available',
            ),

            _detailRow(
              'Province',
              appointment.hospitalProvince ?? 'Not available',
            ),

            const Divider(height: 22),

            _detailRow('Date', _formatDate(appointment.appointmentDateTime)),

            _detailRow('Time', _formatTime(appointment.appointmentDateTime)),

            _detailRow(
              'Encounter',
              appointment.encounterType ?? 'Not available',
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _statusColor(status).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 9, color: _statusColor(status)),
                  const SizedBox(width: 8),
                  Text(
                    'Status: $status',
                    style: TextStyle(
                      color: _statusColor(status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            if (status.toLowerCase() != 'completed' &&
                status.toLowerCase() != 'cancelled')
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: OutlinedButton.icon(
                  onPressed: () => _cancelAppointment(appointment),
                  icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                  label: const Text(
                    'Cancel Appointment',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text(
          'My Appointments',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF648C78),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: _showBookingDialog,
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Book appointment',
          ),
        ],
      ),
      body: FutureBuilder<List<Appointment>>(
        future: _appointmentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF648C78)),
            );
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
                    const Text(
                      'Unable to load appointments.',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _loadAppointments();
                        });
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final appointments = snapshot.data ?? [];

          if (appointments.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshAppointments,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 150),
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 65,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'No appointments available.',
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshAppointments,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Your Appointments (${appointments.length})',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF294D3B),
                  ),
                ),
                const SizedBox(height: 16),
                ...appointments.map(_buildAppointmentCard),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AppointmentBookingDialog extends StatefulWidget {
  const _AppointmentBookingDialog();

  @override
  State<_AppointmentBookingDialog> createState() =>
      _AppointmentBookingDialogState();
}

class _AppointmentBookingDialogState extends State<_AppointmentBookingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _hospitalController = TextEditingController();
  final _doctorController = TextEditingController();
  DateTime? _appointmentDateTime;

  @override
  void dispose() {
    _hospitalController.dispose();
    _doctorController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null || !mounted) return;

    setState(() {
      _appointmentDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false) ||
        _appointmentDateTime == null) {
      return;
    }

    Navigator.of(context).pop((
      hospitalId: int.parse(_hospitalController.text.trim()),
      doctorStaffId: int.parse(_doctorController.text.trim()),
      appointmentDateTime: _appointmentDateTime!,
    ));
  }

  String? _validateId(String? value, String fieldName) {
    final id = int.tryParse(value?.trim() ?? '');
    if (id == null || id <= 0) {
      return '$fieldName must be a positive number.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Book Appointment'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _hospitalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Hospital ID',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _validateId(value, 'Hospital ID'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _doctorController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Doctor Staff ID',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _validateId(value, 'Doctor Staff ID'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _selectDateTime,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  _appointmentDateTime == null
                      ? 'Select date and time'
                      : _appointmentDateTime.toString(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _appointmentDateTime == null ? null : _submit,
          child: const Text('Book'),
        ),
      ],
    );
  }
}
