import 'package:abc_travels/core/greeting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('greeting changes with the time of day', () {
    expect(DayGreeting.forTime(DateTime(2026, 12, 8, 8)).title,
        'Good morning, buddies');
    expect(DayGreeting.forTime(DateTime(2026, 12, 8, 13)).title,
        'Good afternoon, buddies');
    expect(DayGreeting.forTime(DateTime(2026, 12, 8, 18)).title,
        'Good evening, buddies');
    expect(DayGreeting.forTime(DateTime(2026, 12, 8, 23)).period,
        DayPeriod.night);
    expect(DayGreeting.forTime(DateTime(2026, 12, 8, 3)).period,
        DayPeriod.night);
  });
}
