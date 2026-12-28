import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:productivity_app/app/routes.dart';
import 'package:productivity_app/core/domain/record_ref.dart';
import 'package:productivity_app/features/cards/domain/card_data.dart';
import 'package:productivity_app/features/cards/ui/qr_code_view.dart';
import 'package:qr/qr.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';
import '../support/sample_data.dart';

void main() {
  final today = d('2026-03-05');

  group('card text', () {
    late TestEnvironment env;
    setUp(() => env = TestEnvironment());

    test('of a hackathon: organizer, open dates, description, link', () async {
      await env.opportunities.save(
        env.opportunity().copyWith(
          organizer: const Value('Ministry of Education'),
          description: const Value('Build something\nuseful.'),
          registrationUrl: const Value('https://sih.gov.in/register'),
          websiteUrl: const Value('https://sih.gov.in'),
        ),
        teamMembers: ['Ravi'],
        registrationDeadline: d('2026-03-20'),
      );
      await env.milestones.save(
        env.milestone(time: '14:30'),
        reminders: [],
        notes: 'secret',
      );
      await env.milestones.save(
        env.milestone(id: 'old', title: 'Past', date: '2026-01-01'),
        reminders: [],
        notes: '',
      );
      final card = CardData.opportunity(
        (await env.opportunities.find('o1'))!,
        today,
      );
      const expected =
          'Smart India Hackathon\n'
          'Hackathon - Ministry of Education\n'
          'Registration deadline: 20 Mar 2026\n'
          'Round 1: 1 Apr 2026, 2:30 PM\n'
          'Official website: https://sih.gov.in\n'
          'Build something useful.\n'
          'Link: https://sih.gov.in/register';
      expect(card.codeText, expected);
      expect(card.message, expected);
    });

    test('of an interview leaves out what is private', () async {
      await env.interviews.save(
        env.interview().copyWith(
          recruiterContact: const Value('hr@acme.example'),
          preparationNotes: const Value('Weak at graphs'),
        ),
      );
      await env.interviews.saveRound(
        env.round().copyWith(
          meetingUrl: const Value('https://meet.example/secret'),
        ),
        reminders: [],
        notes: '',
      );
      final details = (await env.interviews.watch('i1').first)!;
      expect(
        CardData.interview(details, today).message,
        'Acme\n'
        'Full-time interview - Engineer\n'
        'Technical: 10 Mar 2026, 3:00 PM - Online',
      );
    });

    test('of a yearly event has the next date, not the first', () {
      final text = CardData.event(env.event(), today).codeText;
      expect(text, contains('Date: Friday, 20 March 2026'));
      expect(text, isNot(contains('2000')));
    });

    test('of a deadline has no status or priority', () {
      expect(
        CardData.deadline(env.deadline()).message,
        'Lab report\nAssignment\nDeadline: 15 Mar 2026',
      );
    });

    test('stays within its limits and keeps the link', () {
      final long = List.filled(400, 'नमस्ते 🎉').join(' ');
      final card = CardData.event(
        env.event().copyWith(
          name: long,
          description: Value(long),
          location: Value(long),
          link: const Value('https://example.com/e'),
        ),
        today,
      );
      expect(card.codeText, endsWith('Link: https://example.com/e'));
      expect(card.message, endsWith('Link: https://example.com/e'));
      expect(card.message.length, lessThanOrEqualTo(1000));
      final code = QrCode(payload: QrPayload.fromString(card.codeText));
      expect(code.typeNumber, lessThanOrEqualTo(25));

      final endless = CardData.deadline(
        env.deadline().copyWith(link: Value('https://e.com/${'x' * 5000}')),
      );
      expect(endless.codeText, isNot(contains('xxx')));
    });
  });

  for (final (type, id, title) in [
    (RecordType.opportunity, 'o1', 'Smart India Hackathon'),
    (RecordType.interview, 'i1', 'Acme'),
    (RecordType.event, 'e1', "Asha's birthday"),
    (RecordType.deadline, 'd1', 'Lab report'),
  ]) {
    testWidgets('$title is shared as a picture with its text', (tester) async {
      final env = TestEnvironment();
      await tester.runAsync(() => fill(env));
      final sent = <(List<int>, String)>[];
      await pumpApp(
        tester,
        env: env,
        shareCard: (png, message) async => sent.add((png, message)),
      );
      final ref = RecordRef(type, id);
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push(Routes.record(ref))
          .ignore();
      await tester.pumpAndSettle();
      await tapText(tester, 'QR code and sharing');
      expect(find.byType(QrCodeView), findsOneWidget);
      expect(find.text(title), findsWidgets);

      // Encoding a picture needs real time.
      await tester.runAsync(() async {
        await tester.tap(find.text('Share card'));
        for (var i = 0; i < 50 && sent.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await tester.pumpAndSettle();
      final (png, message) = sent.single;
      expect(png.take(4), [0x89, 0x50, 0x4e, 0x47]);
      expect(message, startsWith(title));
      final picture = (await tester.runAsync(
        () => decodeImageFromList(Uint8List.fromList(png)),
      ))!;
      final pixels = (await tester.runAsync(picture.toByteData))!;
      expect(pixels.getUint8(3), 255, reason: 'no transparent corners');
      if (type == RecordType.opportunity || type == RecordType.deadline) {
        await scrollTo(tester, find.text('Add a link'));
      } else {
        expect(find.text('Add a link'), findsNothing);
      }
    });
  }

  testWidgets('a failure to share is reported', (tester) async {
    final env = TestEnvironment();
    await tester.runAsync(() => fill(env));
    var calls = 0;
    await pumpApp(
      tester,
      env: env,
      shareCard: (_, _) async {
        calls++;
        throw StateError('no app');
      },
    );
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push(Routes.card(const RecordRef(RecordType.event, 'e1')))
        .ignore();
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Share card'));
      for (var i = 0; i < 50 && calls == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('The card could not be shared.'), findsOneWidget);
  });
}
