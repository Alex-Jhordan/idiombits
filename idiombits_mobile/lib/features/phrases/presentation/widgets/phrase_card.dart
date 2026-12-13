import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';

class PhraseCard extends StatelessWidget {
  const PhraseCard({required this.phrase, required this.onDelete, super.key});

  final Phrase phrase;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        title: Text(
          phrase.englishText,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          phrase.spanishText,
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
        trailing: IconButton(
          tooltip: 'Delete phrase',
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }
}
