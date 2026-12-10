import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/phrases/data/phrase_repository.dart';
import '../../features/phrases/domain/phrase_status.dart';
import '../../features/phrases/presentation/providers/phrases_provider.dart';

class NotificationSyncLifecycle extends ConsumerStatefulWidget {
  const NotificationSyncLifecycle({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<NotificationSyncLifecycle> createState() =>
      _NotificationSyncLifecycleState();
}

class _NotificationSyncLifecycleState
    extends ConsumerState<NotificationSyncLifecycle>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncNotifications();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncNotifications();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _syncNotifications() {
    unawaited(
      _syncActivePhrases().catchError((Object error, StackTrace stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'notification scheduler lifecycle',
          ),
        );
      }),
    );
  }

  Future<void> _syncActivePhrases() async {
    final PhraseRepository repository = await ref.read(
      phraseRepositoryProvider.future,
    );
    final activePhrases = await repository
        .watchPhrasesByStatus(PhraseStatus.active)
        .first;
    final scheduler = await ref.read(
      notificationSchedulerServiceProvider.future,
    );
    await scheduler.syncDaytimeNotifications(activePhrases, DateTime.now());
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
