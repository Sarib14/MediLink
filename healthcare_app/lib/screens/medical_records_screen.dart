import 'package:flutter/material.dart';

import '../models/medical_record.dart';
import '../services/api_service.dart';

class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({super.key});

  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen> {
  late Future<List<MedicalRecord>> recordsFuture;

  @override
  void initState() {
    super.initState();
    recordsFuture = ApiService.fetchMyMedicalRecords();
  }

  void refreshRecords() {
    setState(() {
      recordsFuture = ApiService.fetchMyMedicalRecords();
    });
  }

  String formatDate(String? date) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text('Medical Records'),
        backgroundColor: const Color(0xFF648C78),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: FutureBuilder<List<MedicalRecord>>(
        future: recordsFuture,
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
                      size: 55,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load medical records.',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: refreshRecords,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF648C78),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final records = snapshot.data ?? [];

          if (records.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                refreshRecords();
                await recordsFuture;
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 130),
                  Icon(Icons.folder_open, size: 65, color: Color(0xFF648C78)),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'No medical records found.',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              refreshRecords();
              await recordsFuture;
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: records.length,
              itemBuilder: (context, index) {
                final record = records[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 2,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.medical_services,
                              color: Color(0xFF648C78),
                              size: 26,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                record.encounterType ?? 'Medical Visit',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF294D3B),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const Divider(height: 24),

                        detailRow(
                          Icons.calendar_today,
                          'Visit Date',
                          formatDate(record.startDateTime),
                        ),

                        const SizedBox(height: 12),

                        detailRow(
                          Icons.local_hospital,
                          'Hospital',
                          record.hospitalName,
                        ),

                        const SizedBox(height: 12),

                        detailRow(
                          Icons.location_on,
                          'Location',
                          [record.hospitalDistrict, record.hospitalProvince]
                              .where(
                                (value) => value != null && value.isNotEmpty,
                              )
                              .join(', '),
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          'Diagnoses',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF294D3B),
                          ),
                        ),

                        const SizedBox(height: 10),

                        if (record.diagnoses.isEmpty)
                          const Text(
                            'No diagnoses recorded.',
                            style: TextStyle(color: Colors.grey),
                          ),

                        ...record.diagnoses.map((diagnosis) {
                          final isPrimary =
                              diagnosis.primaryFlag?.toLowerCase() == 'yes' ||
                              diagnosis.primaryFlag == '1' ||
                              diagnosis.primaryFlag?.toLowerCase() == 'true';

                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F7F2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  diagnosis.icd11Title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'ICD-11 Code: ${diagnosis.icd11Identifier}',
                                  style: const TextStyle(
                                    color: Color(0xFF68766D),
                                  ),
                                ),
                                if (diagnosis.primaryFlag != null)
                                  Text(
                                    'Primary: ${isPrimary ? 'Yes' : diagnosis.primaryFlag}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF648C78),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget detailRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: const Color(0xFF648C78)),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 14, color: Color(0xFF68766D)),
              children: [
                TextSpan(
                  text: '$title: ',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF294D3B),
                  ),
                ),
                TextSpan(text: value.isEmpty ? 'Not available' : value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
