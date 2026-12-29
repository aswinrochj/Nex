import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/page_body.dart';
import '../domain/text_extractor.dart';
import 'review_screen.dart';

/// Takes a pasted text and opens what was found in it for review.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      showMessage(context, 'There is no text to paste.');
      return;
    }
    setState(() {
      _text.text = text;
      _error = null;
    });
  }

  Future<void> _findDetails() async {
    final text = _text.text.trim();
    if (text.isEmpty) {
      return setState(() => _error = 'Paste or type a text first');
    }
    if (text.length > maxImportLength) {
      return setState(
        () => _error =
            'This text is too long. Paste only the part about one event.',
      );
    }
    final details = extractDetails(text, today: ref.read(todayProvider));
    if (details.isEmpty) {
      return setState(
        () => _error =
            'No date, link or kind of event was found. Paste more of the '
            'text, or add the entry yourself.',
      );
    }
    setState(() => _error = null);
    FocusScope.of(context).unfocus();

    RecordRef? saved;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ReviewScreen(details: details, onSaved: (ref) => saved = ref),
      ),
    );
    if (saved case final ref? when mounted) {
      context.pushReplacement(Routes.record(ref));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Import')),
      body: PageBody(
        keepAlive: true,
        children: [
          const Text(
            'Paste a message, email or announcement about one event. Its name, '
            'dates, links and other details are filled in for you to check. '
            'Nothing is saved until you say so.',
          ),
          const SizedBox(height: Insets.md),
          TextField(
            controller: _text,
            minLines: 8,
            maxLines: 14,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              labelText: 'Event text',
              alignLabelWithHint: true,
              errorText: _error,
              errorMaxLines: 3,
            ),
          ),
          const SizedBox(height: Insets.sm),
          Wrap(
            spacing: Insets.sm,
            children: [
              TextButton.icon(
                onPressed: _paste,
                icon: const Icon(Icons.content_paste),
                label: const Text('Paste'),
              ),
              TextButton.icon(
                onPressed: _text.text.isEmpty
                    ? null
                    : () => setState(() {
                        _text.clear();
                        _error = null;
                      }),
                icon: const Icon(Icons.close),
                label: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: Insets.sm),
          FilledButton.icon(
            onPressed: _findDetails,
            icon: const Icon(Icons.manage_search),
            label: const Text('Find details'),
          ),
          const SizedBox(height: Insets.md),
          Text(
            'The text is read on this phone with fixed rules. It is not sent '
            'anywhere.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
