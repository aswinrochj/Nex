import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/core/widgets/async_value_view.dart';
import 'package:productivity_app/core/widgets/confirm_dialog.dart';

void main() {
  group('confirm', () {
    Future<bool?> run(
      WidgetTester tester,
      Future<void> Function() respond,
    ) async {
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await confirm(
                context,
                title: 'Delete record?',
                message: 'This cannot be undone.',
                confirmLabel: 'Delete',
                destructive: true,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('This cannot be undone.'), findsOneWidget);
      await respond();
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('is true only when confirmed', (tester) async {
      expect(await run(tester, () => tester.tap(find.text('Delete'))), isTrue);
    });
    testWidgets('is false when cancelled', (tester) async {
      expect(await run(tester, () => tester.tap(find.text('Cancel'))), isFalse);
    });
    testWidgets('is false when dismissed', (tester) async {
      expect(await run(tester, () => tester.tapAt(Offset.zero)), isFalse);
    });
  });

  group('AsyncValueView', () {
    Future<void> pump(
      WidgetTester tester,
      AsyncValue<String> value, {
      VoidCallback? onRetry,
    }) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AsyncValueView<String>(
            value: value,
            onRetry: onRetry ?? () {},
            builder: Text.new,
          ),
        ),
      ),
    );

    testWidgets('shows progress while loading', (tester) async {
      await pump(tester, const AsyncLoading());
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
    testWidgets('shows data', (tester) async {
      await pump(tester, const AsyncData('hello'));
      expect(find.text('hello'), findsOneWidget);
    });
    testWidgets('hides error details and offers a retry', (tester) async {
      var retries = 0;
      await pump(
        tester,
        AsyncError(Exception('secret path'), StackTrace.empty),
        onRetry: () => retries++,
      );
      expect(find.textContaining('secret path'), findsNothing);
      await tester.tap(find.text('Try again'));
      expect(retries, 1);
    });
  });
}
