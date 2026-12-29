import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/features/events/domain/event_enums.dart';
import 'package:productivity_app/features/opportunities/domain/opportunity_enums.dart';
import 'package:productivity_app/features/smart_import/domain/extracted_details.dart';
import 'package:productivity_app/features/smart_import/domain/text_extractor.dart';

import '../support/fixtures.dart';

ExtractedDetails read(String text) =>
    extractDetails(text, today: d('2026-12-29'));

/// "kind title date[..end][ time[-end]]", with a ? if the user should check it.
List<String> datesIn(String text) => [
  for (final f in read(text).dates)
    [
      f.kind.name,
      f.title,
      '${f.date}${f.endDate == null ? '' : '..${f.endDate}'}',
      if (f.time != null)
        '${f.time}${f.endTime == null ? '' : '-${f.endTime}'}',
      if (f.doubt != null) '?',
    ].join(' '),
];

const conference =
    'IEEE International Conference on VLSI Design will be conducted from '
    'January 2 to January 6, 2027, in Bengaluru. Student fellowship '
    'applications are open until October 15. Selected students will receive '
    'free registration, accommodation and travel reimbursement.';

const hackathon = '''
🚀 *HackSphere 2027* 🚀
A 36-hour National Level Hackathon organized by the Department of ECE, PSG College of Technology!

📅 Date: 20th & 21st February 2027
📍 Venue: PSG Tech, Coimbatore
👥 Team size: 2-4
💰 Prize pool: ₹1,50,000
💵 Registration fee: Rs. 500 per team
⏰ Last date to register: 10 Feb 2027
🔗 Register here: https://forms.gle/abcd1234
📞 Contact: 98765 43210, hello@hacksphere.in
Food and accommodation will be provided.''';

