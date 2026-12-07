import 'package:flutter/material.dart';

import '../services/admin_auth_service.dart';
import '../widgets/admin_management_dialogs.dart';

class AdminManagementScreen extends StatefulWidget {
  final String section;

  const AdminManagementScreen({super.key, required this.section});

  @override
  State<AdminManagementScreen> createState() => _AdminManagementScreenState();
}

class _HospitalFormDialog extends StatefulWidget {
  const _HospitalFormDialog({required this.item});

  final Map<String, dynamic>? item;

  @override
  State<_HospitalFormDialog> createState() => _HospitalFormDialogState();
}

class _HospitalFormDialogState extends State<_HospitalFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _facilityController;
  late final TextEditingController _careLevelController;
  late final TextEditingController _ownershipController;
  late final TextEditingController _addressController;
  late final TextEditingController _districtController;
  late final TextEditingController _provinceController;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameController = TextEditingController(text: item?['name']?.toString());
    _facilityController = TextEditingController(
      text: item?['facilityType']?.toString(),
    );
    _careLevelController = TextEditingController(
      text: item?['careLevel']?.toString(),
    );
    _ownershipController = TextEditingController(
      text: item?['ownership']?.toString(),
    );
    _addressController = TextEditingController(
      text: item?['address']?.toString(),
    );
    _districtController = TextEditingController(
      text: item?['district']?.toString(),
    );
    _provinceController = TextEditingController(
      text: item?['provinceRegion']?.toString(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _facilityController.dispose();
    _careLevelController.dispose();
    _ownershipController.dispose();
    _addressController.dispose();
    _districtController.dispose();
    _provinceController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop({
      'name': _nameController.text.trim(),
      'facilityType': _facilityController.text.trim(),
      'careLevel': _careLevelController.text.trim(),
      'ownership': _ownershipController.text.trim(),
      'address': _addressController.text.trim(),
      'district': _districtController.text.trim(),
      'provinceRegion': _provinceController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item == null ? 'Add Hospital' : 'Edit Hospital'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Name is required.'
                    : null,
              ),
              TextFormField(
                controller: _facilityController,
                decoration: const InputDecoration(labelText: 'Facility type'),
              ),
              TextFormField(
                controller: _careLevelController,
                decoration: const InputDecoration(labelText: 'Care level'),
              ),
              TextFormField(
                controller: _ownershipController,
                decoration: const InputDecoration(labelText: 'Ownership'),
              ),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
              TextFormField(
                controller: _districtController,
                decoration: const InputDecoration(labelText: 'District'),
              ),
              TextFormField(
                controller: _provinceController,
                decoration: const InputDecoration(labelText: 'Province/Region'),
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

class _AdminManagementScreenState extends State<AdminManagementScreen> {
  final _patientSearchController = TextEditingController();
  late Future<List<dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _patientSearchController.dispose();
    super.dispose();
  }

  void _load() {
    if (widget.section == 'Hospitals') {
      _future = AdminAuthService.fetchHospitals();
    } else if (widget.section == 'Staff') {
      _future = AdminAuthService.fetchStaff();
    } else if (widget.section == 'Patients') {
      _future = AdminAuthService.fetchPatients(
        search: _patientSearchController.text.trim(),
      );
    } else if (widget.section == 'Appointments') {
      _future = AdminAuthService.fetchAppointments();
    } else {
      _future = AdminAuthService.fetchAccreditation();
    }
  }

  void _refresh() {
    setState(_load);
  }

  Future<void> _showHospitalForm({Map<String, dynamic>? item}) async {
    final request = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _HospitalFormDialog(item: item),
    );
    if (request == null) return;

    try {
      if (item == null) {
        await AdminAuthService.createHospital(request);
      } else {
        await AdminAuthService.updateHospital(
          (item['hospitalID'] as num).toInt(),
          request,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            item == null
                ? 'Hospital created successfully.'
                : 'Hospital updated successfully.',
          ),
        ),
      );
      _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _showPatientForm({Map<String, dynamic>? patient}) async {
    final request = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => AdminPatientFormDialog(patient: patient),
    );
    if (request == null) return;

    try {
      if (patient == null) {
        await AdminAuthService.createPatient(request);
      } else {
        await AdminAuthService.updatePatient(
          (patient['patientID'] as num).toInt(),
          request,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            patient == null
                ? 'Patient created successfully.'
                : 'Patient updated successfully.',
          ),
        ),
      );
      _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _showStaffForm({Map<String, dynamic>? staff}) async {
    try {
      final hospitals = staff == null
          ? (await AdminAuthService.fetchHospitals())
                .map((item) => item as Map<String, dynamic>)
                .toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;

      final request = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (_) =>
            AdminStaffFormDialog(staff: staff, hospitals: hospitals),
      );
      if (request == null) return;

      if (staff == null) {
        await AdminAuthService.createStaff(request);
      } else {
        await AdminAuthService.updateStaff(
          (staff['staffID'] as num).toInt(),
          request,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            staff == null
                ? 'Staff member created successfully.'
                : 'Staff member updated successfully.',
          ),
        ),
      );
      _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _confirmDeleteHospital(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Hospital'),
        content: const Text(
          'Delete only if this hospital has no dependent records.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await AdminAuthService.deleteHospital(
        (item['hospitalID'] as num).toInt(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hospital deleted successfully.')),
      );
      _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deactivateStaff(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deactivate Staff'),
        content: Text(
          'Deactivate ${item['fullName']}? This preserves clinical history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await AdminAuthService.deactivateStaff((item['staffID'] as num).toInt());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Staff member deactivated.')),
      );
      _refresh();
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
        title: Text('${widget.section} Management'),
        backgroundColor: const Color(0xFF087F83),
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton:
          widget.section == 'Hospitals' ||
              widget.section == 'Patients' ||
              widget.section == 'Staff'
          ? FloatingActionButton(
              onPressed: () {
                if (widget.section == 'Hospitals') {
                  _showHospitalForm();
                } else if (widget.section == 'Patients') {
                  _showPatientForm();
                } else {
                  _showStaffForm();
                }
              },
              tooltip: switch (widget.section) {
                'Hospitals' => 'Add hospital',
                'Patients' => 'Add patient',
                _ => 'Add staff member',
              },
              child: const Icon(Icons.add),
            )
          : null,
      body: Column(
        children: [
          if (widget.section == 'Patients')
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _patientSearchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _refresh(),
                decoration: InputDecoration(
                  labelText: 'Search patients',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: _refresh,
                    tooltip: 'Search',
                    icon: const Icon(Icons.search),
                  ),
                ),
              ),
            ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final items = snapshot.data ?? [];
                if (items.isEmpty) {
                  return const Center(child: Text('No records found.'));
                }

                return RefreshIndicator(
                  onRefresh: () async => _refresh(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index] as Map<String, dynamic>;
                      final title = widget.section == 'Hospitals'
                          ? item['name']?.toString()
                          : widget.section == 'Staff'
                          ? item['fullName']?.toString()
                          : widget.section == 'Patients'
                          ? item['fullName']?.toString()
                          : widget.section == 'Appointments'
                          ? 'Appointment #${item['appointmentID']}'
                          : item['hospitalName']?.toString();

                      final subtitle = widget.section == 'Hospitals'
                          ? [
                              item['facilityType'],
                              item['district'],
                              item['provinceRegion'],
                            ].whereType<Object>().join(' · ')
                          : widget.section == 'Staff'
                          ? 'Staff ID: ${item['staffID']} · '
                                'Status: ${item['activeStatus'] ?? 'Unknown'}'
                          : widget.section == 'Patients'
                          ? 'Patient ID: ${item['patientID']} · '
                                'MRN: ${item['nationalMRNumber'] ?? 'Not available'}\n'
                                'Contact: ${item['contact'] ?? 'Not available'} · '
                                'Identity: ${item['identityVerificationStatus'] ?? 'Unknown'}'
                          : widget.section == 'Appointments'
                          ? 'Patient: ${item['patientName'] ?? 'Unknown'} · '
                                'Doctor: ${item['doctorName'] ?? 'Unknown'}\n'
                                'Hospital: ${item['hospitalName'] ?? 'Unknown'} · '
                                '${item['status'] ?? 'Unknown'} · '
                                '${item['appointmentDateTime'] ?? 'Date unavailable'}'
                          : '${item['accreditationBody'] ?? 'Accreditation'} · '
                                '${item['accreditationStatus'] ?? 'Unknown'}';

                      return Card(
                        child: ListTile(
                          leading: Icon(
                            widget.section == 'Hospitals'
                                ? Icons.local_hospital
                                : widget.section == 'Staff'
                                ? Icons.people
                                : widget.section == 'Patients'
                                ? Icons.person
                                : widget.section == 'Appointments'
                                ? Icons.calendar_month
                                : Icons.verified,
                          ),
                          title: Text(title ?? 'Not available'),
                          subtitle: Text(subtitle),
                          isThreeLine:
                              widget.section == 'Patients' ||
                              widget.section == 'Appointments',
                          trailing: widget.section == 'Hospitals'
                              ? PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showHospitalForm(item: item);
                                    } else if (value == 'delete') {
                                      _confirmDeleteHospital(item);
                                    }
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                  ],
                                )
                              : widget.section == 'Staff'
                              ? PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showStaffForm(staff: item);
                                    } else if (value == 'deactivate') {
                                      _deactivateStaff(item);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    if ((item['activeStatus']?.toString() ?? '')
                                            .toLowerCase() !=
                                        'inactive')
                                      const PopupMenuItem(
                                        value: 'deactivate',
                                        child: Text('Deactivate'),
                                      ),
                                  ],
                                )
                              : widget.section == 'Patients'
                              ? PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showPatientForm(patient: item);
                                    }
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                  ],
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
