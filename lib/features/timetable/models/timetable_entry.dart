import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/utils/campus_time.dart';

class CampusSection {
  const CampusSection({
    required this.id,
    required this.code,
    required this.batch,
    required this.programme,
  });
  factory CampusSection.fromJson(Map<String, dynamic> row) => CampusSection(
    id: row['id'] as String,
    code: row['code'] as String,
    batch: row['batch'] as String,
    programme: row['programme'] as String,
  );
  final String id;
  final String code;
  final String batch;
  final String programme;
}

class TimetableEntry {
  const TimetableEntry({
    required this.weekday,
    required this.start,
    required this.end,
    required this.subject,
    required this.code,
    required this.teacher,
    required this.room,
    this.demo = false,
  });
  factory TimetableEntry.fromJson(Map<String, dynamic> row) => TimetableEntry(
    weekday: row['weekday'] as int,
    start: row['start_time'] as String,
    end: row['end_time'] as String,
    subject: row['subject_name'] as String,
    code: row['subject_code'] as String,
    teacher: row['teacher_name'] as String,
    room: row['room'] as String,
    demo: row['is_demo'] as bool,
  );
  final int weekday;
  final String start;
  final String end;
  final String subject;
  final String code;
  final String teacher;
  final String room;
  final bool demo;

  String get times => '${_timeLabel(start)} – ${_timeLabel(end)}';
}

List<int> _timeParts(String time) =>
    time.split(':').take(2).map(int.parse).toList();
String _timeLabel(String time) {
  final parts = _timeParts(time);
  return DateFormat('h:mm a').format(DateTime(2000, 1, 1, parts[0], parts[1]));
}

class NextClass {
  const NextClass(this.entry, this.startsAt);
  final TimetableEntry entry;
  final tz.TZDateTime startsAt;
}

NextClass? nextClass(Iterable<TimetableEntry> entries, DateTime at) {
  final local = campusDateTime(at);
  NextClass? next;
  for (final entry in entries) {
    final days = (entry.weekday - local.weekday) % 7;
    final parts = _timeParts(entry.start);
    var start = tz.TZDateTime(
      local.location,
      local.year,
      local.month,
      local.day + days,
      parts[0],
      parts[1],
    );
    if (start.isBefore(local)) start = start.add(const Duration(days: 7));
    if (next == null || start.isBefore(next.startsAt)) {
      next = NextClass(entry, start);
    }
  }
  return next;
}
