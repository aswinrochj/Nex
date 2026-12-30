import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart' show ThemeMode;
import 'package:productivity_app/core/domain/record_ref.dart';
import 'package:productivity_app/features/interviews/domain/interview_enums.dart';
import 'package:productivity_app/features/opportunities/domain/opportunity_enums.dart';
import 'package:productivity_app/features/reminders/domain/reminder_defaults.dart';
import 'package:productivity_app/features/reminders/domain/reminder_spec.dart';

import 'fixtures.dart';

const o1Ref = RecordRef(RecordType.opportunity, 'o1');

/// Something in every table.
Future<void> fill(TestEnvironment env) async {
  await env.opportunities.save(
    env.opportunity(),
    teamMembers: ['Asha', 'Ravi'],
    registrationDeadline: d('2026-03-20'),
  );
  await env.opportunities.setStatus('o1', OpportunityStatus.registered);
  await env.milestones.save(
    env.milestone(time: '14:30'),
    reminders: ReminderGroup.otherMilestone.initial,
    notes: 'Line one\n"quoted" – नमस्ते 🎉',
  );
  await env.interviews.save(env.interview(followUpOn: '2026-03-30'));
  await env.interviews.saveRound(
    env.round(),
    reminders: ReminderGroup.interview.initial,
    notes: '',
  );
  await env.interviews.addChecklistItem('i1', ChecklistKind.question, 'Why?');
  await env.events.save(
    env.event().copyWith(link: const Value('https://example.com/party')),
    reminders: ReminderGroup.birthday.initial,
    notes: '',
  );
  await env.deadlines.save(env.deadline(), reminders: [], notes: '');
  await env.attachments.add(o1Ref, 'brochure.pdf', Stream.value([1, 2, 3, 4]));
  await env.reminders.add(
    o1Ref,
    ReminderSpec.absolute(d('2026-03-08'), t('18:30'), message: 'Pay the fee'),
  );
  await env.money.setOpening(d('2026-03-01'), 500000);
  await env.money.save(env.moneyEntry(note: 'Lunch'));
  await env.settings.setUserName('Asha');
  await env.settings.setThemeMode(ThemeMode.dark);
}
