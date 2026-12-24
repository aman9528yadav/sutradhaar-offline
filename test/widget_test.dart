import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_calendar_panchang/calendar_core.dart';

void main() {
  test('toDateKey pads month and day', () {
    expect(toDateKey(DateTime(2026, 1, 5)), '2026-01-05');
    expect(toDateKey(DateTime(2026, 12, 31)), '2026-12-31');
  });

  test('addDaysSafe handles month and year boundaries', () {
    expect(toDateKey(addDaysSafe(DateTime(2026, 1, 31), 1)), '2026-02-01');
    expect(toDateKey(addDaysSafe(DateTime(2026, 3, 1), -1)), '2026-02-28');
    expect(toDateKey(addDaysSafe(DateTime(2026, 12, 31), 1)), '2027-01-01');
  });

  test('computePanchang returns populated panchang data', () {
    final panchang = computePanchang(DateTime(2026, 12, 4));
    expect(panchang.tithi, isNotEmpty);
    expect(panchang.paksha, isNotEmpty);
    expect(panchang.nakshatra, isNotEmpty);
    expect(panchang.rahuKaal, isNotEmpty);
    expect(panchang.sunrise, isNotEmpty);
  });
}
