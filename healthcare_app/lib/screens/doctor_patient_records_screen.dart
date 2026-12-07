import 'package:flutter/material.dart';

import '../models/doctor_patient_record.dart';
import '../services/api_service.dart';

class DoctorPatientRecordsScreen extends StatefulWidget {
  const DoctorPatientRecordsScreen({super.key});

  @override
  State<DoctorPatientRecordsScreen> createState() =>
      _DoctorPatientRecordsScreenState();
}

class _DoctorPatientRecordsScreenState
    extends State<DoctorPatientRecordsScreen> {
  final TextEditingController _patientIdController = TextEditingController();
  DoctorPatientRecord? _record;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _patientIdController.dispose();
    super.dispose();
  }

  Future<void> _searchPatient() async {
    final patientId = int.tryParse(_patientIdController.text.trim());
    if (patientId == null || patientId <= 0) {
      setState(() {
        _record = null;
        _errorMessage = 'Enter a valid patient ID.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _record = null;
      _errorMessage = null;
    });

    try {
      final record = await ApiService.fetchDoctorPatientRecords(patientId);
      if (!mounted) return;
      setState(() {
        _record = record;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  String _formatDate(String? value) {
    if (value == null || value.isEmpty) return 'Not available';
    try {
      final date = DateTime.parse(value).toLocal();
      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/${date.year}';
    } on FormatException {
      return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),
      appBar: AppBar(
        title: const Text('Patient Records'),
        backgroundColor: const Color(0xFF087F83),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'View authorized patient history',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _patientIdController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Patient ID',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _searchPatient(),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _searchPatient,
                    icon: const Icon(Icons.search),
                    label: const Text('Search records'),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_errorMessage != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          if (_record != null) ...[
            _buildPatientCard(_record!),
            const SizedBox(height: 8),
            if (_record!.encounters.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No encounters found for this patient.'),
                ),
              ),
            ..._record!.encounters.map(_buildEncounterCard),
          ],
        ],
      ),
    );
  }

  Widget _buildPatientCard(DoctorPatientRecord record) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person_outline)),
        title: Text(
          record.fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Patient ID: ${record.patientId}\n'
          'MRN: ${record.nationalMrNumber ?? 'Not available'}\n'
          'Date of birth: ${_formatDate(record.dateOfBirth)}',
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildEncounterCard(DoctorEncounterRecord encounter) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              encounter.encounterType ?? 'Medical encounter',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 24),
            _detail('Visit date', _formatDate(encounter.startDateTime)),
            _detail('Hospital', encounter.hospitalName),
            _detail(
              'Location',
              [
                encounter.hospitalDistrict,
                encounter.hospitalProvince,
              ].where((value) => value != null && value.isNotEmpty).join(', '),
            ),
            const SizedBox(height: 12),
            const Text(
              'Diagnoses',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (encounter.diagnoses.isEmpty)
              const Text('No diagnoses recorded.'),
            ...encounter.diagnoses.map(
              (diagnosis) => ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.medical_information_outlined),
                title: Text(diagnosis.icd11Title),
                subtitle: Text(
                  'ICD-11: ${diagnosis.icd11Identifier}'
                  '${diagnosis.primaryFlag == null ? '' : '\nPrimary: ${diagnosis.primaryFlag}'}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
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
}
