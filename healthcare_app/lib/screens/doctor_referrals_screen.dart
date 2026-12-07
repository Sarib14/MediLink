import 'package:flutter/material.dart';

import '../services/api_service.dart';

class _ReferralEditDialog extends StatefulWidget {
  const _ReferralEditDialog({
    required this.hospitals,
    required this.hospitalId,
    required this.referralDate,
  });

  final List<dynamic> hospitals;
  final int hospitalId;
  final DateTime referralDate;

  @override
  State<_ReferralEditDialog> createState() => _ReferralEditDialogState();
}

class _ReferralEditDialogState extends State<_ReferralEditDialog> {
  late int? _hospitalId;
  late DateTime _referralDate;

  @override
  void initState() {
    super.initState();
    _hospitalId = widget.hospitalId;
    _referralDate = widget.referralDate;
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _referralDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    setState(() => _referralDate = date);
  }

  void _save() {
    if (_hospitalId == null) return;
    Navigator.of(context)
        .pop((hospitalId: _hospitalId!, referralDate: _referralDate));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Referral'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<int>(
            initialValue: _hospitalId,
            decoration: const InputDecoration(labelText: 'Receiving hospital'),
            items: widget.hospitals
                .map(
                  (hospital) => DropdownMenuItem<int>(
                    value: (hospital['hospitalID'] as num).toInt(),
                    child: Text(hospital['name']?.toString() ?? ''),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _hospitalId = value),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _selectDate,
            icon: const Icon(Icons.calendar_today),
            label: Text(_referralDate.toIso8601String().split('T').first),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _hospitalId == null ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class DoctorReferralsScreen extends StatefulWidget {
  const DoctorReferralsScreen({super.key});

  @override
  State<DoctorReferralsScreen> createState() => _DoctorReferralsScreenState();
}

class _DoctorReferralsScreenState extends State<DoctorReferralsScreen> {
  final patientController = TextEditingController();
  final encounterController = TextEditingController();
  List<dynamic> hospitals = [];
  List<dynamic> referrals = [];
  int? selectedHospitalId;
  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadHospitals();
  }

  @override
  void dispose() {
    patientController.dispose();
    encounterController.dispose();
    super.dispose();
  }

  Future<void> _loadHospitals() async {
    try {
      final data = await ApiService.fetchDoctorReferralHospitals();
      if (!mounted) return;
      setState(() => hospitals = data);
    } catch (error) {
      if (!mounted) return;
      setState(() => this.error = error.toString());
    }
  }

  Future<void> _loadReferrals() async {
    final patientId = int.tryParse(patientController.text.trim());
    if (patientId == null || patientId <= 0) {
      setState(() => error = 'Enter a valid patient ID.');
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final data = await ApiService.fetchDoctorPatientReferrals(patientId);
      if (!mounted) return;
      setState(() {
        referrals = data;
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        this.error = error.toString();
        loading = false;
      });
    }
  }

  Future<void> _createReferral() async {
    final encounterId = int.tryParse(encounterController.text.trim());
    if (encounterId == null || selectedHospitalId == null) {
      setState(() => error = 'Enter an encounter ID and select a hospital.');
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      await ApiService.createDoctorReferral(
        encounterId: encounterId,
        hospitalId: selectedHospitalId!,
      );
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Referral created successfully.')),
      );
      await _loadReferrals();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        this.error = error.toString();
        loading = false;
      });
    }
  }

  Future<void> _updateReferralStatus(
    Map<String, dynamic> referral,
    String status,
  ) async {
    try {
      await ApiService.updateDoctorReferralStatus(
        referralId: (referral['referralID'] as num).toInt(),
        status: status,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Referral $status successfully.')));
      await _loadReferrals();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _editReferral(Map<String, dynamic> referral) async {
    final referralDate =
        DateTime.tryParse(referral['referralDate']?.toString() ?? '') ??
        DateTime.now();
    final update = await showDialog<({int hospitalId, DateTime referralDate})>(
      context: context,
      builder: (_) => _ReferralEditDialog(
        hospitals: hospitals,
        hospitalId: (referral['toHospitalID'] as num).toInt(),
        referralDate: referralDate,
      ),
    );
    if (update == null) return;

    try {
      await ApiService.updateDoctorReferral(
        referralId: (referral['referralID'] as num).toInt(),
        hospitalId: update.hospitalId,
        referralDate: update.referralDate,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Referral updated successfully.')),
      );
      await _loadReferrals();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _cancelReferral(Map<String, dynamic> referral) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Referral'),
        content: const Text('Cancel this referral?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel Referral'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ApiService.cancelDoctorReferral(
        (referral['referralID'] as num).toInt(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Referral cancelled successfully.')),
      );
      await _loadReferrals();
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
        title: const Text('Referrals'),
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
                    controller: patientController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Patient ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: loading ? null : _loadReferrals,
                    icon: const Icon(Icons.search),
                    label: const Text('Load referrals'),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Create Referral',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: encounterController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Encounter ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: selectedHospitalId,
                    decoration: const InputDecoration(
                      labelText: 'Receiving hospital',
                      border: OutlineInputBorder(),
                    ),
                    items: hospitals
                        .map(
                          (hospital) => DropdownMenuItem<int>(
                            value: (hospital['hospitalID'] as num).toInt(),
                            child: Text(hospital['name']?.toString() ?? ''),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => selectedHospitalId = value),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: loading ? null : _createReferral,
                    icon: const Icon(Icons.send),
                    label: const Text('Create referral'),
                  ),
                ],
              ),
            ),
          ),
          if (error != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
            ),
          if (loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ...referrals.map(
            (referral) => Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.send),
                      title: Text(
                        referral['receivingHospital']?.toString() ??
                            'Receiving hospital',
                      ),
                      subtitle: Text(
                        'Referral #${referral['referralID']} · '
                        '${referral['status'] ?? 'Unknown'}\n'
                        'Encounter #${referral['encounterID']}',
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        onPressed: () => _editReferral(referral),
                        tooltip: 'Edit referral',
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        if ((referral['status']?.toString() ?? '')
                                .toLowerCase() ==
                            'pending')
                          TextButton(
                            onPressed: () =>
                                _updateReferralStatus(referral, 'Accepted'),
                            child: const Text('Accept'),
                          ),
                        if ((referral['status']?.toString() ?? '')
                                .toLowerCase() ==
                            'accepted')
                          TextButton(
                            onPressed: () =>
                                _updateReferralStatus(referral, 'Completed'),
                            child: const Text('Complete'),
                          ),
                        if (!['completed', 'cancelled'].contains(
                          (referral['status']?.toString() ?? '').toLowerCase(),
                        ))
                          TextButton(
                            onPressed: () => _cancelReferral(referral),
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
            ),
          ),
        ],
      ),
    );
  }
}