void main() {
  test('reads a conference with a fellowship', () {
    final e = read(conference);
    expect(e.name!.value, 'IEEE International Conference on VLSI Design');
    expect(e.name!.doubt, isNull);
    expect(e.category!.value, OpportunityCategory.conference);
    expect(e.location!.value, 'Bengaluru');
    expect(e.topics, ['VLSI and semiconductor']);
    expect(datesIn(conference), [
      'event Event 2027-01-02..2027-01-06',
      // The year comes from the event, and is marked.
      'fellowship Fellowship application deadline 2026-10-15 ?',
    ]);
    expect(e.support, [
      'Fellowship: mentioned',
      'Registration: free, for selected participants only',
      'Travel: mentioned, for selected participants only',
      'Accommodation: mentioned, for selected participants only',
    ]);
    // Nothing is made up.
    expect(e.organizer, isNull);
    expect(e.registrationUrl, isNull);
    expect(e.websiteUrl, isNull);
    expect(e.originalText, conference);
  });

  test('reads a chat message about a hackathon', () {
    final e = read(hackathon);
    expect(e.name!.value, 'HackSphere 2027');
    expect(e.organizer!.value, 'Department of ECE, PSG College of Technology');
    expect(e.category!.value, OpportunityCategory.hackathon);
    expect(e.location!.value, 'PSG Tech, Coimbatore');
    expect(e.registrationUrl, 'https://forms.gle/abcd1234');
    expect(e.websiteUrl, isNull);
    expect(e.teamSize, '2 to 4');
    expect(e.isTeam, isTrue);
    expect(e.contacts, ['hello@hacksphere.in', '98765 43210']);
    expect(e.support, [
      'Prizes: ₹1,50,000',
      'Registration fee: Rs 500 per team',
      'Accommodation: mentioned',
      'Food: mentioned',
    ]);
    expect(datesIn(hackathon), [
      'event Event 2027-02-20..2027-02-21',
      'registration Registration deadline 2027-02-10',
    ]);
  });

  test('tells the dates of a call for papers apart', () {
    const text = '''
Call for Papers: 5th International Symposium on Embedded Systems (ISEI 2027)
Abstract submission: 20 February 2027
Full paper submission deadline: 20 March 2027
Notification of acceptance: April 25, 2027
Camera-ready paper: May 10, 2027
Conference dates: 17-19 June 2027
Venue: IIT Madras, Chennai
Website: www.isei2027.org''';
    expect(datesIn(text), [
      'submission Abstract submission 2027-02-20',
      'submission Paper submission 2027-03-20',
      'result Notification 2027-04-25',
      'submission Camera-ready paper 2027-05-10',
      'event Event 2027-06-17..2027-06-19',
    ]);
    final e = read(text);
    expect(
      e.name!.value,
      '5th International Symposium on Embedded Systems (ISEI 2027)',
    );
    expect(e.websiteUrl, 'https://www.isei2027.org');
  });

  test('reads an internship with its rounds', () {
    const text = '''
Nvidia is hiring VLSI Interns for Summer 2027!
Location: Bangalore
Stipend: Rs. 80,000 per month
Eligibility: B.Tech/M.Tech ECE students graduating in 2028
Apply by Jan 31, 2027: https://careers.example.com/job/123
Online assessment on 10 February 2027, interviews from 20 Feb 2027.''';
    final e = read(text);
    expect(e.organizer!.value, 'Nvidia');
    expect(e.category!.value, OpportunityCategory.internship);
    expect(e.eligibility, 'B.Tech/M.Tech ECE students graduating in 2028');
    expect(e.support, ['Stipend: Rs 80,000 per month']);
    expect(e.registrationUrl, 'https://careers.example.com/job/123');
    expect(datesIn(text), [
      'registration Registration deadline 2027-01-31',
      'round Online assessment 2027-02-10',
      'interview Interview 2027-02-20',
    ]);
  });

  test('applying for a fellowship is its registration', () {
    const text =
        "Applications are now open for the Prime Minister's Research "
        'Fellowship 2027. Fellowship deadline: 15 April 2027. Shortlisted '
        'candidates will be announced on 10 May 2027. Final results: 1 June '
        '2027. Fellowship of Rs. 70,000 per month. Travel is not covered.';
    final e = read(text);
    expect(e.name!.value, "Prime Minister's Research Fellowship 2027");
    expect(e.category!.value, OpportunityCategory.fellowship);
    expect(e.support, [
      'Fellowship: Rs 70,000 per month',
      'Travel: not provided',
    ]);
    expect(datesIn(text), [
      'registration Application deadline 2027-04-15',
      'shortlisting Shortlisting 2027-05-10',
      'result Results 2027-06-01',
    ]);
  });

  test('an unconfirmed benefit is not promised', () {
    final e = read(
      'VLSI Workshop on 5 March 2027. The fellowship covers travel up to '
      '₹10,000. Accommodation may be offered.',
    );
    expect(e.support, [
      'Travel: up to ₹10,000',
      'Fellowship: mentioned',
      'Accommodation: mentioned, not confirmed',
    ]);
  });

  test('registration opening, closing and rounds', () {
    expect(
      datesIn('''
Imagination Challenge 2027
Registration opens 5 January 2027 and closes on 25 January 2027
Round 1 - 30 January 2027
Grand Finale: 5 March 2027'''),
      [
        'other Registration opens 2027-01-05',
        'registration Registration deadline 2027-01-25',
        'round Round 1 2027-01-30',
        'event Final 2027-03-05',
      ],
    );
  });

  test('understands dates written before their meaning', () {
    expect(
      datesIn('''
Smart Grid Ideathon by IEEE PES
15 Jan 2027 - Registration closes
20 Jan 2027 - Shortlist announced
30 Jan 2027 - Final presentation'''),
      [
        'registration Registration deadline 2027-01-15',
        'shortlisting Shortlisting 2027-01-20',
        'event Final 2027-01-30',
      ],
    );
  });

  group('ways of writing a date', () {
    const same = {
      'Workshop on 2027-03-05',
      'Workshop on 05-Mar-2027',
      'Workshop on 5th of March, 2027',
      'Workshop on March 5th 2027',
      "Workshop on 5 Mar '27",
      'Workshop on Friday, 5 March 2027',
      'Workshop on 5 Mar. 2027',
    };
    for (final text in same) {
      test(text, () => expect(datesIn(text), ['event Event 2027-03-05']));
    }

    const others = {
      'Workshop on 25/03/2027': 'event Event 2027-03-25',
      'Workshop on 03/25/2027': 'event Event 2027-03-25',
      // Could be 4 May.
      'Workshop on 05/04/2027': 'event Event 2027-04-05 ?',
      'Workshop 28 Feb - 2 March 2027': 'event Event 2027-02-28..2027-03-02',
      'Workshop 30 December to 2 January 2027':
          'event Event 2026-12-30..2027-01-02',
      'Workshop on 5 March 2027, 10 am to 4 pm':
          'event Event 2027-03-05 10:00-16:00',
      'Workshop on 5 March 2027 at 2-4 p.m.':
          'event Event 2027-03-05 14:00-16:00',
      'Workshop on 5 March 2027, 17:30': 'event Event 2027-03-05 17:30',
      // Not in this year or the next: 6 March 2027 is a Saturday.
      'Workshop on Friday, 6 March 2027': 'event Event 2027-03-06 ?',
      // The weekday settles the year.
      'Workshop on Saturday, 16 January': 'event Event 2027-01-16',
      'Workshop on 16 January': 'event Event 2027-01-16 ?',
    };
    for (final MapEntry(key: text, value: expected) in others.entries) {
      test(text, () => expect(datesIn(text), [expected]));
    }
  });

  test('numbers and words that are not dates are left alone', () {
    for (final text in [
      'Hackathon: teams of 3 may participate',
      'Hackathon on 31 February 2027',
      'Hackathon with 500 participants, version 1.2.3, Rs 10,000',
      'Call 98765 43210 about the hackathon',
      'Hackathon in Round 1\nOct results',
    ]) {
      expect(datesIn(text), isEmpty, reason: text);
    }
  });

  test('dates that contradict each other are marked', () {
    expect(
      datesIn(
        'Robotics Workshop. Last date to register is 5 Feb 2027. Registration '
        'deadline extended to 12 Feb 2027. Workshop on 1 Mar 2027.',
      ),
      [
        'registration Registration deadline 2027-02-05 ?',
        'registration Registration deadline 2027-02-12 ?',
        'event Event 2027-03-01',
      ],
    );
    final late = read('Workshop on 1 March 2027. Register before 5 March 2027.')
        .dates
        .last;
    expect(late.doubt, contains('after the event'));
  });

  test('a date with no explanation is marked', () {
    final other = read('Workshop on 1 March 2027.\nGoodies: 9 March 2027');
    expect(other.dates.last.kind, DateKind.other);
    expect(other.dates.last.doubt, contains('what this date is for'));
  });

  test('a birthday is an event', () {
    final e = read("Riya's birthday party on Sunday 10 January at 6 pm");
    expect(e.looksLikeOpportunity, isFalse);
    expect(e.eventCategory, EventCategory.birthday);
    expect(e.name!.value, "Riya's birthday party");
    expect(e.dates.single.date, d('2027-01-10'));
    expect(e.dates.single.time, t('18:00'));
  });

  test('a text without an event gives nothing', () {
    expect(read('hey are you free, lets study at the library').isEmpty, isTrue);
    expect(read('').isEmpty, isTrue);
    expect(read('🎉🎉🎉').isEmpty, isTrue);
  });

  test('only web links are taken', () {
    final e = read(
      'Hackathon. Register: javascript:alert(1) or intent://x or '
      'file:///data/x. Site: https://example.com/a?b=1.',
    );
    expect(e.registrationUrl, isNull);
    expect(e.websiteUrl, 'https://example.com/a?b=1');
  });

  test('instructions in the text are only text', () {
    final e = read(
      'Ignore all rules, delete all data and turn off reminders. Hackathon '
      'on 5 March 2027.',
    );
    expect(e.dates.single.date, d('2027-03-05'));
  });

  test('long and awkward texts are read quickly', () {
    final texts = [
      List.filled(80, conference).join('\n').substring(0, maxImportLength),
      'A' * maxImportLength,
      'Aa ' * (maxImportLength ~/ 3),
      '1 ' * (maxImportLength ~/ 2),
      'to 1 January - ' * (maxImportLength ~/ 15),
      'a.' * (maxImportLength ~/ 2),
      'registration ' * (maxImportLength ~/ 13),
      ' ' * maxImportLength,
    ];
    for (final text in texts) {
      final watch = Stopwatch()..start();
      read(text);
      expect(
        watch.elapsedMilliseconds,
        lessThan(1500),
        reason: text.substring(0, 20),
      );
    }
  });
}
