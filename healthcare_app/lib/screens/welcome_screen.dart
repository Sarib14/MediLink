import 'package:flutter/material.dart';

import 'role_selection_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // DOCTOR IMAGE AND HEALTHCARE FEATURES
              SizedBox(
                height: 270,
                width: double.infinity,
                child: Stack(
                  children: [
                    Image.asset(
                      'assets/images/doctor_header.png',
                      width: double.infinity,
                      height: 270,
                      fit: BoxFit.cover,
                    ),

                    Positioned(
                      left: 8,
                      top: 5,
                      bottom: 5,
                      width: 130,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          featureItem(
                            Icons.medical_services_outlined,
                            'Quality Care',
                          ),
                          featureItem(
                            Icons.verified_user_outlined,
                            'Better Health',
                          ),
                          featureItem(Icons.groups_outlined, 'Health for All'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // APPLICATION NAME
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 15),
                child: Text(
                  'National\nHealthcare System',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF102F50),
                    height: 1.15,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // TAGLINE
              const Text(
                'Your Health, Our Priority',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF009E9A),
                ),
              ),

              const SizedBox(height: 20),

              // DESCRIPTION
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 25),
                child: Text(
                  'A connected healthcare platform '
                  'for patients, doctors and '
                  'healthcare administrators.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: Color(0xFF183653),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // GET STARTED BUTTON
              SizedBox(
                width: 230,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RoleSelectionScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007C80),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Get Started',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // REUSABLE HEALTHCARE FEATURE
  Widget featureItem(IconData icon, String title) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 44,
          width: 44,
          decoration: const BoxDecoration(
            color: Color(0xFFBCEFF3),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 28, color: const Color(0xFF006D79)),
        ),
        const SizedBox(height: 5),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF102F50),
          ),
        ),
      ],
    );
  }
}
