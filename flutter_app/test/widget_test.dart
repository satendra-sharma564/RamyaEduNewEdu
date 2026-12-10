import 'package:flutter_test/flutter_test.dart';
import 'package:ramyaedu_app/main.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('RamyaEdu desktop dashboard launches successfully',
      (tester) async {
    // Desktop screen size for responsive layout testing.
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RamyaEduApp());
    await tester.pumpAndSettle();

    expect(find.text('RamyaEdu'), findsOneWidget);
    expect(find.text('Dashboard Overview'), findsOneWidget);
    expect(find.text('School Admin Panel'), findsOneWidget);
    expect(find.text('Total Students'), findsOneWidget);
  });
}
