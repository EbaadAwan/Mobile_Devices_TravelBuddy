import 'package:flutter_test/flutter_test.dart';
import 'package:travelbuddy/services/attraction_details_service.dart';
import 'package:travelbuddy/widgets/review_widgets.dart';

void main() {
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
      expect(hours.isOpenAt(at(4, 23)), isTrue);
      expect(hours.isOpenAt(at(5, 1)), isTrue);
      expect(hours.isOpenAt(at(6, 1)), isTrue);
      expect(hours.isOpenAt(at(3, 1)), isFalse);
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
