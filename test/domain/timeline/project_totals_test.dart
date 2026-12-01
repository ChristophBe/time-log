import 'package:flutter_test/flutter_test.dart';
import 'package:time_log/src/domain/models/time_entry.dart';
import 'package:time_log/src/domain/timeline/project_totals.dart';

void main() {
  final from = DateTime.utc(2026, 3, 9);
  final to = DateTime.utc(2026, 3, 16);
  final now = DateTime.utc(2026, 3, 11, 12);

  TimeEntry entry(
    String id,
    String activity,
    String? project,
    DateTime start,
    DateTime? end,
  ) => TimeEntry(
    id: id,
    activityId: activity,
    startUtc: start,
    endUtc: end,
    tzName: 'UTC',
    projectId: project,
  );

  List<ProjectTotal> totals(List<TimeEntry> entries) =>
      computeProjectTotals(entries: entries, from: from, to: to, now: now);

  test('groups by project then activity and sums both levels', () {
    final result = totals(<TimeEntry>[
      entry(
        '1',
        'a',
        'p1',
        DateTime.utc(2026, 3, 10, 9),
        DateTime.utc(2026, 3, 10, 11),
      ),
      entry(
        '2',
        'a',
        'p1',
        DateTime.utc(2026, 3, 10, 13),
        DateTime.utc(2026, 3, 10, 14),
      ),
      entry(
        '3',
        'b',
        'p1',
        DateTime.utc(2026, 3, 10, 15),
        DateTime.utc(2026, 3, 10, 16),
      ),
      entry(
        '4',
        'a',
        'p2',
        DateTime.utc(2026, 3, 11, 9),
        DateTime.utc(2026, 3, 11, 9, 30),
      ),
    ]);

    expect(result.map((p) => p.projectId), <String?>['p1', 'p2']);
    expect(result[0].total, const Duration(hours: 4));
    expect(result[0].activities.map((a) => a.activityId), <String>['a', 'b']);
    expect(result[0].activities[0].total, const Duration(hours: 3));
    expect(result[0].activities[0].entries.map((e) => e.id), <String>[
      '2',
      '1',
    ]);
    expect(result[1].total, const Duration(minutes: 30));
  });

  test('entries without a project come last, however long', () {
    final result = totals(<TimeEntry>[
      entry(
        '1',
        'a',
        null,
        DateTime.utc(2026, 3, 10, 9),
        DateTime.utc(2026, 3, 10, 17),
      ),
      entry(
        '2',
        'a',
        'p1',
        DateTime.utc(2026, 3, 10, 9),
        DateTime.utc(2026, 3, 10, 10),
      ),
    ]);

    expect(result.map((p) => p.projectId), <String?>['p1', null]);
  });

  test('clips to the period and measures a running entry to now', () {
    final result = totals(<TimeEntry>[
      entry(
        '1',
        'a',
        'p1',
        DateTime.utc(2026, 3, 8, 22),
        DateTime.utc(2026, 3, 9, 2),
      ),
      entry('2', 'a', 'p1', DateTime.utc(2026, 3, 11, 10), null),
      entry(
        '3',
        'a',
        'p1',
        DateTime.utc(2026, 3, 1, 10),
        DateTime.utc(2026, 3, 1, 11),
      ),
    ]);

    expect(result.single.total, const Duration(hours: 4));
  });
}
