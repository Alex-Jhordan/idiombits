import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/phrases_provider.dart';

class NightlyTestBanner extends StatelessWidget {
  const NightlyTestBanner({
    required this.eligibility,
    required this.onTakeTest,
    super.key,
  });

  final AsyncValue<TestEligibility> eligibility;
  final VoidCallback onTakeTest;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: eligibility.when(
          loading: () => const Center(
            child: SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          error: (error, _) => Row(
            children: [
              Icon(
                Icons.error_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Could not check test availability: $error'),
              ),
            ],
          ),
          data: (state) => _buildBanner(context, state),
        ),
      ),
    );
  }

  Widget _buildBanner(BuildContext context, TestEligibility state) {
    final colors = Theme.of(context).colorScheme;
    final (message, buttonLabel, icon) = switch (state.status) {
      TestBannerStatus.quietPeriod => (
        'Notifications start at 9:00 AM. Your test opens at 6:00 PM.',
        'Take Test',
        Icons.nights_stay_outlined,
      ),
      TestBannerStatus.passiveExposure => (
        'Passive mode active. Test unlocks at 6:00 PM.',
        'Take Test',
        Icons.wb_sunny_outlined,
      ),
      TestBannerStatus.noActivePhrases => (
        'Add phrases to start learning.',
        'Take Test',
        Icons.lightbulb_outline,
      ),
      TestBannerStatus.attempted => (
        "Today's test has been used. Come back tomorrow at 6:00 PM.",
        'Test Used',
        Icons.check_circle_outline,
      ),
      TestBannerStatus.eligible => (
        'Ready for your daily recall (${state.activePhraseCount} phrases).',
        'Take Test',
        Icons.quiz_outlined,
      ),
    };

    return Row(
      children: [
        Icon(icon, color: colors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
        ),
        const SizedBox(width: 12),
        FilledButton(
          onPressed: state.canStartTest ? onTakeTest : null,
          child: Text(buttonLabel),
        ),
      ],
    );
  }
}
