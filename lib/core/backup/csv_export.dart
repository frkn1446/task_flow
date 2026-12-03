import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/app_database.dart';

/// One CSV field: quoted when it holds a comma, quote or line break.
String csvField(Object? value) {
  if (value == null) return '';
  final text = value.toString();
  return text.contains(RegExp('[",\n\r]'))
      ? '"${text.replaceAll('"', '""')}"'
      : text;
}

/// A CSV text: [header] then [rows], `\r\n` line ends, behind a UTF-8 byte
/// order mark so spreadsheet programs read the Turkish letters right.
String csvText(List<String> header, Iterable<List<Object?>> rows) {
  final lines = [
    header.map(csvField).join(','),
    for (final r in rows) r.map(csvField).join(','),
  ];
  return '$_byteOrderMark${lines.join('\r\n')}\r\n';
}

const _byteOrderMark = '﻿';

/// CSV export of tasks, timer sessions and routine results (ROADMAP 1.11.4).
class CsvExport {
  const new(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  static String _iso(Object? ms) => ms is int
      ? DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toIso8601String()
      : '';

  Future<String> tasks() async {
    final rows = await _db.customSelect('''
      SELECT t.id, t.title, p.name AS project, t.status, t.estimate_min,
             t.priority, t.deadline, t.planned_date, t.done_at, t.notes
      FROM tasks t LEFT JOIN projects p ON p.id = t.project_id
      WHERE t.deleted_at IS NULL ORDER BY p.name, t.sort_key''').get();
    return csvText(
      [
        'id',
        'title',
        'project',
        'status',
        'estimate_min',
        'priority',
        'deadline',
        'planned_date',
        'done_at',
        'notes',
      ],
      [
        for (final r in rows)
          [
            r.data['id'],
            r.data['title'],
            r.data['project'],
            r.data['status'],
            r.data['estimate_min'],
            r.data['priority'],
            r.data['deadline'],
            r.data['planned_date'],
            _iso(r.data['done_at']),
            r.data['notes'],
          ],
      ],
    );
  }

  Future<String> sessions() async {
    final rows = await _db.customSelect('''
      SELECT s.id, s.target_type, s.target_id, s.state, s.started_at, s.ended_at,
             s.paused_total_ms, s.planned_ms, s.mode, s.manual, s.date,
             COALESCE(t.title, r.title) AS target_title
      FROM timer_sessions s
      LEFT JOIN tasks t ON s.target_type = 'task' AND t.id = s.target_id
      LEFT JOIN routines r ON s.target_type = 'routine' AND r.id = s.target_id
      WHERE s.deleted_at IS NULL ORDER BY s.started_at''').get();
    return csvText(
      [
        'id',
        'target_type',
        'target',
        'state',
        'date',
        'started_at',
        'ended_at',
        'worked_min',
        'planned_min',
        'mode',
        'manual',
      ],
      [
        for (final r in rows)
          [
            r.data['id'],
            r.data['target_type'],
            r.data['target_title'],
            r.data['state'],
            r.data['date'],
            _iso(r.data['started_at']),
            _iso(r.data['ended_at']),
            _workedMin(r.data),
            ((r.data['planned_ms']! as int) / 60000).round(),
            r.data['mode'],
            r.data['manual'],
          ],
      ],
    );
  }

  static Object _workedMin(Map<String, Object?> d) {
    final end = d['ended_at'];
    if (end is! int) return '';
    final ms = end - (d['started_at']! as int) - (d['paused_total_ms']! as int);
    return (ms < 0 ? 0 : ms / 60000).round();
  }

  Future<String> routineLogs() async {
    final rows = await _db.customSelect('''
      SELECT l.id, r.title, l.date, l.outcome, l.completed_at
      FROM routine_logs l JOIN routines r ON r.id = l.routine_id
      WHERE l.deleted_at IS NULL ORDER BY l.date, r.title''').get();
    return csvText(
      ['id', 'routine', 'date', 'outcome', 'completed_at'],
      [
        for (final r in rows)
          [
            r.data['id'],
            r.data['title'],
            r.data['date'],
            r.data['outcome'],
            _iso(r.data['completed_at']),
          ],
      ],
    );
  }

  /// The three CSV files in one zip.
  Future<Uint8List> zip() async {
    final archive = Archive();
    for (final (name, text) in [
      ('tasks.csv', await tasks()),
      ('timer_sessions.csv', await sessions()),
      ('routine_logs.csv', await routineLogs()),
    ]) {
      final bytes = utf8.encode(text);
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    }
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  /// `task_flow_csv_20261203_0930.zip`.
  String get fileName {
    final at = _clock.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final day = '${at.year}${two(at.month)}${two(at.day)}';
    return 'task_flow_csv_${day}_${two(at.hour)}${two(at.minute)}.zip';
  }
}
