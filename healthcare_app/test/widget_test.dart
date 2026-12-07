import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthcare_app/main.dart';

void main() {
  testWidgets(
    'National Healthcare System app starts',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const NationalHealthcareApp(),
      );

      expect(
        find.byType(MaterialApp),
        findsOneWidget,
      );
    },
  );
}