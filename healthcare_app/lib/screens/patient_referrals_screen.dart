import 'package:flutter/material.dart';

import '../services/api_service.dart';

class PatientReferralsScreen extends StatefulWidget {
  const PatientReferralsScreen({super.key});

  @override
  State<PatientReferralsScreen> createState() => _PatientReferralsScreenState();
}

class _PatientReferralsScreenState extends State<PatientReferralsScreen> {
  late Future<List<dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchMyReferrals();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),
      appBar: AppBar(
        title: const Text('My Referrals'),
        backgroundColor: const Color(0xFF648C78),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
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

          final referrals = snapshot.data ?? [];
          if (referrals.isEmpty) {
            return const Center(child: Text('No referrals found.'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() => _future = ApiService.fetchMyReferrals());
              await _future;
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: referrals
                  .map(
                    (referral) => Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.send,
                          color: Color(0xFF087F83),
                        ),
                        title: Text(
                          referral['receivingHospital']?.toString() ??
                              'Receiving hospital',
                        ),
                        subtitle: Text(
                          'Status: ${referral['status'] ?? 'Unknown'}\n'
                          'Referral date: '
                          '${referral['referralDate'] ?? 'Not available'}',
                        ),
                        isThreeLine: true,
                      ),
                    ),
                  )
                  .toList(),
            ),
          );
        },
      ),
    );
  }
}
