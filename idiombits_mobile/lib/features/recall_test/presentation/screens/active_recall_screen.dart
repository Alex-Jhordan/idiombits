import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/recall_test_provider.dart';

class ActiveRecallScreen extends ConsumerStatefulWidget {
  const ActiveRecallScreen({super.key});

  @override
  ConsumerState<ActiveRecallScreen> createState() => _ActiveRecallScreenState();
}

class _ActiveRecallScreenState extends ConsumerState<ActiveRecallScreen> {
  bool _canPop = false;
  bool _isExitDialogOpen = false;

  Future<void> _confirmExit() async {
    if (_isExitDialogOpen) {
      return;
    }
    if (ref.read(recallTestProvider).isSubmitting) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saving your answer. Please wait.')),
      );
      return;
    }

    _isExitDialogOpen = true;
    try {
      final shouldExit = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Exit daily test?'),
          content: const Text(
            "If you exit now, you won't be able to resume or restart today's "
            'test. Exit?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Stay'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Exit'),
            ),
          ],
        ),
      );
      if (shouldExit == true && mounted) {
        _leaveTest();
      }
    } finally {
      _isExitDialogOpen = false;
    }
  }

  void _leaveTest() {
    ref.read(recallTestProvider.notifier).endSession();
    setState(() {
      _canPop = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  void _submitAnswer() {
    FocusScope.of(context).unfocus();
    unawaited(ref.read(recallTestProvider.notifier).submitAnswer());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recallTestProvider);

    return PopScope<Object?>(
      canPop: _canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_canPop) {
          unawaited(_confirmExit());
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Daily Recall')),
        body: SafeArea(
          child: !state.hasStarted
              ? _buildUnavailableState(state)
              : state.isComplete
              ? _buildCompletionSummary(state)
              : _buildQuestion(state),
        ),
      ),
    );
  }

  Widget _buildUnavailableState(RecallTestState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              state.errorMessage ?? 'No active test session.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _leaveTest,
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion(RecallTestState state) {
    final phrase = state.currentPhrase!;
    final colors = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Phrase ${state.currentIndex + 1} of ${state.testQueue.length}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                phrase.spanishText,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            key: ValueKey(state.currentIndex),
            enabled: !state.isChecked && !state.isSubmitting,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            onChanged: ref.read(recallTestProvider.notifier).setUserInput,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Your answer in English',
            ),
          ),
          if (state.errorMessage != null) ...[
            const SizedBox(height: 16),
            _FeedbackCard(
              backgroundColor: colors.errorContainer,
              foregroundColor: colors.onErrorContainer,
              message: state.errorMessage!,
            ),
          ],
          if (state.isChecked) ...[
            const SizedBox(height: 16),
            if (state.lastAnswerCorrect)
              _FeedbackCard(
                backgroundColor: Colors.green.shade50,
                foregroundColor: Colors.green.shade900,
                message: 'Correct! Moved to Learned.',
              )
            else
              _FeedbackCard(
                backgroundColor: colors.errorContainer,
                foregroundColor: colors.onErrorContainer,
                message: 'Not quite. Expected:\n${phrase.englishText}',
              ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: state.isChecked
                ? ref.read(recallTestProvider.notifier).advanceToNextPhrase
                : state.isSubmitting || state.userInput.trim().isEmpty
                ? null
                : _submitAnswer,
            child: state.isSubmitting
                ? const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Text('Checking...'),
                    ],
                  )
                : Text(state.isChecked ? 'Next' : 'Check Answer'),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionSummary(RecallTestState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.celebration_outlined, size: 56),
            const SizedBox(height: 16),
            Text(
              'Test complete',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              '${state.learnedCount} of ${state.testQueue.length} learned today',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _leaveTest,
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.message,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        message,
        style: TextStyle(color: foregroundColor),
        textAlign: TextAlign.center,
      ),
    );
  }
}
