import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiombits_mobile/core/utils/cycle_time_helper.dart';
import 'package:idiombits_mobile/features/phrases/presentation/providers/phrases_provider.dart';
import 'package:idiombits_mobile/features/phrases/presentation/widgets/nightly_test_banner.dart';

Widget _bannerFor(TestEligibility eligibility) {
  return MaterialApp(
    home: Scaffold(
      body: NightlyTestBanner(
        eligibility: AsyncValue.data(eligibility),
        onTakeTest: () {},
      ),
    ),
  );
}

void main() {
  testWidgets('shows passive exposure status and disables the test', (
    tester,
  ) async {
    await tester.pumpWidget(
      _bannerFor(
        const TestEligibility(
          phase: AppOperationalPhase.passiveExposure,
          activePhraseCount: 2,
          status: TestBannerStatus.passiveExposure,
        ),
      ),
    );

    expect(
      find.text('Passive mode active. Test unlocks at 6:00 PM.'),
      findsOneWidget,
    );
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Take Test'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('shows phrase count and enables an eligible test', (
    tester,
  ) async {
    await tester.pumpWidget(
      _bannerFor(
        const TestEligibility(
          phase: AppOperationalPhase.testWindow,
          activePhraseCount: 3,
          status: TestBannerStatus.eligible,
        ),
      ),
    );

    expect(
      find.text('Ready for your daily recall (3 phrases).'),
      findsOneWidget,
    );
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Take Test'),
    );
    expect(button.onPressed, isNotNull);
  });
}
