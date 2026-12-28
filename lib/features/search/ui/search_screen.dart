import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/page_body.dart';
import '../data/search_repository.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  static const _types = {
    RecordType.opportunity: ('Opportunities', Icons.emoji_events_outlined),
    RecordType.interview: ('Interviews', Icons.work_outline),
    RecordType.event: ('Events', Icons.celebration_outlined),
    RecordType.deadline: ('Deadlines', Icons.flag_outlined),
  };

  var _query = '';
  RecordType? _type;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 200),
      () => setState(() => _query = text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          onChanged: _onChanged,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Search everything',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        toolbarHeight: 72,
      ),
      body: _query.isEmpty
          ? const EmptyState(
              icon: Icons.search,
              title: 'Search your records',
              message: 'Find names, companies, people, milestones and notes.',
            )
          : AsyncValueView(
              value: ref.watch(searchProvider(_query)),
              onRetry: () => ref.invalidate(searchProvider(_query)),
              builder: _results,
            ),
    );
  }

  Widget _results(List<SearchHit> all) {
    final hits = [
      for (final hit in all)
        if (_type == null || hit.opens.type == _type) hit,
    ];
    return PageBody(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (final MapEntry(key: type, value: (label, _))
                  in _types.entries)
                FilterChip(
                  label: Text(label),
                  selected: _type == type,
                  onSelected: (on) => setState(() => _type = on ? type : null),
                ),
            ],
          ),
        ),
        if (hits.isEmpty)
          const EmptyState(
            icon: Icons.search_off,
            title: 'No matches',
            message: 'Try a shorter or different word.',
          ),
        for (final hit in hits)
          ListTile(
            leading: Icon(_types[hit.opens.type]!.$2),
            title: Text(hit.title),
            subtitle: Text(hit.detail),
            onTap: () => context.push(Routes.record(hit.opens)),
          ),
      ],
    );
  }
}
