import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/app/recovery_app.dart';
import 'package:productivity_app/core/security/app_lock.dart';
import 'package:productivity_app/features/settings/ui/password_dialogs.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  group('app lock', () {
    late TestEnvironment env;
    late FakeAuthenticator phone;
    setUp(() {
      env = TestEnvironment();
      phone = FakeAuthenticator();
    });

    final locked = find.text('Test App is locked');

    Future<void> pump(WidgetTester tester) =>
        pumpApp(tester, env: env, authenticator: phone);

    Future<void> leaveFor(WidgetTester tester, Duration time) async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      env.now = env.now.add(time);
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
    }

    testWidgets('is off at first', (tester) async {
      await pump(tester);
      expect(locked, findsNothing);
      expect(phone.asked, 0);
      await leaveFor(tester, const Duration(hours: 1));
      expect(locked, findsNothing);
    });

    testWidgets('can be turned on and off, after confirming', (tester) async {
      await pump(tester);
      await tapOn(tester, find.byTooltip('Settings'));
      phone.result = AuthResult.failed;
      await tapText(tester, 'App lock');
      expect(env.lockFile.isOn, isFalse);
      expect(find.textContaining('Not confirmed'), findsOneWidget);

      phone.result = AuthResult.success;
      await tester.runAsync(() async {
        await tester.tap(find.text('App lock'));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      expect(env.lockFile.isOn, isTrue);
      expect(phone.hidden, isTrue);
      expect(locked, findsNothing);

      phone.result = AuthResult.failed;
      await tapText(tester, 'App lock');
      expect(env.lockFile.isOn, isTrue);
    });

    testWidgets('hides everything until unlocked', (tester) async {
      env.lockFile.file.writeAsStringSync('on');
      phone.result = AuthResult.failed;
      await pump(tester);
      expect(locked, findsOneWidget);
      expect(find.text('Home'), findsNothing);
      expect(phone.asked, 1);
      expect(phone.hidden, isTrue);

      phone.result = AuthResult.success;
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(locked, findsNothing);
      expect(find.text('Home'), findsWidgets);
    });

    testWidgets('locks again after a minute away, keeping the form', (
      tester,
    ) async {
      env.lockFile.file.writeAsStringSync('on');
      await pump(tester);
      await tapText(tester, 'Add Hackathon');
      await enter(tester, 'Name', 'Half typed');

      await leaveFor(tester, const Duration(seconds: 30));
      expect(locked, findsNothing);

      phone.result = AuthResult.failed;
      await leaveFor(tester, const Duration(minutes: 2));
      expect(locked, findsOneWidget);
      expect(find.text('Half typed'), findsNothing);

      // The back button leaves the app instead of the form under the lock.
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call.method);
          return null;
        },
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(calls, contains('SystemNavigator.pop'));

      phone.result = AuthResult.success;
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(find.text('Half typed'), findsOneWidget);
    });

    testWidgets('setting the clock back does not avoid it', (tester) async {
      env.lockFile.file.writeAsStringSync('on');
      await pump(tester);
      expect(locked, findsNothing);
      phone.result = AuthResult.failed;
      await leaveFor(tester, const Duration(minutes: -5));
      expect(locked, findsOneWidget);
    });

    testWidgets('does not shut out an owner without a screen lock', (
      tester,
    ) async {
      env.lockFile.file.writeAsStringSync('on');
      phone.result = AuthResult.noScreenLock;
      await tester.runAsync(() async {
        await pump(tester);
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      expect(locked, findsNothing);
      expect(env.lockFile.isOn, isFalse);
    });
  });

  group('password dialog', () {
    Future<List<String?>> show(
      WidgetTester tester,
      Future<String?> Function(BuildContext) ask,
    ) async {
      final results = <String?>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => results.add(await ask(context)),
                child: const Text('Go'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      return results;
    }

    testWidgets('a new one must be long enough and typed twice', (
      tester,
    ) async {
      final results = await show(tester, askForNewPassword);
      expect(find.textContaining('cannot be reset'), findsOneWidget);
      await enter(tester, 'Password', 'short');
      await tapText(tester, 'Protect');
      expect(find.text('Use at least 8 characters'), findsOneWidget);

      await enter(tester, 'Password', testPassword);
      await enter(tester, 'Password again', 'something else');
      await tapText(tester, 'Protect');
      expect(find.text('The passwords are different'), findsOneWidget);
      expect(results, isEmpty);

      await enter(tester, 'Password again', testPassword);
      await tapText(tester, 'Protect');
      expect(results, [testPassword]);
    });

    testWidgets('says when the last one was wrong', (tester) async {
      final results = await show(
        tester,
        (context) => askForBackupPassword(context, wasWrong: true),
      );
      expect(find.textContaining('does not fit'), findsOneWidget);
      await tapText(tester, 'Cancel');
      expect(results, [null]);
    });
  });

  group('recovery screen', () {
    testWidgets('deletes only after two confirmations', (tester) async {
      var retries = 0;
      var deleted = 0;
      await tester.pumpWidget(
        RecoveryApp(
          isLocked: true,
          onRetry: () async => retries++,
          onStartOver: () async => deleted++,
        ),
      );
      await tapText(tester, 'Try again');
      expect(retries, 1);
      await tapText(tester, 'Start over');
      await tapText(tester, 'Continue');
      await tapText(tester, 'Cancel');
      expect(deleted, 0);
      await tapText(tester, 'Start over');
      await tapText(tester, 'Continue');
      await tapText(tester, 'Delete and start over');
      expect(deleted, 1);
    });

    testWidgets('offers no deletion for other problems', (tester) async {
      await tester.pumpWidget(
        RecoveryApp(
          isLocked: false,
          onRetry: () async {},
          onStartOver: () async {},
        ),
      );
      expect(find.text('Start over'), findsNothing);
    });
  });
}
