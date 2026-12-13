import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/notification_sync_lifecycle.dart';
import '../../phrases/presentation/providers/phrases_provider.dart';
import '../../phrases/presentation/screens/home_screen.dart';

const _permissionSetupCompletedKey = 'permission_setup_completed';

class PermissionSetupGate extends ConsumerStatefulWidget {
  const PermissionSetupGate({super.key});

  @override
  ConsumerState<PermissionSetupGate> createState() =>
      _PermissionSetupGateState();
}

class _PermissionSetupGateState extends ConsumerState<PermissionSetupGate> {
  late Future<bool> _initialization;

  @override
  void initState() {
    super.initState();
    _initialization = _shouldShowSetup();
  }

  Future<bool> _shouldShowSetup() async {
    final preferences = await SharedPreferences.getInstance();
    if (preferences.getBool(_permissionSetupCompletedKey) == true) {
      return false;
    }

    final scheduler = await ref.read(
      notificationSchedulerServiceProvider.future,
    );
    if (await scheduler.arePermissionsGranted()) {
      await _saveSetupCompleted(preferences);
      return false;
    }
    return true;
  }

  Future<void> _saveSetupCompleted(
    SharedPreferences preferences,
  ) async {
    final saved = await preferences.setBool(
      _permissionSetupCompletedKey,
      true,
    );
    if (!saved) {
      throw StateError('Could not save the permission setup status.');
    }
  }

  Future<void> _completeSetup() async {
    final preferences = await SharedPreferences.getInstance();
    await _saveSetupCompleted(preferences);
    if (mounted) {
      setState(() {
        _initialization = Future<bool>.value(false);
      });
    }
  }

  Future<void> _enablePermissions() async {
    final scheduler = await ref.read(
      notificationSchedulerServiceProvider.future,
    );
    await scheduler.requestPermissions();
    await _completeSetup();
  }

  void _retryInitialization() {
    setState(() {
      _initialization = _shouldShowSetup();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _initialization,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Could not check notification permissions: '
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _retryInitialization,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.data!) {
          return PermissionSetupScreen(
            onEnablePermissions: _enablePermissions,
            onContinue: _completeSetup,
          );
        }

        return const NotificationSyncLifecycle(child: HomeScreen());
      },
    );
  }
}

class PermissionSetupScreen extends StatefulWidget {
  const PermissionSetupScreen({
    required this.onEnablePermissions,
    required this.onContinue,
    super.key,
  });

  final Future<void> Function() onEnablePermissions;
  final Future<void> Function() onContinue;

  @override
  State<PermissionSetupScreen> createState() => _PermissionSetupScreenState();
}

class _PermissionSetupScreenState extends State<PermissionSetupScreen> {
  bool _isBusy = false;
  String? _errorMessage;

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Could not complete permission setup: $error';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Icon(
                        Icons.notifications_active_outlined,
                        size: 48,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Stay close to your phrases',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'To show your daily phrases on your lock screen between '
                    '9:00 AM and 6:00 PM, allow notifications and exact '
                    'reminders.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.error),
                    ),
                  ],
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isBusy
                          ? null
                          : () => _runAction(widget.onEnablePermissions),
                      child: _isBusy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Enable Permissions'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _isBusy
                        ? null
                        : () => _runAction(widget.onContinue),
                    child: const Text('Continue'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}