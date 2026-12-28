import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'async_value_view.dart';
import 'empty_state.dart';

/// Shows a record's screen once it has loaded, and a clear message if it no
/// longer exists, for example after tapping an old notification.
class RecordLoader<T extends Object> extends StatelessWidget {
  const RecordLoader({
    required this.value,
    required this.onRetry,
    required this.builder,
    super.key,
  });

  final AsyncValue<T?> value;
  final VoidCallback onRetry;
  final Widget Function(T record) builder;

  @override
  Widget build(BuildContext context) {
    if (value case AsyncData(value: final record?)) return builder(record);
    return Scaffold(
      appBar: AppBar(),
      body: AsyncValueView<T?>(
        value: value,
        onRetry: onRetry,
        builder: (_) => const EmptyState(
          icon: Icons.search_off,
          title: 'Not found',
          message: 'This item has been deleted.',
        ),
      ),
    );
  }
}

/// Loads what a form needs once, so that later changes to the database cannot
/// overwrite what the user is typing.
class FormLoader<T extends Object> extends StatefulWidget {
  const FormLoader({required this.load, required this.builder, super.key});

  final Future<T?> Function() load;
  final Widget Function(T data) builder;

  @override
  State<FormLoader<T>> createState() => _FormLoaderState<T>();
}

class _FormLoaderState<T extends Object> extends State<FormLoader<T>> {
  late Future<T?> _data = widget.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _data,
      builder: (context, snapshot) => RecordLoader<T>(
        value: snapshot.hasError
            ? AsyncError(snapshot.error!, StackTrace.empty)
            : snapshot.connectionState == ConnectionState.done
            ? AsyncData(snapshot.data)
            : const AsyncLoading(),
        onRetry: () => setState(() => _data = widget.load()),
        builder: widget.builder,
      ),
    );
  }
}
