import 'package:flutter/material.dart';

import '../services/api_service.dart';

class DoctorLabOrdersScreen extends StatefulWidget {
  const DoctorLabOrdersScreen({super.key});

  @override
  State<DoctorLabOrdersScreen> createState() => _DoctorLabOrdersScreenState();
}

class _LabResultDialog extends StatefulWidget {
  const _LabResultDialog({this.initialResult, this.requireValue = false});

  final Map<String, dynamic>? initialResult;
  final bool requireValue;

  @override
  State<_LabResultDialog> createState() => _LabResultDialogState();
}

class _LabResultDialogState extends State<_LabResultDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _valueController;
  late final TextEditingController _unitsController;
  late final TextEditingController _rangeController;

  @override
  void initState() {
    super.initState();
    final result = widget.initialResult;
    _valueController = TextEditingController(
      text: result?['resultValue']?.toString(),
    );
    _unitsController = TextEditingController(
      text: result?['units']?.toString(),
    );
    _rangeController = TextEditingController(
      text: result?['referenceRange']?.toString(),
    );
  }

  @override
  void dispose() {
    _valueController.dispose();
    _unitsController.dispose();
    _rangeController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop({
      'resultValue': _valueController.text.trim(),
      'units': _unitsController.text.trim(),
      'referenceRange': _rangeController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialResult != null;
    return AlertDialog(
      title: Text(
        isEditing ? 'Edit Laboratory Result' : 'Enter Laboratory Result',
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _valueController,
              decoration: const InputDecoration(
                labelText: 'Result value',
                border: OutlineInputBorder(),
              ),
              validator: widget.requireValue
                  ? (value) => value == null || value.trim().isEmpty
                        ? 'Result value is required.'
                        : null
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _unitsController,
              decoration: const InputDecoration(
                labelText: 'Units',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _rangeController,
              decoration: const InputDecoration(
                labelText: 'Reference range',
                border: OutlineInputBorder(),
              ),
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

class _DoctorLabOrdersScreenState extends State<DoctorLabOrdersScreen> {
  final patientController = TextEditingController();
  final encounterController = TextEditingController();
  List<dynamic> tests = [];
  List<dynamic> orders = [];
  int? selectedTestId;
  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadTests();
  }

  @override
  void dispose() {
    patientController.dispose();
    encounterController.dispose();
    super.dispose();
  }

  Future<void> _loadTests() async {
    try {
      final data = await ApiService.fetchDoctorLabTests();
      if (!mounted) return;
      setState(() => tests = data);
    } catch (error) {
      if (!mounted) return;
      setState(() => this.error = error.toString());
    }
  }

  Future<void> _loadOrders() async {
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
      final data = await ApiService.fetchDoctorLabOrders(patientId);
      if (!mounted) return;
      setState(() {
        orders = data;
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

  Future<void> _createOrder() async {
    final encounterId = int.tryParse(encounterController.text.trim());
    if (encounterId == null || selectedTestId == null) {
      setState(() => error = 'Enter an encounter ID and select a test.');
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      await ApiService.createDoctorLabOrder(
        encounterId: encounterId,
        testId: selectedTestId!,
      );
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lab order created successfully.')),
      );
      await _loadOrders();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        this.error = error.toString();
        loading = false;
      });
    }
  }

  Future<void> _updateOrderStatus(
    Map<String, dynamic> order,
    String status,
  ) async {
    try {
      await ApiService.updateDoctorLabOrderStatus(
        labOrderId: (order['labOrderID'] as num).toInt(),
        status: status,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lab order $status successfully.')),
      );
      await _loadOrders();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _enterResult(Map<String, dynamic> order) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _LabResultDialog(requireValue: true),
    );
    if (result == null) return;

    try {
      await ApiService.createDoctorLabResult(
        labOrderId: (order['labOrderID'] as num).toInt(),
        resultValue: result['resultValue']!,
        units: result['units']!,
        referenceRange: result['referenceRange']!,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Laboratory result saved.')));
      await _loadOrders();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _editResult(Map<String, dynamic> result) async {
    final update = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _LabResultDialog(initialResult: result),
    );
    if (update == null) return;

    try {
      await ApiService.updateDoctorLabResult(
        resultId: (result['resultID'] as num).toInt(),
        resultValue: update['resultValue']!,
        units: update['units']!,
        referenceRange: update['referenceRange']!,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laboratory result updated.')),
      );
      await _loadOrders();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteResult(Map<String, dynamic> result) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Laboratory Result'),
        content: const Text('Delete this result record?'),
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
      await ApiService.deleteDoctorLabResult(
        (result['resultID'] as num).toInt(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laboratory result deleted.')),
      );
      await _loadOrders();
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
        title: const Text('Lab Orders'),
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
                    onPressed: loading ? null : _loadOrders,
                    icon: const Icon(Icons.search),
                    label: const Text('Load lab orders'),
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
                    'Create Lab Order',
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
                    initialValue: selectedTestId,
                    decoration: const InputDecoration(
                      labelText: 'Laboratory test',
                      border: OutlineInputBorder(),
                    ),
                    items: tests
                        .map(
                          (test) => DropdownMenuItem<int>(
                            value: (test['testID'] as num).toInt(),
                            child: Text(test['testName']?.toString() ?? ''),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => selectedTestId = value),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: loading ? null : _createOrder,
                    icon: const Icon(Icons.add),
                    label: const Text('Create lab order'),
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
          ...orders.map(
            (order) => Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.science),
                      title: Text(order['testName']?.toString() ?? ''),
                      subtitle: Text(
                        'Order #${order['labOrderID']} · '
                        '${order['status'] ?? 'Unknown'}\n'
                        'Encounter #${order['encounterID']}',
                      ),
                      isThreeLine: true,
                    ),
                    if ((order['results'] as List<dynamic>? ?? []).isNotEmpty)
                      ...((order['results'] as List<dynamic>).map(
                        (result) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(
                              result['resultValue']?.toString() ??
                                  'No result value',
                            ),
                            subtitle: Text(
                              '${result['units'] ?? ''} '
                              '${result['referenceRange'] == null ? '' : '· Reference: ${result['referenceRange']}'}',
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _editResult(result as Map<String, dynamic>);
                                } else if (value == 'delete') {
                                  _deleteResult(result as Map<String, dynamic>);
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
                            ),
                          ),
                        ),
                      )),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () =>
                              _updateOrderStatus(order, 'Collected'),
                          child: const Text('Collected'),
                        ),
                        TextButton(
                          onPressed: () =>
                              _updateOrderStatus(order, 'In Progress'),
                          child: const Text('In progress'),
                        ),
                        TextButton(
                          onPressed: () => _enterResult(order),
                          child: const Text('Enter result'),
                        ),
                        TextButton(
                          onPressed: () =>
                              _updateOrderStatus(order, 'Cancelled'),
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
