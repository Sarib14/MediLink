import 'package:flutter/material.dart';

import '../models/prescription.dart';
import '../services/api_service.dart';

class PrescriptionsScreen extends StatefulWidget {
  const PrescriptionsScreen({super.key});

  @override
  State<PrescriptionsScreen> createState() => _PrescriptionsScreenState();
}

class _PrescriptionsScreenState extends State<PrescriptionsScreen> {
  late Future<List<Prescription>> prescriptionsFuture;

  @override
  void initState() {
    super.initState();
    prescriptionsFuture = ApiService.fetchMyPrescriptions();
  }

  void refreshPrescriptions() {
    setState(() {
      prescriptionsFuture = ApiService.fetchMyPrescriptions();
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

  Widget detailRow(String title, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              '$title:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF294D3B),
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value == null || value.isEmpty ? 'Not available' : value,
              style: const TextStyle(fontSize: 13, color: Color(0xFF68766D)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),

      appBar: AppBar(
        title: const Text('My Prescriptions'),
        backgroundColor: const Color(0xFF648C78),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      body: FutureBuilder<List<Prescription>>(
        future: prescriptionsFuture,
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
                      'Unable to load prescriptions.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: refreshPrescriptions,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final prescriptions = snapshot.data ?? [];

          if (prescriptions.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                refreshPrescriptions();
                await prescriptionsFuture;
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 140),
                  Icon(
                    Icons.medication_outlined,
                    size: 65,
                    color: Color(0xFF648C78),
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'No prescriptions found.',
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
              refreshPrescriptions();
              await prescriptionsFuture;
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: prescriptions.length,
              itemBuilder: (context, index) {
                final prescription = prescriptions[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  color: Colors.white,
                  elevation: 2,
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
                              Icons.medication,
                              color: Color(0xFF648C78),
                              size: 27,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Prescription #${prescription.prescriptionId}',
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
                          'Date',
                          formatDate(prescription.prescribedDate),
                        ),

                        detailRow('Status', prescription.status),

                        detailRow('Visit Type', prescription.encounterType),

                        const SizedBox(height: 12),

                        const Text(
                          'Prescribed Medicines',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF294D3B),
                          ),
                        ),

                        const SizedBox(height: 10),

                        if (prescription.medicines.isEmpty)
                          const Text(
                            'No medicine details available.',
                            style: TextStyle(color: Colors.grey),
                          ),

                        ...prescription.medicines.map((medicine) {
                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F7F2),
                              borderRadius: BorderRadius.circular(10),
                            ),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  medicine.medicineName,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF294D3B),
                                  ),
                                ),

                                if (medicine.medicineId != null)
                                  detailRow('Medicine ID', medicine.medicineId),

                                detailRow('Dose', medicine.dose),
                                detailRow('Route', medicine.route),
                                detailRow('Frequency', medicine.frequency),
                                detailRow('Duration', medicine.duration),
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
}
