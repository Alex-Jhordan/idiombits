import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../recall_test/presentation/providers/recall_test_provider.dart';
import '../../../recall_test/presentation/screens/active_recall_screen.dart';
import '../providers/phrases_provider.dart';
import '../widgets/add_phrase_sheet.dart';
import '../widgets/nightly_test_banner.dart';
import '../widgets/phrase_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Future<bool> _confirmDelete(Phrase phrase) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete phrase?'),
        content: Text('Delete "${phrase.englishText}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return shouldDelete ?? false;
  }

  Future<void> _deletePhrase(Phrase phrase) async {
    try {
      final repository = await ref.read(phraseRepositoryProvider.future);
      await repository.deletePhrase(phrase.id);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete phrase: $error')),
        );
      }
    }
  }

  Future<void> _confirmAndDelete(Phrase phrase) async {
    if (await _confirmDelete(phrase) && mounted) {
      await _deletePhrase(phrase);
    }
  }

  Future<void> _startNightlyTest() async {
    final controller = ref.read(recallTestProvider.notifier);
    final started = await controller.startTest();
    if (!mounted) {
      return;
    }
    if (!started) {
      final errorMessage =
          ref.read(recallTestProvider).errorMessage ??
          'Could not start the daily test.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage)));
      return;
    }

    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (context) => const ActiveRecallScreen(),
        ),
      );
    } finally {
      controller.endSession();
    }
  }

  Future<void> _openAddPhraseSheet() async {
    final phraseAdded = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const AddPhraseSheet(),
    );
    if (phraseAdded == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Phrase added')));
    }
  }

  Widget _buildPhraseList(
    AsyncValue<List<Phrase>> phrases,
    String emptyMessage,
  ) {
    return phrases.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Could not load phrases: $error',
            textAlign: TextAlign.center,
          ),
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(emptyMessage, textAlign: TextAlign.center),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final phrase = items[index];
            return Dismissible(
              key: ValueKey(phrase.id),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) => _confirmDelete(phrase),
              onDismissed: (_) => unawaited(_deletePhrase(phrase)),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                color: Theme.of(context).colorScheme.errorContainer,
                child: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
              child: PhraseCard(
                phrase: phrase,
                onDelete: () => _confirmAndDelete(phrase),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activePhrases = ref.watch(activePhrasesProvider);
    final registeredPhrases = ref.watch(registeredPhrasesProvider);
    final learnedPhrases = ref.watch(learnedPhrasesProvider);
    final eligibility = ref.watch(testEligibilityProvider);
    final activeCount = activePhrases.hasValue
        ? activePhrases.requireValue.length
        : 0;
    final registeredCount = registeredPhrases.hasValue
        ? registeredPhrases.requireValue.length
        : 0;
    final learnedCount = learnedPhrases.hasValue
        ? learnedPhrases.requireValue.length
        : 0;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('IdiomBits'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(kTextTabBarHeight),
            child: TabBar(
              tabs: [
                Tab(text: 'Active ($activeCount/5)'),
                Tab(text: 'Queue ($registeredCount)'),
                Tab(text: 'Learned ($learnedCount)'),
              ],
            ),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: NightlyTestBanner(
                eligibility: eligibility,
                onTakeTest: _startNightlyTest,
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildPhraseList(
                    activePhrases,
                    'Nothing active yet. Add phrases to start learning.',
                  ),
                  _buildPhraseList(registeredPhrases, 'Your queue is empty.'),
                  _buildPhraseList(learnedPhrases, 'No learned phrases yet.'),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openAddPhraseSheet,
          icon: const Icon(Icons.add),
          label: const Text('Add Phrase'),
        ),
      ),
    );
  }
}
