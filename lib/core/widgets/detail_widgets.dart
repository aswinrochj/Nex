import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/constants/layout.dart';
import '../utilities/validators.dart';
import 'form_scaffold.dart';

/// A small coloured label for a status, category or priority. The text always
/// carries the meaning; the colour only supports it.
class Tag extends StatelessWidget {
  const Tag(this.label, {this.tone = TagTone.neutral, super.key});

  final String label;
  final TagTone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (tone) {
      TagTone.neutral => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
      TagTone.accent => (scheme.primaryContainer, scheme.onPrimaryContainer),
      TagTone.positive => (
        scheme.brightness == Brightness.light
            ? const Color(0xFFD9F2E0)
            : const Color(0xFF1E4D2E),
        scheme.brightness == Brightness.light
            ? const Color(0xFF0F5223)
            : const Color(0xFFC4EED0),
      ),
      TagTone.warning => (scheme.errorContainer, scheme.onErrorContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: foreground),
      ),
    );
  }
}

enum TagTone { neutral, accent, positive, warning }

/// A card of facts. Rows without a value are left out, and so is the card if
/// nothing remains.
class InfoCard extends StatelessWidget {
  const InfoCard({required this.rows, super.key});

  final List<InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final shown = rows.where((row) => row.value?.isNotEmpty ?? false).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Column(
        children: [
          for (final (index, row) in shown.indexed) ...[
            if (index > 0) const Divider(),
            row,
          ],
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow(
    this.icon,
    this.label,
    this.value, {
    this.isLink = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final String? value;
  final bool isLink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = Text(
      value!,
      style: theme.textTheme.bodyLarge?.copyWith(
        color: isLink ? theme.colorScheme.primary : null,
      ),
    );
    return ListTile(
      leading: Icon(icon),
      title: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: text,
      trailing: isLink ? const Icon(Icons.open_in_new, size: 20) : null,
      onTap: isLink ? () => openLink(context, value!) : null,
    );
  }
}

/// Opens a web address in the browser, or says why it could not.
Future<void> openLink(BuildContext context, String url) async {
  final uri = parseWebUrl(url);
  var opened = false;
  if (uri != null) {
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      opened = false;
    }
  }
  if (!opened && context.mounted) {
    showMessage(context, 'No app could open this link.');
  }
}

/// Opens a sheet to choose one of [values]. Returns null if dismissed.
Future<T?> chooseFrom<T>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required String Function(T) labelOf,
  T? selected,
}) => showModalBottomSheet<T>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.lg,
              0,
              Insets.lg,
              Insets.sm,
            ),
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          for (final value in values)
            ListTile(
              title: Text(labelOf(value)),
              selected: value == selected,
              trailing: value == selected ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, value),
            ),
        ],
      ),
    ),
  ),
);

/// Asks for a piece of text. Returns null if cancelled. A blank text counts as
/// cancelled too, unless [allowEmpty] is set.
Future<String?> askForText(
  BuildContext context, {
  required String title,
  String initial = '',
  bool multiline = false,
  bool allowEmpty = false,
  int? maxLength,
}) => showDialog<String>(
  context: context,
  builder: (context) => _TextDialog(
    title: title,
    initial: initial,
    multiline: multiline,
    allowEmpty: allowEmpty,
    maxLength: maxLength,
  ),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.initial,
    required this.multiline,
    required this.allowEmpty,
    required this.maxLength,
  });

  final String title;
  final String initial;
  final bool multiline;
  final bool allowEmpty;
  final int? maxLength;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(
    context,
    blankToNull(_controller.text) ?? (widget.allowEmpty ? '' : null),
  );

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: widget.multiline ? 3 : 1,
        maxLines: widget.multiline ? 8 : 1,
        maxLength: widget.maxLength,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: widget.multiline ? null : (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
