import 'package:flutter/material.dart';

import '../models/patient_profile.dart';
import '../services/api_service.dart';

class PatientProfileScreen extends StatefulWidget {
  const PatientProfileScreen({super.key});

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileEditDialog extends StatefulWidget {
  const _PatientProfileEditDialog({required this.profile});

  final PatientProfile profile;

  @override
  State<_PatientProfileEditDialog> createState() =>
      _PatientProfileEditDialogState();
}

class _PatientProfileEditDialogState extends State<_PatientProfileEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _contactController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.fullName);
    _contactController = TextEditingController(text: widget.profile.contact);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop((
      fullName: _nameController.text.trim(),
      contact: _contactController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full name',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Full name is required.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contactController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Contact',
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

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  late Future<PatientProfile> profileFuture;

  @override
  void initState() {
    super.initState();
    profileFuture = ApiService.fetchMyProfile();
  }

  // RELOAD PATIENT PROFILE
  void loadProfile() {
    setState(() {
      profileFuture = ApiService.fetchMyProfile();
    });
  }

  Future<void> _editProfile(PatientProfile profile) async {
    final update = await showDialog<({String fullName, String contact})>(
      context: context,
      builder: (_) => _PatientProfileEditDialog(profile: profile),
    );
    if (update == null) return;

    try {
      await ApiService.updateMyProfile(
        fullName: update.fullName,
        contact: update.contact,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
      loadProfile();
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
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: Color(0xFF102F50),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF102F50)),
      ),

      body: FutureBuilder<PatientProfile>(
        future: profileFuture,

        builder: (context, snapshot) {
          // LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF087F83)),
            );
          }

          // ERROR
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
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
                      'Unable to load profile',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF102F50),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text('${snapshot.error}', textAlign: TextAlign.center),

                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: loadProfile,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final profile = snapshot.data;

          if (profile == null) {
            return const Center(child: Text('Patient profile not found.'));
          }

          // DISPLAY PATIENT PROFILE
          return RefreshIndicator(
            color: const Color(0xFF087F83),

            onRefresh: () async {
              final request = ApiService.fetchMyProfile();

              setState(() {
                profileFuture = request;
              });

              try {
                await request;
              } catch (_) {
                // FutureBuilder displays the error.
              }
            },

            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),

              child: Column(
                children: [
                  // PROFILE HEADER
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),

                    child: Column(
                      children: [
                        Container(
                          height: 85,
                          width: 85,

                          decoration: BoxDecoration(
                            color: const Color(0xFFE5F4F5),
                            borderRadius: BorderRadius.circular(25),
                          ),

                          child: const Icon(
                            Icons.person,
                            size: 55,
                            color: Color(0xFF087F83),
                          ),
                        ),

                        const SizedBox(height: 15),

                        Text(
                          profile.fullName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF102F50),
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Patient ID: ${profile.patientId}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () => _editProfile(profile),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit profile'),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // PERSONAL INFORMATION
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Personal Information',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF102F50),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  profileDetail(
                    Icons.person_outline,
                    'Full Name',
                    profile.fullName,
                  ),

                  profileDetail(
                    Icons.badge_outlined,
                    'Medical Record Number',
                    profile.nationalMRNumber,
                  ),

                  profileDetail(
                    Icons.cake_outlined,
                    'Date of Birth',
                    profile.dateOfBirth,
                  ),

                  profileDetail(
                    Icons.phone_android,
                    'Contact Number',
                    profile.contact,
                  ),

                  profileDetail(
                    Icons.verified_user_outlined,
                    'Identity Verification',
                    profile.identityVerificationStatus,
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'National Healthcare System',
                    style: TextStyle(fontSize: 13, color: Colors.black45),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // PROFILE INFORMATION CARD
  Widget profileDetail(IconData icon, String title, String? value) {
    final displayValue = value == null || value.isEmpty
        ? 'Not available'
        : value;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),

      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,

            decoration: BoxDecoration(
              color: const Color(0xFFE5F4F5),
              borderRadius: BorderRadius.circular(12),
            ),

            child: Icon(icon, color: const Color(0xFF087F83)),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),

                const SizedBox(height: 5),

                Text(
                  displayValue,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF102F50),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
