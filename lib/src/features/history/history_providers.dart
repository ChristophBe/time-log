import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/clock.dart';
import '../../data/repositories/time_entry_repository.dart';
import '../../domain/models/activity.dart';
import '../../domain/models/time_entry.dart';
import '../../data/repositories/active_session_repository.dart';
import '../../domain/presence/active_session.dart';
import '../../domain/timeline/project_totals.dart';
import '../today/today_providers.dart';

part 'history_providers.g.dart';

/// The span the totals cover (SPEC §8.5).
enum HistoryPeriod { day, week, month }

@riverpod
class HistoryPeriodUnit extends _$HistoryPeriodUnit {
  @override
  HistoryPeriod build() => HistoryPeriod.week;

  // ignore: use_setters_to_change_properties
  void set(HistoryPeriod value) => state = value;
}

/// How many periods back from the current one is shown; 0 is the current one.
@riverpod
class HistoryPeriodOffset extends _$HistoryPeriodOffset {
  @override
  int build() => 0;

  void earlier() => state++;

  void later() {
    if (state > 0) state--;
  }

  void reset() => state = 0;
}

/// The instant range `[from, to)` of the selected period, plus a label's dates.
typedef HistoryRange = ({
  DateTime fromUtc,
  DateTime toUtc,
  DateTime firstDay,
  DateTime lastDay,
});

/// Bumped when something asks History to start searching.
///
/// A signal rather than a shared FocusNode: SPEC §10.5 makes Cmd/Ctrl+F global,
/// so the shortcut lives in the shell — which has no business holding the
/// search field's focus node, and may not even have built History yet.
@riverpod
class HistorySearchRequest extends _$HistorySearchRequest {
  @override
  int build() => 0;

  void request() => state++;
}

/// What is typed in the search field (SPEC §8.5).
@riverpod
class HistoryQuery extends _$HistoryQuery {
  @override
  String build() => '';

  // ignore: use_setters_to_change_properties
  void set(String value) => state = value;
}

/// The activity the list is filtered to, or null for all of them.
@riverpod
class HistoryActivityFilter extends _$HistoryActivityFilter {
  @override
  String? build() => null;

  void set(String? activityId) => state = activityId;
}

/// The selected period as local calendar days; weeks start on Monday.
@riverpod
HistoryRange historyRange(Ref ref) {
  final period = ref.watch(historyPeriodUnitProvider);
  final offset = ref.watch(historyPeriodOffsetProvider);
  final calculator = ref.watch(dayWindowsProvider);
  final today = ref.watch(appClockProvider).nowUtc().toLocal();

  final DateTime first;
  final DateTime last;
  switch (period) {
    case HistoryPeriod.day:
      first = DateTime(today.year, today.month, today.day - offset);
      last = first;
    case HistoryPeriod.week:
      final monday = today.day - (today.weekday - DateTime.monday);
      first = DateTime(today.year, today.month, monday - 7 * offset);
      last = DateTime(first.year, first.month, first.day + 6);
    case HistoryPeriod.month:
      first = DateTime(today.year, today.month - offset);
      last = DateTime(first.year, first.month + 1, 0);
  }

  return (
    fromUtc: calculator.forDate(first.year, first.month, first.day).startUtc,
    toUtc: calculator.forDate(last.year, last.month, last.day).endUtc,
    firstDay: first,
    lastDay: last,
  );
}

/// Every live entry in the selected period, newest first.
@riverpod
Stream<List<TimeEntry>> historyEntries(Ref ref) {
  final range = ref.watch(historyRangeProvider);
  return ref
      .watch(timeEntryRepositoryProvider)
      .watchEntriesInRange(range.fromUtc, range.toUtc)
      .map((entries) => entries.reversed.toList());
}

/// The entries the list should show: loaded, then filtered, then searched.
///
/// Search covers the activity's name *and* the entry's note, because the note
/// is what distinguishes two spans of the same activity (SPEC §5.1) and is
/// therefore what you remember about one.
@riverpod
List<TimeEntry> visibleHistory(Ref ref) {
  final entries =
      ref.watch(historyEntriesProvider).value ?? const <TimeEntry>[];
  final activities =
      ref.watch(activitiesByIdProvider).value ?? const <String, Activity>{};
  final filter = ref.watch(historyActivityFilterProvider);
  final query = ref.watch(historyQueryProvider).trim().toLowerCase();

  return entries.where((entry) {
    if (filter != null && entry.activityId != filter) return false;
    if (query.isEmpty) return true;
    final name = activities[entry.activityId]?.name.toLowerCase() ?? '';
    final note = entry.note?.toLowerCase() ?? '';
    return name.contains(query) || note.contains(query);
  }).toList();
}

/// The visible entries grouped by project, then activity, with sums.
@riverpod
List<ProjectTotal> historyProjectGroups(Ref ref) {
  final range = ref.watch(historyRangeProvider);
  return computeProjectTotals(
    entries: ref.watch(visibleHistoryProvider),
    from: range.fromUtc,
    to: range.toUtc,
    now: ref.watch(appClockProvider).nowUtc(),
  );
}

/// The selected period's active total (SPEC §9.9), or null when it has no
/// sessions, so the screen can leave it out like the Today header does.
@riverpod
Stream<Duration?> historyActiveTotal(Ref ref) {
  final range = ref.watch(historyRangeProvider);
  final now = ref.watch(appClockProvider).nowUtc();
  return ref
      .watch(activeSessionRepositoryProvider)
      .watchRange(range.fromUtc, range.toUtc)
      .map(
        (sessions) => sessions.isEmpty
            ? null
            : computeActiveTotal(
                sessions: sessions,
                from: range.fromUtc,
                to: range.toUtc,
                now: now,
              ),
      );
}
