import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'empty_state.dart';

/// Renders the loading, error and data states of a provider consistently.
///
/// Data that is already on screen stays visible while it is refreshed.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    required this.value,
    required this.builder,
    required this.onRetry,
    super.key,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: builder,
      loading: () => const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading'),
      ),
      error: (error, stackTrace) => EmptyState(
        icon: Icons.error_outline,
        title: 'Something went wrong',
        message: 'This could not be loaded. Your saved data was not changed.',
        actionLabel: 'Try again',
        onAction: onRetry,
      ),
    );
  }
}
