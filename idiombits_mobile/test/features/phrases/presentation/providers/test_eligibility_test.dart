import 'package:flutter_test/flutter_test.dart';
import 'package:idiombits_mobile/core/utils/cycle_time_helper.dart';
import 'package:idiombits_mobile/features/phrases/presentation/providers/phrases_provider.dart';

void main() {
  group('getTestEligibility', () {
    test('only enables an unused test in the evening window', () {
      final beforeWindow = getTestEligibility(
        activePhraseCount: 1,
        testStartedDate: null,
        now: DateTime(2026, 12, 13, 17, 59, 59),
      );
      final atWindowStart = getTestEligibility(
        activePhraseCount: 1,
        testStartedDate: null,
        now: DateTime(2026, 12, 13, 18),
      );
      final afterMidnight = getTestEligibility(
        activePhraseCount: 1,
        testStartedDate: null,
        now: DateTime(2026, 12, 14),
      );

      expect(beforeWindow.status, TestBannerStatus.passiveExposure);
      expect(beforeWindow.canStartTest, isFalse);
      expect(atWindowStart.status, TestBannerStatus.eligible);
      expect(atWindowStart.canStartTest, isTrue);
      expect(afterMidnight.status, TestBannerStatus.quietPeriod);
      expect(afterMidnight.canStartTest, isFalse);
    });

    test('does not enable a repeated attempt or an empty active pool', () {
      final attempted = getTestEligibility(
        activePhraseCount: 3,
        testStartedDate: '2026-12-13',
        now: DateTime(2026, 12, 13, 20),
      );
      final noActivePhrases = getTestEligibility(
        activePhraseCount: 0,
        testStartedDate: null,
        now: DateTime(2026, 12, 13, 20),
      );

      expect(attempted.status, TestBannerStatus.attempted);
      expect(attempted.canStartTest, isFalse);
      expect(noActivePhrases.status, TestBannerStatus.noActivePhrases);
      expect(noActivePhrases.canStartTest, isFalse);
    });

    test('shows the quiet-period status before the test window', () {
      final eligibility = getTestEligibility(
        activePhraseCount: 2,
        testStartedDate: '2026-12-12',
        now: DateTime(2026, 12, 13, 8, 59, 59),
      );

      expect(eligibility.phase, AppOperationalPhase.quietPeriod);
      expect(eligibility.status, TestBannerStatus.quietPeriod);
      expect(eligibility.canStartTest, isFalse);
    });
  });
}
