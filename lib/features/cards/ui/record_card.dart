import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/domain/record_ref.dart';
import '../domain/card_data.dart';
import 'qr_code_view.dart';

/// The info card at the top of a record. It opens the card with the QR code.
class RecordCard extends StatelessWidget {
  const RecordCard(this.data, {super.key});

  final CardData data;

  @override
  Widget build(BuildContext context) {
    final isEvent = data.ref.type == RecordType.event;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(data),
          // Milestones and rounds follow in full below the card.
          _Lines(isEvent ? data.lines : data.lines.take(1).toList()),
          const Divider(),
          TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: const RoundedRectangleBorder(),
            ),
            onPressed: () => context.push(Routes.card(data.ref)),
            icon: const Icon(Icons.qr_code_2),
            label: const Text('QR code and sharing'),
          ),
        ],
      ),
    );
  }
}

/// The complete card, as it is sent to others.
class ShareableCard extends StatelessWidget {
  const ShareableCard(this.data, {required this.appName, super.key});

  final CardData data;
  final String appName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Card(
      // A shadow would be cut off at the edge of the picture.
      elevation: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(data),
          _Lines([
            ...data.lines,
            if (data.link != null)
              (kind: CardLineKind.link, label: 'Link', value: data.link!),
          ]),
          if (data.about != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Insets.lg,
                0,
                Insets.lg,
                Insets.md,
              ),
              child: Text(
                data.about!,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          const Divider(indent: Insets.lg, endIndent: Insets.lg),
          const SizedBox(height: Insets.sm),
          Center(child: QrCodeView(data.codeText)),
          Text(
            'Scan with a phone camera to get these details',
            style: muted,
            textAlign: TextAlign.center,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Insets.md),
            child: Text(
              'Made with $appName',
              style: muted,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.data);

  final CardData data;

  static const _ink = Colors.white;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6D3FD1), Color(0xFF42208F)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Insets.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: Insets.sm,
              children: [
                Icon(
                  switch (data.ref.type) {
                    RecordType.opportunity ||
                    RecordType.milestone => Icons.emoji_events_outlined,
                    RecordType.interview ||
                    RecordType.round => Icons.work_outline,
                    RecordType.event => Icons.celebration_outlined,
                    RecordType.deadline => Icons.flag_outlined,
                  },
                  color: _ink,
                  size: 20,
                ),
                Expanded(
                  child: Text(
                    data.category,
                    style: text.labelLarge?.copyWith(color: _ink),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Insets.md),
            Text(data.title, style: text.headlineSmall?.copyWith(color: _ink)),
            if (data.subtitle != null) ...[
              const SizedBox(height: Insets.xs),
              Text(
                data.subtitle!,
                style: text.bodyLarge?.copyWith(color: _ink),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Lines extends StatelessWidget {
  const _Lines(this.lines);

  final List<CardLine> lines;

  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(Insets.lg),
      child: Column(
        spacing: Insets.md,
        children: [
          for (final line in lines)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Insets.md,
              children: [
                Icon(switch (line.kind) {
                  CardLineKind.date => Icons.calendar_today_outlined,
                  CardLineKind.time => Icons.schedule,
                  CardLineKind.repeat => Icons.repeat,
                  CardLineKind.person => Icons.person_outline,
                  CardLineKind.place => Icons.place_outlined,
                  CardLineKind.link => Icons.link,
                }, color: theme.colorScheme.primary),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        line.value,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
