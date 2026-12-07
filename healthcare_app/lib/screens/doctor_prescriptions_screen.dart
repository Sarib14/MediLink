import 'package:flutter/material.dart';

import '../models/doctor_prescription.dart';
import '../services/api_service.dart';

class DoctorPrescriptionsScreen extends StatefulWidget {
  const DoctorPrescriptionsScreen({super.key});

  @override
  State<DoctorPrescriptionsScreen> createState() =>
      _DoctorPrescriptionsScreenState();
}

class _PrescriptionItemDialog extends StatefulWidget {
  const _PrescriptionItemDialog({required this.item});

  final DoctorPrescriptionItem item;

  @override
  State<_PrescriptionItemDialog> createState() =>
      _PrescriptionItemDialogState();
}

class _PrescriptionItemDialogState extends State<_PrescriptionItemDialog> {
  late final TextEditingController _doseController;
  late final TextEditingController _routeController;
  late final TextEditingController _frequencyController;
  late final TextEditingController _durationController;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _doseController = TextEditingController(text: item.dose);
    _routeController = TextEditingController(text: item.route);
    _frequencyController = TextEditingController(text: item.frequency);
    _durationController = TextEditingController(text: item.duration);
  }

  @override
  void dispose() {
    _doseController.dispose();
    _routeController.dispose();
    _frequencyController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.of(context).pop((
      dose: _doseController.text.trim(),
      route: _routeController.text.trim(),
      frequency: _frequencyController.text.trim(),
      duration: _durationController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Prescription Item'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _doseController,
              decoration: const InputDecoration(labelText: 'Dose'),
            ),
            TextField(
              controller: _routeController,
              decoration: const InputDecoration(labelText: 'Route'),
            ),
            TextField(
              controller: _frequencyController,
              decoration: const InputDecoration(labelText: 'Frequency'),
            ),
            TextField(
              controller: _durationController,
              decoration: const InputDecoration(labelText: 'Duration'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

class _DoctorPrescriptionsScreenState extends State<DoctorPrescriptionsScreen> {
  final TextEditingController _patientIdController = TextEditingController();
  final TextEditingController _encounterIdController = TextEditingController();
  List<DoctorMedicine> _medicines = [];
  List<DoctorPrescription> _prescriptions = [];
  final List<_PrescriptionItemDraft> _draftItems = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMedicines();
  }

  @override
  void dispose() {
    _patientIdController.dispose();
    _encounterIdController.dispose();
    for (final item in _draftItems) {
      item.dispose();
    }
    super.dispose();
  }

  Future<void> _loadMedicines() async {
    try {
      final medicines = await ApiService.fetchDoctorMedicines();
      if (!mounted) return;
      setState(() => _medicines = medicines);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    }
  }

  Future<void> _loadPrescriptions() async {
    final patientId = int.tryParse(_patientIdController.text.trim());
    if (patientId == null || patientId <= 0) {
      setState(() => _error = 'Enter a valid patient ID.');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final prescriptions = await ApiService.fetchDoctorPrescriptions(
        patientId,
      );
      if (!mounted) return;
      setState(() {
        _prescriptions = prescriptions;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  void _addDraftItem() {
    setState(() => _draftItems.add(_PrescriptionItemDraft()));
  }

  Future<void> _createPrescription() async {
    final encounterId = int.tryParse(_encounterIdController.text.trim());
    if (encounterId == null || encounterId <= 0) {
      setState(() => _error = 'Enter a valid encounter ID.');
      return;
    }

    if (_draftItems.isEmpty) {
      setState(() => _error = 'Add at least one medicine.');
      return;
    }

    for (final item in _draftItems) {
      if (item.medicineId == null) {
        setState(() => _error = 'Select a medicine for every item.');
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await ApiService.createDoctorPrescription(
        encounterId: encounterId,
        items: _draftItems
            .map(
              (item) => {
                'medicineId': item.medicineId,
                'dose': item.doseController.text.trim(),
                'route': item.routeController.text.trim(),
                'frequency': item.frequencyController.text.trim(),
                'duration': item.durationController.text.trim(),
              },
            )
            .toList(),
      );

      if (!mounted) return;

      final submittedDrafts = List<_PrescriptionItemDraft>.of(_draftItems);
      setState(() {
        _draftItems.clear();
        _isLoading = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final item in submittedDrafts) {
          item.dispose();
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prescription created successfully.')),
      );
      await _loadPrescriptions();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _updateStatus(
    DoctorPrescription prescription,
    String status,
  ) async {
    try {
      await ApiService.updateDoctorPrescriptionStatus(
        prescriptionId: prescription.prescriptionId,
        status: status,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Prescription $status successfully.')),
      );
      await _loadPrescriptions();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _editPrescriptionItem(DoctorPrescriptionItem item) async {
    final update =
        await showDialog<
          ({String dose, String route, String frequency, String duration})
        >(
          context: context,
          builder: (_) => _PrescriptionItemDialog(item: item),
        );
    if (update == null) return;

    try {
      await ApiService.updateDoctorPrescriptionItem(
        prescriptionItemId: item.prescriptionItemId,
        dose: update.dose,
        route: update.route,
        frequency: update.frequency,
        duration: update.duration,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prescription item updated.')),
      );
      await _loadPrescriptions();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deletePrescriptionItem(dynamic item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Prescription Item'),
        content: const Text(
          'Delete this medicine item? The prescription history remains intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ApiService.deleteDoctorPrescriptionItem(item.prescriptionItemId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prescription item deleted.')),
      );
      await _loadPrescriptions();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),
      appBar: AppBar(
        title: const Text('Prescriptions'),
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
                    'Patient Prescriptions',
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
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _loadPrescriptions,
                    icon: const Icon(Icons.search),
                    label: const Text('Load history'),
                  ),
                ],
              ),
            ),
          ),
          if (_error != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_prescriptions.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Prescription history',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            ..._prescriptions.map(_buildPrescriptionCard),
          ],
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Create Prescription',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _encounterIdController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Encounter ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._draftItems.map(_buildDraftItem),
                  OutlinedButton.icon(
                    onPressed: _addDraftItem,
                    icon: const Icon(Icons.add),
                    label: const Text('Add medicine'),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _createPrescription,
                    icon: const Icon(Icons.save),
                    label: const Text('Create prescription'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrescriptionCard(DoctorPrescription prescription) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Prescription #${prescription.prescriptionId}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              'Encounter #${prescription.encounterId} · '
              '${prescription.prescribedDate ?? 'Date unavailable'}',
            ),
            Text('Status: ${prescription.status ?? 'Unknown'}'),
            if (prescription.prescriberName != null)
              Text('Prescriber: ${prescription.prescriberName}'),
            const Divider(),
            if (prescription.items.isEmpty)
              const Text('No prescription items.'),
            ...prescription.items.map(
              (item) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.medication),
                title: Text(item.medicineName ?? item.medicineId ?? ''),
                subtitle: Text(
                  [item.dose, item.route, item.frequency, item.duration]
                      .where((value) => value != null && value.isNotEmpty)
                      .join(' · '),
                ),
                trailing:
                    (prescription.status ?? '').toLowerCase().contains('cancel')
                    ? null
                    : PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            _editPrescriptionItem(item);
                          } else if (value == 'delete') {
                            _deletePrescriptionItem(item);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit item'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete item'),
                          ),
                        ],
                      ),
              ),
            ),
            if ((prescription.status ?? '').toLowerCase() == 'active')
              Row(
                children: [
                  TextButton(
                    onPressed: () => _updateStatus(prescription, 'Completed'),
                    child: const Text('Mark completed'),
                  ),
                  TextButton(
                    onPressed: () => _updateStatus(prescription, 'Cancelled'),
                    child: const Text(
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

  Widget _buildDraftItem(_PrescriptionItemDraft item) {
    return Card(
      color: const Color(0xFFF5FAFA),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              initialValue: item.medicineId,
              decoration: const InputDecoration(
                labelText: 'Medicine',
                border: OutlineInputBorder(),
              ),
              items: _medicines
                  .map(
                    (medicine) => DropdownMenuItem(
                      value: medicine.medicineId,
                      child: Text(medicine.medicineName),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => item.medicineId = value),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: item.doseController,
              decoration: const InputDecoration(
                labelText: 'Dose',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: item.routeController,
              decoration: const InputDecoration(
                labelText: 'Route',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: item.frequencyController,
              decoration: const InputDecoration(
                labelText: 'Frequency',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: item.durationController,
              decoration: const InputDecoration(
                labelText: 'Duration',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrescriptionItemDraft {
  String? medicineId;
  final TextEditingController doseController = TextEditingController();
  final TextEditingController routeController = TextEditingController();
  final TextEditingController frequencyController = TextEditingController();
  final TextEditingController durationController = TextEditingController();

  void dispose() {
    doseController.dispose();
    routeController.dispose();
    frequencyController.dispose();
    durationController.dispose();
  }
}
