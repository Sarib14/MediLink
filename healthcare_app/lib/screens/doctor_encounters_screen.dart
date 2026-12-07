import 'package:flutter/material.dart';

import '../services/api_service.dart';

class _EncounterTypeDialog extends StatefulWidget {
  const _EncounterTypeDialog({required this.initialValue});

  final String initialValue;

  @override
  State<_EncounterTypeDialog> createState() => _EncounterTypeDialogState();
}

class _EncounterTypeDialogState extends State<_EncounterTypeDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Encounter'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(labelText: 'Encounter type'),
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

class _DiagnosisFormDialog extends StatefulWidget {
  const _DiagnosisFormDialog({required this.codes, this.diagnosis});

  final List<dynamic> codes;
  final Map<String, dynamic>? diagnosis;

  @override
  State<_DiagnosisFormDialog> createState() => _DiagnosisFormDialogState();
}

class _DiagnosisFormDialogState extends State<_DiagnosisFormDialog> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedCodeId;
  late String _primaryFlag;

  @override
  void initState() {
    super.initState();
    final diagnosis = widget.diagnosis;
    _selectedCodeId = diagnosis == null
        ? null
        : (diagnosis['icd11CodeID'] as num?)?.toInt();
    _primaryFlag = diagnosis?['primaryFlag']?.toString() ?? 'Primary';
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false) ||
        _selectedCodeId == null) {
      return;
    }

    Navigator.of(context)
        .pop((codeId: _selectedCodeId!, primaryFlag: _primaryFlag));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.diagnosis == null ? 'Add Diagnosis' : 'Edit Diagnosis',
      ),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: _selectedCodeId,
                decoration: const InputDecoration(
                  labelText: 'ICD-11 code',
                  border: OutlineInputBorder(),
                ),
                items: widget.codes
                    .map(
                      (code) => DropdownMenuItem<int>(
                        value: (code['icd11CodeID'] as num).toInt(),
                        child: Text(
                          '${code['icd11Identifier']} - ${code['icd11Title']}',
                        ),
                      ),
                    )
                    .toList(),
                validator: (value) =>
                    value == null ? 'Select an ICD-11 code.' : null,
                onChanged: (value) => setState(() => _selectedCodeId = value),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _primaryFlag,
                decoration: const InputDecoration(labelText: 'Diagnosis type'),
                items: const [
                  DropdownMenuItem(value: 'Primary', child: Text('Primary')),
                  DropdownMenuItem(
                    value: 'Secondary',
                    child: Text('Secondary'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _primaryFlag = value);
                },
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
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

class DoctorEncountersScreen extends StatefulWidget {
  const DoctorEncountersScreen({super.key});

  @override
  State<DoctorEncountersScreen> createState() => _DoctorEncountersScreenState();
}

class _DoctorEncountersScreenState extends State<DoctorEncountersScreen> {
  final _patientController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _encounterTypeController = TextEditingController();
  List<dynamic> _encounters = [];
  List<dynamic> _icdCodes = [];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _patientController.dispose();
    _hospitalController.dispose();
    _encounterTypeController.dispose();
    super.dispose();
  }

  Future<void> _loadEncounters() async {
    final patientId = int.tryParse(_patientController.text.trim());
    if (patientId == null || patientId <= 0) {
      setState(() => _error = 'Enter a valid patient ID.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final encounters = await ApiService.fetchDoctorEncounters(patientId);
      final codes = await ApiService.fetchIcd11Codes();
      if (!mounted) return;
      setState(() {
        _encounters = encounters;
        _icdCodes = codes;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _createEncounter() async {
    final patientId = int.tryParse(_patientController.text.trim());
    final hospitalId = int.tryParse(_hospitalController.text.trim());
    final encounterType = _encounterTypeController.text.trim();

    if (patientId == null ||
        patientId <= 0 ||
        hospitalId == null ||
        hospitalId <= 0 ||
        encounterType.isEmpty) {
      setState(
        () => _error =
            'Patient ID, hospital ID, and encounter type are required.',
      );
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ApiService.createDoctorEncounter(
        patientId: patientId,
        hospitalId: hospitalId,
        encounterType: encounterType,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Encounter created successfully.')),
      );
      await _loadEncounters();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _addDiagnosis(int encounterId) async {
    final diagnosis = await showDialog<({int codeId, String primaryFlag})>(
      context: context,
      builder: (_) => _DiagnosisFormDialog(codes: _icdCodes),
    );

    if (diagnosis == null) return;

    try {
      await ApiService.createDoctorDiagnosis(
        encounterId: encounterId,
        icd11CodeId: diagnosis.codeId,
        primaryFlag: diagnosis.primaryFlag,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Diagnosis added successfully.')),
      );
      await _loadEncounters();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _editEncounter(Map<String, dynamic> encounter) async {
    final encounterType = await showDialog<String>(
      context: context,
      builder: (_) => _EncounterTypeDialog(
        initialValue: encounter['encounterType']?.toString() ?? '',
      ),
    );
    if (encounterType == null) return;

    try {
      await ApiService.updateDoctorEncounter(
        encounterId: (encounter['encounterID'] as num).toInt(),
        encounterType: encounterType,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Encounter updated successfully.')),
      );
      await _loadEncounters();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _editDiagnosis(Map<String, dynamic> diagnosis) async {
    final update = await showDialog<({int codeId, String primaryFlag})>(
      context: context,
      builder: (_) =>
          _DiagnosisFormDialog(codes: _icdCodes, diagnosis: diagnosis),
    );
    if (update == null) return;

    try {
      await ApiService.updateDoctorDiagnosis(
        diagnosisId: (diagnosis['diagnosisID'] as num).toInt(),
        icd11CodeId: update.codeId,
        primaryFlag: update.primaryFlag,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Diagnosis updated successfully.')),
      );
      await _loadEncounters();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteDiagnosis(Map<String, dynamic> diagnosis) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Diagnosis'),
        content: const Text('Delete this diagnosis from the encounter?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ApiService.deleteDoctorDiagnosis(
        (diagnosis['diagnosisID'] as num).toInt(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Diagnosis deleted successfully.')),
      );
      await _loadEncounters();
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
        title: const Text('Encounters & Diagnoses'),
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
                  TextField(
                    controller: _patientController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Patient ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _hospitalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Hospital ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _encounterTypeController,
                    decoration: const InputDecoration(
                      labelText: 'Encounter type',
                      hintText: 'Outpatient, Inpatient, Emergency...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _loading ? null : _createEncounter,
                    icon: const Icon(Icons.add),
                    label: const Text('Create encounter'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _loading ? null : _loadEncounters,
                    icon: const Icon(Icons.search),
                    label: const Text('Load patient encounters'),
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
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ..._encounters.map((encounter) {
            final diagnoses = encounter['diagnoses'] as List<dynamic>? ?? [];
            final encounterId = (encounter['encounterID'] as num).toInt();
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            encounter['encounterType']?.toString() ??
                                'Medical encounter',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _editEncounter(encounter),
                          tooltip: 'Edit encounter',
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ],
                    ),
                    Text(
                      'Encounter #$encounterId · '
                      '${encounter['hospitalName'] ?? ''}',
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Diagnoses',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (diagnoses.isEmpty)
                      const Text('No diagnoses recorded.')
                    else
                      ...diagnoses.map(
                        (diagnosis) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            diagnosis['icd11Title']?.toString() ?? '',
                          ),
                          subtitle: Text(
                            '${diagnosis['icd11Identifier']} · '
                            '${diagnosis['primaryFlag'] ?? 'Not specified'}',
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                _editDiagnosis(diagnosis);
                              } else if (value == 'delete') {
                                _deleteDiagnosis(diagnosis);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    OutlinedButton.icon(
                      onPressed: () => _addDiagnosis(encounterId),
                      icon: const Icon(Icons.add),
                      label: const Text('Add diagnosis'),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
