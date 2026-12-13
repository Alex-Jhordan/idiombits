import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiombits_mobile/features/phrases/presentation/providers/phrases_provider.dart';
import 'package:idiombits_mobile/features/phrases/presentation/widgets/add_phrase_sheet.dart';

Widget _harness({required AddPhraseAction addPhrase}) {
  return ProviderScope(
    overrides: [addPhraseActionProvider.overrideWithValue(addPhrase)],
    child: MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => FilledButton(
            onPressed: () {
              showModalBottomSheet<bool>(
                context: context,
                isScrollControlled: true,
                builder: (context) => const AddPhraseSheet(),
              );
            },
            child: const Text('Open sheet'),
          ),
        ),
      ),
    ),
  );
}

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.text('Open sheet'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('rejects whitespace-only input without calling the action', (
    tester,
  ) async {
    var actionCalled = false;
    await tester.pumpWidget(
      _harness(
        addPhrase: (_) async {
          actionCalled = true;
        },
      ),
    );
    await _openSheet(tester);
    await tester.enterText(find.byType(TextFormField), '   ');
    await tester.tap(find.text('Translate & Save'));
    await tester.pump();

    expect(find.text('Enter a phrase in Spanish.'), findsOneWidget);
    expect(actionCalled, isFalse);
  });

  testWidgets('disables the input and shows progress while saving', (
    tester,
  ) async {
    final saveCompleter = Completer<void>();
    await tester.pumpWidget(_harness(addPhrase: (_) => saveCompleter.future));
    await _openSheet(tester);
    await tester.enterText(
      find.byType(TextFormField),
      'Me quedé sin batería en el camino',
    );
    await tester.tap(find.text('Translate & Save'));
    await tester.pump();

    expect(find.text('Adapting...'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).enabled,
      isFalse,
    );

    saveCompleter.complete();
    await tester.pumpAndSettle();
    expect(find.byType(AddPhraseSheet), findsNothing);
  });

  testWidgets('shows offline error and preserves the entered phrase', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        addPhrase: (_) async {
          throw DioException(
            requestOptions: RequestOptions(path: '/idiomize'),
            type: DioExceptionType.connectionError,
          );
        },
      ),
    );
    await _openSheet(tester);
    await tester.enterText(
      find.byType(TextFormField),
      'Me quedé sin batería en el camino',
    );
    await tester.tap(find.text('Translate & Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('No internet connection. Connect to translate and save.'),
      findsOneWidget,
    );
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
      'Me quedé sin batería en el camino',
    );
  });

  testWidgets('shows a timeout message and preserves the entered phrase', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        addPhrase: (_) async {
          throw DioException(
            requestOptions: RequestOptions(path: '/idiomize'),
            type: DioExceptionType.receiveTimeout,
          );
        },
      ),
    );
    await _openSheet(tester);
    await tester.enterText(find.byType(TextFormField), 'Me falta tiempo');
    await tester.tap(find.text('Translate & Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('The request timed out. Check your connection and try again.'),
      findsOneWidget,
    );
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
      'Me falta tiempo',
    );
  });

  testWidgets('closes the sheet after a successful save', (tester) async {
    var receivedPhrase = '';
    var result = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          addPhraseActionProvider.overrideWithValue((spanishPhrase) async {
            receivedPhrase = spanishPhrase;
          }),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => FilledButton(
                onPressed: () {
                  showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) => const AddPhraseSheet(),
                  ).then((value) {
                    result = value == true;
                  });
                },
                child: const Text('Open sheet'),
              ),
            ),
          ),
        ),
      ),
    );
    await _openSheet(tester);
    await tester.enterText(find.byType(TextFormField), '  Tengo hambre  ');
    await tester.tap(find.text('Translate & Save'));
    await tester.pumpAndSettle();

    expect(receivedPhrase, 'Tengo hambre');
    expect(result, isTrue);
    expect(find.byType(AddPhraseSheet), findsNothing);
  });
}
