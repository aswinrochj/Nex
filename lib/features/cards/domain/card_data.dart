import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/formats.dart';
import '../../events/data/event_repository.dart';
import '../../events/domain/event_enums.dart';
import '../../events/domain/recurrence_text.dart';
import '../../interviews/domain/interview_enums.dart';
import '../../interviews/domain/interview_views.dart';
import '../../milestones/domain/milestone_enums.dart';
import '../../opportunities/domain/opportunity_views.dart';

enum CardLineKind { date, time, repeat, person, place, link }

typedef CardLine = ({CardLineKind kind, String label, String value});

/// What the info card of a record says, on screen, in its QR code and in the
/// message sent with it.
///
/// It is meant for other people, so it leaves out what is personal: status,
/// priority, notes, attachments, team members, recruiters and meeting links.
@immutable
class CardData {
  const CardData({
    required this.ref,
    required this.category,
    required this.title,
    this.subtitle,
    this.lines = const [],
    this.about,
    this.link,
  });

  factory CardData.opportunity(OpportunityDetails details, LocalDate today) {
    final o = details.opportunity;
    final open = details.milestones.where(
      (m) => m.state == MilestoneState.pending && m.date >= today,
    );
    return CardData(
      ref: RecordRef(RecordType.opportunity, o.id),
      category: o.category.label,
      title: o.name,
      subtitle: o.organizer,
      lines: [
        for (final m in open.take(_maxDates))
          (
            kind: CardLineKind.date,
            label: m.title,
            value: formatDateTime(m.date, m.time),
          ),
        if (o.registrationUrl != null && o.websiteUrl != null)
          (
            kind: CardLineKind.link,
            label: 'Official website',
            value: o.websiteUrl!,
          ),
      ],
      about: o.description,
      link: o.registrationUrl ?? o.websiteUrl,
    );
  }

  factory CardData.interview(InterviewDetails details, LocalDate today) {
    final i = details.interview;
    final open = details.rounds.where(
      (r) => r.state == RoundState.scheduled && r.date >= today,
    );
    return CardData(
      ref: RecordRef(RecordType.interview, i.id),
      category: '${i.jobType.label} interview',
      title: i.company,
      subtitle: i.jobTitle,
      lines: [
        for (final r in open.take(_maxDates))
          (
            kind: CardLineKind.date,
            label: r.title,
            value: [
              formatDateTime(r.date, r.time),
              r.mode.label,
              ?r.venue,
            ].join(' · '),
          ),
      ],
    );
  }

  factory CardData.event(Event event, LocalDate today) {
    final date = event.rule.nextOnOrAfter(today) ?? event.date;
    return CardData(
      ref: RecordRef(RecordType.event, event.id),
      category: event.category.label,
      title: event.name,
      lines: [
        (kind: CardLineKind.date, label: 'Date', value: formatLongDate(date)),
        if (event.startTime != null)
          (
            kind: CardLineKind.time,
            label: 'Time',
            value: [
              formatTime(event.startTime!),
              if (event.endTime != null) formatTime(event.endTime!),
            ].join(' – '),
          ),
        if (event.recurrence != Recurrence.none)
          (
            kind: CardLineKind.repeat,
            label: 'Repeats',
            value: describeRecurrence(event),
          ),
        if (event.personOrOrganizer != null)
          (
            kind: CardLineKind.person,
            label: 'Person or organizer',
            value: event.personOrOrganizer!,
          ),
        if (event.location != null)
          (kind: CardLineKind.place, label: 'Location', value: event.location!),
      ],
      about: event.description,
      link: event.link,
    );
  }

  factory CardData.deadline(Deadline deadline) => CardData(
    ref: RecordRef(RecordType.deadline, deadline.id),
    category: deadline.category.label,
    title: deadline.title,
    lines: [
      (
        kind: CardLineKind.date,
        label: 'Deadline',
        value: formatDateTime(deadline.date, deadline.time),
      ),
    ],
    about: deadline.description,
    link: deadline.link,
  );

  static const _maxDates = 5;

  /// Codes with more text than this are too dense for many phone cameras.
  static const maxCodeBytes = 450;

  /// WhatsApp cuts the caption of a picture at 1,024 characters.
  static const maxMessageLength = 1000;

  final RecordRef ref;
  final String category;
  final String title;
  final String? subtitle;
  final List<CardLine> lines;

  /// The description, which only the shared card shows.
  final String? about;
  final String? link;

  /// The text in the QR code. Any camera app can read it, without the app or a
  /// connection. Lines that do not fit are left out, the link last of all.
  String get codeText =>
      _text((text) => utf8.encode(text).length, maxCodeBytes);

  /// The message that goes with the picture of the card.
  String get message => _text((text) => text.length, maxMessageLength);

  String _text(int Function(String) sizeOf, int limit) {
    final end = [
      if (link != null && sizeOf(link!) < limit ~/ 2) 'Link: ${_plain(link!)}',
    ];
    final result = [_short(_plain(title), 100)];
    for (final line in [
      [category, ?subtitle].join(' - '),
      for (final line in lines) '${line.label}: ${line.value}',
      if (about != null) _short(_plain(about!), 200),
    ].map(_plain)) {
      if (sizeOf([...result, line, ...end].join('\n')) <= limit) {
        result.add(line);
      }
    }
    return [...result, ...end].join('\n');
  }

  static String _short(String text, int length) => text.runes.length <= length
      ? text
      : '${String.fromCharCodes(text.runes.take(length - 3)).trimRight()}...';

  /// One line, without the typographic characters that some scanners garble.
  static String _plain(String text) => text
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp('[·–]'), '-')
      .trim();
}
