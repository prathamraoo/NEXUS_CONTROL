// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nexus_control/main.dart';

void main() {
  testWidgets('dashboard shows the saved badge profile and controls', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const NexusApp());
    await tester.pumpAndSettle();

    expect(find.text('NEXUS SMART BADGE'), findsOneWidget);
    expect(find.text('Good to see you, Pratham.'), findsOneWidget);
    expect(find.text('DEMO BUILD'), findsOneWidget);
    expect(find.text('85%'), findsOneWidget);
    expect(find.text('70%'), findsOneWidget);
    await tester.tap(find.text('Display Studio'));
    await tester.pumpAndSettle();
    expect(find.text('COLOUR THEMES'), findsOneWidget);
  });
}
