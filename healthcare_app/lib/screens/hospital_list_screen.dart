import 'package:flutter/material.dart';

import '../models/hospital.dart';
import '../services/api_service.dart';
import 'hospital_details_screen.dart';

class HospitalListScreen extends StatefulWidget {
  const HospitalListScreen({super.key});

  @override
  State<HospitalListScreen> createState() => _HospitalListScreenState();
}

class _HospitalListScreenState extends State<HospitalListScreen> {
  late Future<List<Hospital>> hospitalFuture;

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    hospitalFuture = ApiService.fetchHospitals();
  }

  // RELOAD HOSPITAL RECORDS
  void loadHospitals() {
    setState(() {
      hospitalFuture = ApiService.fetchHospitals();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),

      // APP BAR
      appBar: AppBar(
        title: const Text(
          'Available Hospitals',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF102F50),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF102F50)),
      ),

      // FETCH HOSPITAL DATA
      body: FutureBuilder<List<Hospital>>(
        future: hospitalFuture,

        builder: (context, snapshot) {
          // LOADING INDICATOR
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF087F83)),
            );
          }

          // ERROR MESSAGE
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 55,
                      color: Colors.red,
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Unable to load hospitals',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text('${snapshot.error}', textAlign: TextAlign.center),

                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: loadHospitals,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          // GET HOSPITAL RECORDS
          final hospitals = snapshot.data ?? [];

          // FILTER HOSPITALS
          final query = searchQuery.trim().toLowerCase();

          final filteredHospitals = hospitals.where((hospital) {
            final searchableData = [
              hospital.name,
              hospital.district ?? '',
              hospital.provinceRegion ?? '',
              hospital.address ?? '',
              hospital.facilityType ?? '',
              hospital.careLevel ?? '',
              hospital.ownership ?? '',
            ].join(' ').toLowerCase();

            return searchableData.contains(query);
          }).toList();

          // HOSPITAL LIST
          return RefreshIndicator(
            color: const Color(0xFF087F83),

            // REFRESH DATA FROM API
            onRefresh: () async {
              final request = ApiService.fetchHospitals();

              setState(() {
                hospitalFuture = request;
              });

              try {
                await request;
              } catch (_) {
                // FutureBuilder displays the error.
              }
            },

            child: Column(
              children: [
                // SEARCH FIELD
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),

                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },

                    decoration: InputDecoration(
                      hintText: 'Search hospitals, cities...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF087F83),
                      ),

                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                setState(() {
                                  searchQuery = '';
                                });
                              },
                            )
                          : null,

                      filled: true,
                      fillColor: Colors.white,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),

                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                // HOSPITAL RECORDS
                Expanded(
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),

                    itemCount: filteredHospitals.isEmpty
                        ? 1
                        : filteredHospitals.length,

                    itemBuilder: (context, index) {
                      // NO MATCHING RECORDS
                      if (filteredHospitals.isEmpty) {
                        return SizedBox(
                          height: 220,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.search_off,
                                  size: 55,
                                  color: Colors.black38,
                                ),

                                const SizedBox(height: 12),

                                Text(
                                  searchQuery.trim().isEmpty
                                      ? 'No hospitals available.'
                                      : 'No hospitals found.',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      final hospital = filteredHospitals[index];

                      // HOSPITAL CARD
                      return Card(
                        color: Colors.white,
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 15),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),

                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),

                          // OPEN HOSPITAL DETAILS
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    HospitalDetailsScreen(hospital: hospital),
                              ),
                            );
                          },

                          child: Padding(
                            padding: const EdgeInsets.all(17),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                // HOSPITAL NAME
                                Row(
                                  children: [
                                    Container(
                                      height: 48,
                                      width: 48,

                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE5F4F5),
                                        borderRadius: BorderRadius.circular(12),
                                      ),

                                      child: const Icon(
                                        Icons.local_hospital,
                                        color: Color(0xFF087F83),
                                        size: 28,
                                      ),
                                    ),

                                    const SizedBox(width: 13),

                                    Expanded(
                                      child: Text(
                                        hospital.name,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF102F50),
                                        ),
                                      ),
                                    ),

                                    const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 16,
                                      color: Color(0xFF087F83),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 15),

                                // HOSPITAL ID
                                Text(
                                  'Hospital ID: ${hospital.hospitalId}',
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontSize: 13,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                // HOSPITAL LOCATION
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 18,
                                      color: Color(0xFF087F83),
                                    ),

                                    const SizedBox(width: 6),

                                    Expanded(
                                      child: Text(
                                        '${hospital.district ?? ''}, '
                                        '${hospital.provinceRegion ?? ''}',
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // FACILITY TYPE
                                Text(
                                  'Facility: ${hospital.facilityType ?? 'Not specified'}',
                                  style: const TextStyle(fontSize: 13),
                                ),

                                const SizedBox(height: 5),

                                // OWNERSHIP
                                Text(
                                  'Ownership: ${hospital.ownership ?? 'Not specified'}',
                                  style: const TextStyle(fontSize: 13),
                                ),

                                const SizedBox(height: 5),

                                // CARE LEVEL
                                Text(
                                  'Care Level: ${hospital.careLevel ?? 'Not specified'}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
