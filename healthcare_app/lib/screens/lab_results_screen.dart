import 'package:flutter/material.dart';

import '../models/lab_result.dart';
import '../services/api_service.dart';

class LabResultsScreen extends StatefulWidget {
  const LabResultsScreen({super.key});

  @override
  State<LabResultsScreen> createState() => _LabResultsScreenState();
}

class _LabResultsScreenState extends State<LabResultsScreen> {
  late Future<List<LabResult>> _labResultsFuture;

  @override
  void initState() {
    super.initState();
    _loadLabResults();
  }

  void _loadLabResults() {
    _labResultsFuture = ApiService.fetchMyLabResults();
  }

  Future<void> _refreshLabResults() async {
    setState(() {
      _loadLabResults();
    });

    await _labResultsFuture;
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

  Color _statusColor(String? status) {
    final value = status?.toLowerCase() ?? '';

    if (value.contains('normal') || value.contains('completed')) {
      return Colors.green;
    }

    if (value.contains('high') ||
        value.contains('low') ||
        value.contains('abnormal') ||
        value.contains('critical')) {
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
            width: 125,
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

  Widget _buildLabResultCard(LabResult result) {
    final status = result.resultStatus ?? 'Not specified';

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
                  child: Icon(Icons.biotech, color: Color(0xFF648C78)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    result.testName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF294D3B),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            _detailRow('Result ID', result.resultId.toString()),

            _detailRow('Specimen', result.specimenType ?? 'Not available'),

            _detailRow('Encounter', result.encounterType ?? 'Not available'),

            _detailRow(
              'Test Date',
              _formatDate(result.resultDateTime ?? result.orderDateTime),
            ),

            const Divider(height: 22),

            const Text(
              'Test Result',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF294D3B),
              ),
            ),

            const SizedBox(height: 8),

            _detailRow('Result Value', result.resultValue ?? 'Not available'),

            _detailRow('Units', result.units ?? 'Not available'),

            _detailRow(
              'Reference Range',
              result.referenceRange ?? 'Not available',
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
          'Lab Results',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF648C78),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<List<LabResult>>(
        future: _labResultsFuture,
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
                      'Unable to load lab results.',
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
                          _loadLabResults();
                        });
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final results = snapshot.data ?? [];

          if (results.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshLabResults,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 150),
                  Icon(Icons.biotech_outlined, size: 65, color: Colors.grey),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'No lab results available.',
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshLabResults,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Your Lab Results (${results.length})',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF294D3B),
                  ),
                ),
                const SizedBox(height: 16),

                ...results.map(_buildLabResultCard),
              ],
            ),
          );
        },
      ),
    );
  }
}
