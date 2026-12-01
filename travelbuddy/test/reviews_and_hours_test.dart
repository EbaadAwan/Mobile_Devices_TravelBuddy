// Unit tests for Daniel's area: review model + storage, rating summary,
// the OpenStreetMap opening-hours parser and the "time ago" labels.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelbuddy/services/attraction_details_service.dart';
import 'package:travelbuddy/services/review_service.dart';
import 'package:travelbuddy/widgets/review_widgets.dart';

Review _review(int rating, {String id = 'r', DateTime? createdAt}) => Review(
  id: id,
  attractionName: 'Lakeview Park',
  authorName: 'Tester',
  rating: rating,
  text: 'Great place to walk.',
  createdAt: createdAt ?? DateTime(2026, 11, 1),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('RatingSummary', () {
    test('averages ratings and counts each star value', () {
      final summary = RatingSummary.fromReviews([
        _review(5),
        _review(4),
        _review(4),
        _review(1),
      ]);
      expect(summary.average, 3.5);
      expect(summary.count, 4);
      expect(summary.starCounts, [1, 0, 0, 2, 1]);
      expect(summary.fractionFor(4), 0.5);
    });

    test('is empty and safe when there are no reviews', () {
      final summary = RatingSummary.fromReviews(const []);
      expect(summary.hasReviews, isFalse);
      expect(summary.average, 0);
      expect(summary.fractionFor(5), 0);
    });
  });

  group('Review JSON', () {
    test('round-trips through toJson/fromJson', () {
      final original = _review(3, id: 'abc');
      final copy = Review.fromJson(original.toJson());
      expect(copy.id, 'abc');
      expect(copy.rating, 3);
      expect(copy.text, original.text);
      expect(copy.createdAt, original.createdAt);
    });

    test('clamps bad ratings and fills in a missing author name', () {
      final review = Review.fromJson({
        'id': 'x',
        'attractionName': 'Lakeview Park',
        'rating': 9,
        'createdAt': '2026-11-01T00:00:00.000',
      });
      expect(review.rating, 5);
      expect(review.authorName, 'Traveller');
      expect(review.text, '');
    });
  });

  test('ReviewService saves, sorts and deletes reviews', () async {
    SharedPreferences.setMockInitialValues({});
    final service = ReviewService.instance;
    await service.load();

    final low = await service.addReview(
      attractionName: 'Test Museum',
      authorName: '  Daniel  ',
      rating: 2,
      text: 'It was alright.',
    );
    await service.addReview(
      attractionName: 'Test Museum',
      authorName: '',
      rating: 5,
      text: 'Loved it!',
    );

    expect(low.authorName, 'Daniel');
    expect(service.summaryFor('Test Museum').count, 2);
    expect(
      service.reviewsFor('Test Museum', sort: ReviewSort.highest).first.rating,
      5,
    );

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('travelbuddy_reviews_v1'), contains('Loved it!'));

    await service.deleteReview(low);
    expect(service.summaryFor('Test Museum').count, 1);
    expect(
      prefs.getString('travelbuddy_reviews_v1'),
      isNot(contains('It was alright.')),
    );
  });

  group('OpeningHours', () {
    // 2026-11-30 is a Monday.
    final monday = DateTime(2026, 11, 30);
    DateTime at(int dayOffset, int hour, [int minute = 0]) => DateTime(
      monday.year,
      monday.month,
      monday.day + dayOffset,
      hour,
      minute,
    );

    test('parses a normal weekly schedule', () {
      final hours = OpeningHours.tryParse(
        'Mo-Fr 09:00-17:00; Sa 10:00-16:00; Su off',
      )!;
      final week = hours.week(monday);
      expect(week.first.dayName, 'Monday');
      expect(week.first.isToday, isTrue);
      expect(week.first.label, '9:00 AM – 5:00 PM');
      expect(week[5].label, '10:00 AM – 4:00 PM');
      expect(week[6].isClosed, isTrue);

      expect(hours.isOpenAt(at(0, 10)), isTrue);
      expect(hours.isOpenAt(at(0, 17)), isFalse);
      expect(hours.isOpenAt(at(6, 12)), isFalse);
    });

    test('treats days that are not listed as closed', () {
      final hours = OpeningHours.tryParse('Tu-Su 10:00-17:00')!;
      expect(hours.week(monday).first.isClosed, isTrue);
      expect(hours.isOpenAt(at(1, 12)), isTrue);
    });

    test('handles 24/7', () {
      final hours = OpeningHours.tryParse('24/7')!;
      expect(hours.week(monday).first.label, 'Open 24 hours');
      expect(hours.isOpenAt(at(3, 3)), isTrue);
    });

    test('handles hours that run past midnight', () {
      final hours = OpeningHours.tryParse('Fr-Sa 18:00-02:00')!;
      expect(hours.isOpenAt(at(4, 23)), isTrue); // Friday 11 PM
      expect(hours.isOpenAt(at(5, 1)), isTrue); // Saturday 1 AM (Friday's)
      expect(hours.isOpenAt(at(6, 1)), isTrue); // Sunday 1 AM (Saturday's)
      expect(hours.isOpenAt(at(3, 1)), isFalse); // Thursday 1 AM
    });

    test('returns null for formats it cannot show as a table', () {
      expect(OpeningHours.tryParse('sunrise-sunset'), isNull);
      expect(OpeningHours.tryParse(''), isNull);
      expect(OpeningHours.tryParse(null), isNull);
    });
  });

  test('timeAgo gives short human-readable labels', () {
    final now = DateTime.now();
    expect(timeAgo(now), 'just now');
    expect(timeAgo(now.subtract(const Duration(minutes: 5))), '5 min ago');
    expect(timeAgo(now.subtract(const Duration(days: 1))), '1 day ago');
    expect(timeAgo(now.subtract(const Duration(days: 3))), '3 days ago');
    expect(timeAgo(now.subtract(const Duration(days: 14))), '2 weeks ago');
  });
}
