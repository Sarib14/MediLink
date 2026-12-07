import 'package:flutter/material.dart';

import '../models/hospital.dart';

class HospitalDetailsScreen extends StatelessWidget {
  final Hospital hospital;

  const HospitalDetailsScreen({super.key, required this.hospital});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),

      appBar: AppBar(
        title: const Text(
          'Hospital Details',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF102F50),
          ),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 90,
                width: 90,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F4F5),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Icon(
                  Icons.local_hospital,
                  color: Color(0xFF087F83),
                  size: 55,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Center(
              child: Text(
                hospital.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF102F50),
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Hospital Information',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF102F50),
              ),
            ),

            const SizedBox(height: 15),

            detailRow('Hospital ID', hospital.hospitalId.toString()),
            detailRow('Hospital Name', hospital.name),
            detailRow('Facility Type', hospital.facilityType),
            detailRow('Care Level', hospital.careLevel),
            detailRow('Ownership', hospital.ownership),
            detailRow('Address', hospital.address),
            detailRow('District', hospital.district),
            detailRow('Province / Region', hospital.provinceRegion),
          ],
        ),
      ),
    );
  }

  Widget detailRow(String title, String? value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.black54, fontSize: 13),
          ),

          const SizedBox(height: 5),

          Text(
            value ?? 'Not available',
            style: const TextStyle(
              color: Color(0xFF102F50),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
