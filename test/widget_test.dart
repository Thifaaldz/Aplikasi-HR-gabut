import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apps/main.dart';

void main() {
  testWidgets('admin login dan melihat semua menu', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    await tester.pumpWidget(const HrmApp());

    expect(find.text('Masuk HRM'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Administrator'), findsWidgets);
    expect(find.text('Karyawan'), findsWidgets);
    expect(find.text('Payroll'), findsWidgets);
    expect(find.text('Hadir Hari Ini'), findsOneWidget);
  });

  testWidgets('admin bisa menambah karyawan baru', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    await tester.pumpWidget(const HrmApp());

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Karyawan').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Dewi Lestari');
    await tester.enterText(find.byType(TextField).at(1), 'HR Manager');
    await tester.enterText(find.byType(TextField).at(2), 'People');
    await tester.tap(find.widgetWithText(FilledButton, 'Tambah'));
    await tester.pump();

    expect(find.text('Dewi Lestari'), findsOneWidget);
    expect(find.text('HR Manager - People'), findsOneWidget);
  });

  testWidgets('employee login hanya melihat menu self-service', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    await tester.pumpWidget(const HrmApp());

    await tester.tap(find.text('user1 / 123'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Andi Pratama'), findsWidgets);
    expect(find.text('Absensi'), findsWidgets);
    expect(find.text('Cuti & Izin'), findsWidgets);
    expect(find.text('Payroll'), findsNothing);
    expect(find.text('Karyawan'), findsNothing);
  });
}
