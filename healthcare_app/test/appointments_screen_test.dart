import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthcare_app/screens/appointments_screen.dart';

void main() {
  testWidgets('booking dialog can select date and time and submit', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AppointmentsScreen()));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byTooltip('Book appointment'));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.enterText(find.byType(TextField).at(0), '1');
    await tester.enterText(find.byType(TextField).at(1), '2');
    await tester.tap(find.text('Select date and time'));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text(DateTime.now().day.toString()).last);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('OK'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(
      find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.text('OK'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Book'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
  });
}
