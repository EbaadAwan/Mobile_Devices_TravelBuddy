import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelbuddy/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('TravelBuddy shell shows existing tabs', (tester) async {
    await tester.pumpWidget(const TravelBuddyApp());
    expect(find.text('TravelBuddy'), findsOneWidget);
    expect(find.text('Trip Planner'), findsOneWidget);
    expect(find.text('Recently viewed'), findsOneWidget);
    expect(
      find.text('Use your current location to find nearby attractions.'),
      findsOneWidget,
    );
    expect(find.textContaining('around Oshawa'), findsNothing);
  });

  testWidgets('drawer opens settings and updates appearance choices', (
    tester,
  ) async {
    await tester.pumpWidget(const TravelBuddyApp());

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);

    final darkMode = find.byType(Switch);
    expect(tester.widget<Switch>(darkMode).value, isFalse);
    await tester.tap(darkMode);
    await tester.pump();
    expect(tester.widget<Switch>(darkMode).value, isTrue);

    await tester.tap(find.text('Large'));
    await tester.pump();
    expect(find.text('Larger text for easier reading'), findsOneWidget);
  });
}
