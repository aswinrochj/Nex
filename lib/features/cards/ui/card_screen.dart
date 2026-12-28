import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/app_info.dart';
import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/record_loader.dart';
import '../../deadlines/data/deadline_repository.dart';
import '../../events/data/event_repository.dart';
import '../../interviews/data/interview_repository.dart';
import '../../opportunities/providers/opportunity_providers.dart';
import '../domain/card_data.dart';
import 'record_card.dart';

/// Opens Android's share sheet with a picture and a message.
typedef CardSharer = Future<void> Function(List<int> png, String message);

final cardSharerProvider = Provider<CardSharer>(
  (ref) => (png, message) async {
    final file = File(
      p.join((await getTemporaryDirectory()).path, 'info-card.png'),
    );
    await file.writeAsBytes(png);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: message,
      ),
    );
  },
);

/// The info card of a record with its QR code, ready to be sent.
class CardScreen extends ConsumerWidget {
  const CardScreen({required this.owner, super.key});

  final RecordRef owner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final id = owner.id;
    final (value, provider) = switch (owner.type) {
      RecordType.interview || RecordType.round => (
        ref
            .watch(interviewProvider(id))
            .whenData((i) => i == null ? null : CardData.interview(i, today)),
        interviewProvider(id),
      ),
      RecordType.event => (
        ref
            .watch(eventProvider(id))
            .whenData((e) => e == null ? null : CardData.event(e, today)),
        eventProvider(id),
      ),
      RecordType.deadline => (
        ref
            .watch(deadlineProvider(id))
            .whenData((d) => d == null ? null : CardData.deadline(d)),
        deadlineProvider(id),
      ),
      RecordType.opportunity || RecordType.milestone => (
        ref
            .watch(opportunityProvider(id))
            .whenData((o) => o == null ? null : CardData.opportunity(o, today)),
        opportunityProvider(id),
      ),
    };
    return RecordLoader<CardData>(
      value: value,
      onRetry: () => ref.invalidate(provider),
      builder: _Content.new,
    );
  }
}

class _Content extends ConsumerStatefulWidget {
  const _Content(this.data);

  final CardData data;

  @override
  ConsumerState<_Content> createState() => _ContentState();
}

class _ContentState extends ConsumerState<_Content> {
  final _card = GlobalKey();
  bool _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final boundary =
          _card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await ref.read(cardSharerProvider)(
        bytes!.buffer.asUint8List(),
        widget.data.message,
      );
    } on Object {
      if (mounted) showMessage(context, 'The card could not be shared.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final takesLink = data.ref.type != RecordType.interview;
    return Scaffold(
      appBar: AppBar(title: const Text('Info card')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(Insets.md),
        child: FilledButton.icon(
          onPressed: _busy ? null : _share,
          icon: const Icon(Icons.share_outlined),
          label: const Text('Share card'),
        ),
      ),
      body: PageBody(
        children: [
          // Always the light theme and normal text size: this is the picture
          // that others get, whatever the settings of this phone.
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Theme(
                data: AppTheme.light,
                child: MediaQuery.withNoTextScaling(
                  child: RepaintBoundary(
                    key: _card,
                    child: DefaultTextStyle.merge(
                      style: TextStyle(
                        color: AppTheme.light.colorScheme.onSurface,
                      ),
                      // Apps that turn the picture into a JPEG would show
                      // transparent corners as black.
                      child: ColoredBox(
                        color: AppTheme.light.colorScheme.primaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(Insets.md),
                          child: ShareableCard(
                            data,
                            appName: ref.watch(appInfoProvider).name,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: Insets.md),
          if (takesLink && data.link == null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.add_link),
                title: const Text('Add a link'),
                subtitle: const Text(
                  'It will be on the card and in the message.',
                ),
                onTap: () => context.push(Routes.edit(data.ref)),
              ),
            ),
          const SizedBox(height: Insets.md),
          const Text(
            'Only what is on the card is shared. Your status, notes, '
            'attachments and reminders stay on this phone.',
          ),
        ],
      ),
    );
  }
}
