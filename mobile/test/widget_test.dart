import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rdrps_mobile/app/app.dart';

void main() {
  testWidgets('shows the citizen dashboard and report action', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RdrpsApp());
    await tester.pumpAndSettle();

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

    await tester.pumpWidget(const RdrpsApp());
    await tester.pumpAndSettle();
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

    await tester.pumpWidget(const RdrpsApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin').last);
    await tester.pumpAndSettle();
    expect(find.text('Verification queue'), findsOneWidget);
    expect(find.text('Deep pothole near bus stop'), findsOneWidget);

    await tester.tap(find.text('Planner').last);
    await tester.pumpAndSettle();
    expect(find.text('Area maintenance'), findsOneWidget);
    expect(find.text('Reports by area'), findsOneWidget);
  });
}
