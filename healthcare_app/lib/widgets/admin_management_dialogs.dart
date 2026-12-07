import 'package:flutter/material.dart';

class AdminPatientFormDialog extends StatefulWidget {
  const AdminPatientFormDialog({super.key, this.patient});

  final Map<String, dynamic>? patient;

  @override
  State<AdminPatientFormDialog> createState() => _AdminPatientFormDialogState();
}

class _AdminPatientFormDialogState extends State<AdminPatientFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _mrnController;
  late final TextEditingController _contactController;
  late final TextEditingController _statusController;
  DateTime? _dateOfBirth;

  @override
  void initState() {
    super.initState();
    final patient = widget.patient;
    _nameController = TextEditingController(
      text: patient?['fullName']?.toString(),
    );
    _mrnController = TextEditingController(
      text: patient?['nationalMRNumber']?.toString(),
    );
    _contactController = TextEditingController(
      text: patient?['contact']?.toString(),
    );
    _statusController = TextEditingController(
      text: patient?['identityVerificationStatus']?.toString() ?? 'Pending',
    );
    final date = patient?['dateOfBirth']?.toString();
    _dateOfBirth = date == null ? null : DateTime.tryParse(date);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mrnController.dispose();
    _contactController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  Future<void> _selectDateOfBirth() async {
    final now = DateTime.now();
    final storedDate = _dateOfBirth;
    final initialDate =
        storedDate == null ||
            storedDate.isAfter(now) ||
            storedDate.isBefore(DateTime(1900))
        ? now
        : storedDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    setState(() => _dateOfBirth = date);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final request = <String, dynamic>{
      'fullName': _nameController.text.trim(),
      'contact': _contactController.text.trim(),
      'identityVerificationStatus': _statusController.text.trim(),
    };
    if (widget.patient == null) {
      request['nationalMRNumber'] = _mrnController.text.trim();
      request['dateOfBirth'] = _dateOfBirth?.toIso8601String().split('T').first;
    }

    Navigator.of(context).pop(request);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.patient != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit Patient' : 'Add Patient'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Full name is required.'
                    : null,
              ),
              if (!isEditing) ...[
                TextFormField(
                  controller: _mrnController,
                  decoration: const InputDecoration(
                    labelText: 'Medical record number',
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _selectDateOfBirth,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    _dateOfBirth == null
                        ? 'Optional date of birth'
                        : '${_dateOfBirth!.year}-'
                              '${_dateOfBirth!.month.toString().padLeft(2, '0')}-'
                              '${_dateOfBirth!.day.toString().padLeft(2, '0')}',
                  ),
                ),
              ],
              TextFormField(
                controller: _contactController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Contact'),
              ),
              TextFormField(
                controller: _statusController,
                decoration: const InputDecoration(
                  labelText: 'Identity verification status',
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
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

class AdminStaffFormDialog extends StatefulWidget {
  const AdminStaffFormDialog({
    super.key,
    this.staff,
    this.hospitals = const [],
  });

  final Map<String, dynamic>? staff;
  final List<Map<String, dynamic>> hospitals;

  @override
  State<AdminStaffFormDialog> createState() => _AdminStaffFormDialogState();
}

class _AdminStaffFormDialogState extends State<AdminStaffFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _registrationController;
  late final TextEditingController _contactController;
  int? _hospitalId;
  String? _role;
  String _activeStatus = 'Active';

  static const _roles = ['Physician', 'Admin', 'Nurse', 'Lab Technician'];

  @override
  void initState() {
    super.initState();
    final staff = widget.staff;
    _nameController = TextEditingController(
      text: staff?['fullName']?.toString(),
    );
    _registrationController = TextEditingController(
      text: staff?['professionalRegistrationNo']?.toString(),
    );
    _contactController = TextEditingController(
      text: staff?['contact']?.toString(),
    );
    final status = staff?['activeStatus']?.toString();
    _activeStatus = status?.toLowerCase() == 'inactive' ? 'Inactive' : 'Active';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _registrationController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final request = <String, dynamic>{
      'fullName': _nameController.text.trim(),
      'professionalRegistrationNo': _registrationController.text.trim(),
      'contact': _contactController.text.trim(),
    };
    if (widget.staff == null) {
      request['hospitalId'] = _hospitalId;
      request['role'] = _role;
    } else {
      request['activeStatus'] = _activeStatus;
    }
    Navigator.of(context).pop(request);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.staff != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit Staff Member' : 'Add Staff Member'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Full name is required.'
                    : null,
              ),
              TextFormField(
                controller: _registrationController,
                decoration: const InputDecoration(
                  labelText: 'Professional registration number',
                ),
                validator: (value) {
                  if (!isEditing &&
                      (_role == 'Physician' || _role == 'Admin') &&
                      (value == null || value.trim().isEmpty)) {
                    return 'Registration number is required for this role.';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _contactController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Contact'),
              ),
              if (isEditing)
                DropdownButtonFormField<String>(
                  initialValue: _activeStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    DropdownMenuItem(value: 'Active', child: Text('Active')),
                    DropdownMenuItem(
                      value: 'Inactive',
                      child: Text('Inactive'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _activeStatus = value);
                    }
                  },
                )
              else ...[
                DropdownButtonFormField<int>(
                  initialValue: _hospitalId,
                  decoration: const InputDecoration(
                    labelText: 'Assigned hospital',
                  ),
                  items: widget.hospitals
                      .map(
                        (hospital) => DropdownMenuItem<int>(
                          value: (hospital['hospitalID'] as num).toInt(),
                          child: Text(hospital['name']?.toString() ?? ''),
                        ),
                      )
                      .toList(),
                  validator: (value) =>
                      value == null ? 'Select an assigned hospital.' : null,
                  onChanged: (value) => setState(() => _hospitalId = value),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: _roles
                      .map(
                        (role) =>
                            DropdownMenuItem(value: role, child: Text(role)),
                      )
                      .toList(),
                  validator: (value) => value == null ? 'Select a role.' : null,
                  onChanged: (value) => setState(() => _role = value),
                ),
              ],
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
