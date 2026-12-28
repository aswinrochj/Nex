import 'package:flutter/foundation.dart';

enum RecordType { opportunity, milestone, interview, round, event, deadline }

/// Points at one record of any type, for example the owner of a note.
@immutable
class RecordRef {
  const RecordRef(this.type, this.id);

  /// Reverses [toString]. Returns null if [text] is not a reference.
  static RecordRef? tryParse(String? text) {
    final parts = text?.split(':');
    if (parts == null || parts.length != 2) return null;
    final type = RecordType.values.asNameMap()[parts[0]];
    return type == null ? null : RecordRef(type, parts[1]);
  }

  final RecordType type;
  final String id;

  @override
  bool operator ==(Object other) =>
      other is RecordRef && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);

  @override
  String toString() => '${type.name}:$id';
}
