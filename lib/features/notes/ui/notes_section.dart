import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/detail_widgets.dart';
import '../../../core/widgets/section_header.dart';
import '../data/note_repository.dart';

class NotesSection extends ConsumerWidget {
  const NotesSection({required this.owner, super.key});

  final RecordRef owner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider(owner)).value ?? const [];
    final repository = ref.read(noteRepositoryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Notes'),
        Card(
          child: Column(
            children: [
              for (final note in notes) ...[
                ListTile(
                  title: Text(note.body),
                  subtitle: Text(formatTimestamp(note.updatedAt)),
                  trailing: IconButton(
                    tooltip: 'Delete note',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final delete = await confirm(
                        context,
                        title: 'Delete note?',
                        message: 'This cannot be undone.',
                        confirmLabel: 'Delete',
                        destructive: true,
                      );
                      if (delete) await repository.delete(note.id);
                    },
                  ),
                  onTap: () async {
                    final body = await askForText(
                      context,
                      title: 'Edit note',
                      initial: note.body,
                      multiline: true,
                    );
                    if (body != null) await repository.update(note.id, body);
                  },
                ),
                const Divider(),
              ],
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Add note'),
                onTap: () async {
                  final body = await askForText(
                    context,
                    title: 'New note',
                    multiline: true,
                  );
                  if (body != null) await repository.add(owner, body);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
