// Checks that unrated places show "No ratings" instead of a misleading 0.0.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelbuddy/services/review_service.dart';
import 'package:travelbuddy/widgets/review_widgets.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('unrated place shows "No ratings" and no star', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const AggregatedRatingText(
          attractionName: 'Unrated Test Place',
          fallbackRating: 0,
          showStar: true,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('No ratings'), findsOneWidget);
    expect(find.text('0.0'), findsNothing);
    expect(find.byIcon(Icons.star), findsNothing);
  });

  testWidgets('place with a listed rating shows the number and a star', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const AggregatedRatingText(
          attractionName: 'Rated Test Place',
          fallbackRating: 3.5,
          showStar: true,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('3.5'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsOneWidget);
  });

  testWidgets('summary card shows a dash instead of 0.0 when unrated', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        RatingSummaryCard(
          summary: RatingSummary.fromReviews(const []),
          fallbackRating: 0,
        ),
      ),
    );

    expect(find.text('–'), findsOneWidget);
    expect(find.text('0.0'), findsNothing);
    expect(find.text('No reviews yet'), findsOneWidget);
  });
}
