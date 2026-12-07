import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthcare_app/screens/admin_dashboard_screen.dart';
import 'package:healthcare_app/screens/admin_management_screen.dart';
import 'package:healthcare_app/screens/admin_reports_screen.dart';
import 'package:healthcare_app/screens/doctor_appointments_screen.dart';
import 'package:healthcare_app/screens/doctor_dashboard_screen.dart';
import 'package:healthcare_app/screens/doctor_encounters_screen.dart';
import 'package:healthcare_app/screens/doctor_lab_orders_screen.dart';
import 'package:healthcare_app/screens/doctor_patient_records_screen.dart';
import 'package:healthcare_app/screens/doctor_prescriptions_screen.dart';
import 'package:healthcare_app/screens/doctor_referrals_screen.dart';
import 'package:healthcare_app/screens/hospital_list_screen.dart';

void main() {
  testWidgets('doctor dashboard cards open every available section', (
    tester,
  ) async {
    final destinations = <(String, Type)>[
      ('Encounters', DoctorEncountersScreen),
      ('Appointments', DoctorAppointmentsScreen),
      ('Patient Records', DoctorPatientRecordsScreen),
      ('Prescriptions', DoctorPrescriptionsScreen),
      ('Lab Orders', DoctorLabOrdersScreen),
      ('Referrals', DoctorReferralsScreen),
      ('Hospitals', HospitalListScreen),
    ];

    for (final (label, destination) in destinations) {
      await tester.pumpWidget(
        MaterialApp(key: UniqueKey(), home: const DoctorDashboardScreen()),
      );
      final tileLabel = find.text(label);
      await tester.ensureVisible(tileLabel);
      await tester.tap(tileLabel);
      await tester.pump();
      expect(
        tester.state<NavigatorState>(find.byType(Navigator)).canPop(),
        isTrue,
        reason: label,
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(destination), findsOneWidget, reason: label);
    }
  });

  testWidgets('administrator cards open management and reports sections', (
    tester,
  ) async {
    for (final section in [
      'Hospitals',
      'Patients',
      'Staff',
      'Appointments',
      'Accreditation',
    ]) {
      await tester.pumpWidget(
        MaterialApp(key: UniqueKey(), home: const AdminDashboardScreen()),
      );
      final tileLabel = find.text(section);
      await tester.ensureVisible(tileLabel);
      await tester.tap(tileLabel);
      await tester.pump();
      expect(
        tester.state<NavigatorState>(find.byType(Navigator)).canPop(),
        isTrue,
        reason: section,
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(AdminManagementScreen), findsOneWidget);
      expect(find.text('$section Management'), findsOneWidget);
    }

    await tester.pumpWidget(
      MaterialApp(key: UniqueKey(), home: const AdminDashboardScreen()),
    );
    final reportsLabel = find.text('Reports');
    await tester.ensureVisible(reportsLabel);
    await tester.tap(reportsLabel);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(AdminReportsScreen), findsOneWidget);
  });
}
