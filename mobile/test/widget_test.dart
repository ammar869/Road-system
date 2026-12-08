import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rdrps_mobile/app/app.dart';
import 'package:rdrps_mobile/features/citizen/citizen_data.dart';
import 'package:rdrps_mobile/features/operations/operations_data.dart';

void main() {
  setUp(() {
    mockCitizenReports.reset();
    mockRoadWork.reset();
  });

  testWidgets('startup offers sign-in and account creation presentation',
      (tester) async {
    await tester.pumpWidget(const RdrpsApp());
    expect(find.text('Roads that work for everyone.'), findsOneWidget);
    expect(find.text('Explore without signing in'), findsOneWidget);

    await tester.tap(find.text('New here? Create a profile'));
    await tester.pumpAndSettle();
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Create demo profile'), findsOneWidget);
  });

  testWidgets('shows the citizen dashboard and report action', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _openDemo(tester);

    expect(find.text('Good morning, Ammar'), findsOneWidget);
    expect(find.text('Your activity'), findsOneWidget);
    expect(find.text('Report road damage'), findsOneWidget);
    expect(find.text('My reports'), findsOneWidget);
  });

  testWidgets('report wizard opens and shows its first step', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _openDemo(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Report road damage'));
    await tester.pumpAndSettle();

    expect(find.text('Where is the damage?'), findsOneWidget);
    expect(find.text('Area / sector'), findsOneWidget);
    expect(find.text('Road or street'), findsOneWidget);
    expect(find.text('Map preview'), findsOneWidget);
  });

  testWidgets('role navigation opens operations dashboards', (tester) async {
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _openDemo(tester);
    await tester.tap(find.text('Admin').last);
    await tester.pumpAndSettle();
    expect(find.text('Verification queue'), findsOneWidget);
    expect(find.text('Deep pothole near bus stop'), findsOneWidget);

    await tester.tap(find.text('Planner').last);
    await tester.pumpAndSettle();
    expect(find.text('Area maintenance'), findsOneWidget);
    expect(find.text('Reports by area'), findsOneWidget);
  });

  testWidgets('compact navigation can switch from citizen to admin',
      (tester) async {
    await _phone(tester);
    await tester.tap(find.text('Explore without signing in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin').last);
    await tester.pumpAndSettle();
    expect(find.text('Verification queue'), findsOneWidget);
  });

  testWidgets('wizard validates required location and description',
      (tester) async {
    await _phone(tester);
    await tester.tap(find.text('Explore without signing in'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Report road damage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Map preview'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Choose the area'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('F-7').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jinnah Super Market Road').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Map preview'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.textContaining('at least 10 characters'), findsOneWidget);
  });

  testWidgets('citizen report search filters by road name', (tester) async {
    await _phone(tester);
    await tester.tap(find.text('Explore without signing in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My reports').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Khattak');
    await tester.pumpAndSettle();
    expect(find.text('Cracked road surface'), findsOneWidget);
    expect(find.text('Deep pothole near bus stop'), findsNothing);
  });

  testWidgets('admin can verify a pending report', (tester) async {
    await _tablet(tester);
    await tester.tap(find.text('Explore without signing in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin').last);
    await tester.pumpAndSettle();
    expect(find.text('Deep pothole near bus stop'), findsOneWidget);
    await tester.tap(find.text('Verify report').first);
    await tester.pumpAndSettle();
    expect(find.text('Deep pothole near bus stop'), findsNothing);
  });

  testWidgets('supervisor assigns a verified report to a crew', (tester) async {
    await _tablet(tester);
    await tester.tap(find.text('Explore without signing in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supervisor').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assign team').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Repair team').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alpha Road Crew').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assign').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assigned work'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Alpha Road Crew'), findsWidgets);
  });

  testWidgets('crew can start and complete a task', (tester) async {
    await _tablet(tester);
    await tester.tap(find.text('Explore without signing in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Repair Team').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start work').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Crew arrived on site');
    await tester.tap(find.text('Start task'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark complete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete task'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Task history'));
    await tester.pumpAndSettle();
    expect(find.text('Surface wear and loose gravel'), findsOneWidget);
  });
}

Future<void> _phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _tablet(WidgetTester tester) async {
  tester.view.physicalSize = const Size(900, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _openDemo(WidgetTester tester) async {
  await tester.pumpWidget(const RdrpsApp());
  await tester.pumpAndSettle();
  await tester.tap(find.text('Explore without signing in'));
  await tester.pumpAndSettle();
}
