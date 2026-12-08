import 'package:flutter_test/flutter_test.dart';
import 'package:idiombits_mobile/core/utils/cycle_time_helper.dart';

void main() {
  group('getCurrentPhase', () {
    test('returns the correct phase at each window boundary', () {
      expect(
        getCurrentPhase(DateTime(2026, 6, 7, 0, 0, 0)),
        AppOperationalPhase.quietPeriod,
      );
      expect(
        getCurrentPhase(DateTime(2026, 6, 7, 8, 59, 59)),
        AppOperationalPhase.quietPeriod,
      );
      expect(
        getCurrentPhase(DateTime(2026, 6, 7, 9, 0, 0)),
        AppOperationalPhase.passiveExposure,
      );
      expect(
        getCurrentPhase(DateTime(2026, 6, 7, 17, 59, 59)),
        AppOperationalPhase.passiveExposure,
      );
      expect(
        getCurrentPhase(DateTime(2026, 6, 7, 18, 0, 0)),
        AppOperationalPhase.testWindow,
      );
      expect(
        getCurrentPhase(DateTime(2026, 6, 7, 23, 59, 59)),
        AppOperationalPhase.testWindow,
      );
    });

    test('interprets UTC instants using the device-local time', () {
      final instant = DateTime.utc(2026, 6, 7, 17, 30);

      expect(
        getCurrentPhase(instant),
        getCurrentPhase(instant.toLocal()),
      );
    });
  });

  test('formats the device-local calendar date as YYYY-MM-DD', () {
    final instant = DateTime.utc(2026, 2, 3, 0, 30);
    final localDate = instant.toLocal();
    final expectedDate =
        '${localDate.year.toString().padLeft(4, '0')}-'
        '${localDate.month.toString().padLeft(2, '0')}-'
        '${localDate.day.toString().padLeft(2, '0')}';

    expect(getCurrentCycleDate(instant), expectedDate);
  });
}
