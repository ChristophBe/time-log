import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:time_log/src/app/theme.dart';
import 'package:time_log/src/core/clock.dart';
import 'package:time_log/src/data/repositories/active_session_repository.dart';
import 'package:time_log/src/data/repositories/settings_repository.dart';
import 'package:time_log/src/data/repositories/time_entry_repository.dart';
import 'package:time_log/src/domain/models/activity.dart';
import 'package:time_log/src/domain/models/app_settings.dart';
import 'package:time_log/src/domain/models/project.dart';
import 'package:time_log/src/domain/models/time_entry.dart';
import 'package:time_log/src/domain/presence/active_session.dart';
import 'package:time_log/src/domain/timeline/day_window.dart';
import 'package:time_log/src/domain/timeline_writer.dart';
import 'package:time_log/src/features/entry/entry_providers.dart';
import 'package:time_log/src/features/presence/presence_port.dart';
import 'package:time_log/src/features/presence/presence_providers.dart';
import 'package:time_log/src/features/today/today_providers.dart';

class MockTimelineWriter extends Mock implements TimelineWriter {}

/// Settings live in the database (see `SettingsRepository`), so a screen that
/// writes one would otherwise open a real one inside a widget test.
class MockSettingsRepository extends Mock implements SettingsRepository {}

/// The read side, for screens that query it directly rather than through one
/// of the day providers — the export sheet asks for an arbitrary range.
class MockTimeEntryRepository extends Mock implements TimeEntryRepository {}

class MockActiveSessionRepository extends Mock
    implements ActiveSessionRepository {}

/// Widget tests run against fixed provider state and a mock writer rather than a
/// real database.
///
/// Two reasons: drift's queries complete on the real event loop, which deadlocks
/// inside `testWidgets`' fake-async zone; and the database behaviour is already
/// covered end to end by `test/domain/timeline_writer_test.dart` against real
/// sqlite. What is left to check here is rendering, wiring and semantics.
class WidgetHarness {
  WidgetHarness({
    DateTime? now,
    this.settings = const AppSettings(),
    this.running,
    this.entries = const <TimeEntry>[],
    this.activities = const <String, Activity>{},
    this.projects = const <String, Project>{},
    this.latestProjectByActivity = const <String, String?>{},
    this.projectActivityIds = const <String, Set<String>>{},
    this.suggestions = const <ActivitySuggestion>[],
    this.lastFinished,
    this.dayWindows,
    this.runStart,
    this.runningStream,
    this.dayEntriesStream,
    this.neighbours = (previous: null, next: null),
    this.sessions = const <ActiveSession>[],
    this.presencePort = const UnsupportedPresencePort(),
  }) : clock = FakeClock(now ?? DateTime.utc(2026, 3, 10, 14, 32));

  final FakeClock clock;
  final AppSettings settings;
  final TimeEntry? running;
  final List<TimeEntry> entries;
  final Map<String, Activity> activities;

  /// Projects, by id (SPEC §6.12). None unless a test gives some.
  final Map<String, Project> projects;

  /// Each activity's latest project, behind the composer's default
  /// (SPEC §6.12).
  final Map<String, String?> latestProjectByActivity;

  /// The activities logged under each project (SPEC §8.7).
  final Map<String, Set<String>> projectActivityIds;
  final List<ActivitySuggestion> suggestions;
  final TimeEntry? lastFinished;

  /// Lets a test hand the calendar a 23- or 25-hour day without depending on the
  /// time zone of the machine running the tests.
  final DayWindowCalculator? dayWindows;

  /// A running entry that *changes* while the tree stays mounted, for the one
  /// thing a value stream cannot express: SPEC §6.11 cutting the entry at
  /// midnight under a screen that is already on display. Replaces [running] as
  /// the source of `runningEntryProvider` when it is given.
  final Stream<TimeEntry?>? runningStream;

  /// The day's entries as a fresh stream per subscription, for a test that
  /// needs the read to fail and then succeed — SPEC §9.5's Retry. Replaces
  /// [entries] as the source of `dayEntriesProvider` when it is given.
  final Stream<List<TimeEntry>> Function()? dayEntriesStream;

  /// When the running entry's *run* began, which is earlier than the entry
  /// itself once SPEC §6.11 has cut it at a midnight. Defaults to the running
  /// entry's own start, which is the no-rollover case (SPEC §8.1).
  final DateTime? runStart;

  /// The entries on either side of whichever entry a sheet is showing, which
  /// decide whether its boundaries are shared or free (SPEC §7.1).
  final EntryNeighbours neighbours;

  /// Active sessions on the day (SPEC §9.9).
  final List<ActiveSession> sessions;
  final PresencePort presencePort;

  final MockTimelineWriter writer = MockTimelineWriter();
  final MockSettingsRepository settingsRepository = MockSettingsRepository();
  final MockTimeEntryRepository entryRepository = MockTimeEntryRepository();
  final MockActiveSessionRepository sessionRepository =
      MockActiveSessionRepository();

  /// The harness's suggestions, filtered the way SPEC §9.6 filters them.
  List<ActivitySuggestion> _matching(String query) => query.isEmpty
      ? suggestions
      : suggestions
            .where((s) => s.activity.nameKey.contains(Activity.keyFor(query)))
            .toList();

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    TextScaler textScaler = TextScaler.noScaling,
    Size surfaceSize = const Size(420, 900),
    Brightness brightness = Brightness.light,
    List<Override> extraOverrides = const <Override>[],
    RouterConfig<Object>? routerConfig,
  }) async {
    when(() => settingsRepository.save(any())).thenAnswer((_) async {});
    // Whatever this harness was given, for any range asked for. A test that
    // cares about the range stubs it again itself.
    when(() => entryRepository.watchEntriesInRange(any(), any()))
        .thenAnswer((_) => Stream<List<TimeEntry>>.value(entries));
    when(() => entryRepository.watchActivitiesById())
        .thenAnswer((_) => Stream<Map<String, Activity>>.value(activities));
    when(() => entryRepository.watchProjectsById())
        .thenAnswer((_) => Stream<Map<String, Project>>.value(projects));
    when(() => sessionRepository.watchRange(any(), any()))
        .thenAnswer((_) => Stream<List<ActiveSession>>.value(sessions));
    when(() => sessionRepository.readForBackup()).thenAnswer((_) async => []);
    when(() => sessionRepository.deleteAll()).thenAnswer((_) async {});
    await tester.binding.setSurfaceSize(surfaceSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appClockProvider.overrideWithValue(clock),
          if (dayWindows != null)
            dayWindowsProvider.overrideWithValue(dayWindows!),
          timelineWriterProvider.overrideWithValue(writer),
          settingsRepositoryProvider.overrideWithValue(settingsRepository),
          timeEntryRepositoryProvider.overrideWithValue(entryRepository),
          activeSessionRepositoryProvider.overrideWithValue(sessionRepository),
          presencePortProvider.overrideWithValue(presencePort),
          daySessionsProvider.overrideWith(
            (ref) => Stream<List<ActiveSession>>.value(sessions),
          ),
          appSettingsProvider.overrideWith(
            (ref) => Stream<AppSettings>.value(settings),
          ),
          runningEntryProvider.overrideWith(
            (ref) => runningStream ?? Stream<TimeEntry?>.value(running),
          ),
          dayEntriesProvider.overrideWith(
            (ref) =>
                dayEntriesStream?.call() ??
                Stream<List<TimeEntry>>.value(entries),
          ),
          activitiesByIdProvider.overrideWith(
            (ref) => Stream<Map<String, Activity>>.value(activities),
          ),
          projectsByIdProvider.overrideWith(
            (ref) => Stream<Map<String, Project>>.value(projects),
          ),
          latestProjectByActivityProvider.overrideWith(
            (ref) =>
                Stream<Map<String, String?>>.value(latestProjectByActivity),
          ),
          projectActivityIdsProvider.overrideWith(
            (ref) => Stream<Map<String, Set<String>>>.value(projectActivityIds),
          ),
          lastFinishedEntryProvider.overrideWith((ref) async => lastFinished),
          runStartUtcProvider.overrideWith(
            (ref) async => runStart ?? running?.startUtc,
          ),
          entryNeighboursProvider.overrideWith((ref, id) async => neighbours),
          activitySuggestionsProvider.overrideWith(
            (ref, query) =>
                Stream<List<ActivitySuggestion>>.value(_matching(query)),
          ),
          // The entry sheet's picker ranks the same way but excludes the
          // entry's own activity rather than the running one (SPEC §6.10).
          relabelSuggestionsProvider.overrideWith((ref, args) {
            final (excludeActivityId, query) = args;
            return Stream<List<ActivitySuggestion>>.value(
              _matching(query)
                  .where((s) => s.activity.id != excludeActivityId)
                  .toList(),
            );
          }),
          secondTickerProvider.overrideWith(
            (ref) => Stream<DateTime>.value(clock.nowUtc()),
          ),
          coarseTickerProvider.overrideWith(
            (ref) => Stream<DateTime>.value(clock.nowUtc()),
          ),
          // Last, so a test can override providers this list does not cover.
          // Overriding one of the above a second time is not allowed -- riverpod
          // rejects a duplicate override outright -- which is why the values
          // that have to *change* mid-test are parameters up there instead.
          ...extraOverrides,
        ],
        child: routerConfig != null
            ? MaterialApp.router(
                routerConfig: routerConfig,
                theme: buildAppTheme(brightness),
                debugShowCheckedModeBanner: false,
                builder: (context, body) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaler: textScaler),
                  child: body!,
                ),
              )
            : MaterialApp(
                theme: buildAppTheme(brightness),
                // Off, as in the real app: the banner sits over the header's
                // trailing controls and would hide them in every golden.
                debugShowCheckedModeBanner: false,
                // Override only the text scaler, inside MaterialApp, so the rest of
                // the MediaQuery (notably the surface size) is preserved.
                builder: (context, body) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaler: textScaler),
                  child: body!,
                ),
                home: child,
              ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

/// Convenience builders for fixtures.
TimeEntry entryFor({
  required String id,
  required String activityId,
  required DateTime start,
  DateTime? end,
  String? note,
}) => TimeEntry(
  id: id,
  activityId: activityId,
  startUtc: start,
  endUtc: end,
  tzName: 'Europe/Berlin',
  note: note,
);

ActiveSession sessionFor({
  required String id,
  required DateTime start,
  DateTime? end,
}) => ActiveSession(
  id: id,
  startUtc: start,
  endUtc: end,
  lastSeenUtc: end ?? start,
  tzName: 'Europe/Berlin',
);

Activity activityFor({
  required String id,
  required String name,
  int colorSeed = 0,
}) => Activity(id: id, name: name, colorSeed: colorSeed);

ActivitySuggestion suggestionFor({
  required Activity activity,
  double score = 1,
  DateTime? lastUsed,
}) => ActivitySuggestion(
  activity: activity,
  score: score,
  lastUsed: lastUsed,
  isPrefixMatch: false,
);

/// UTC calendar days, so a test can reason about pixel offsets without the host
/// time zone shifting everything.
abstract final class FixedUtcDay {
  static DayWindow _day(int day) => DayWindow(
    startUtc: DateTime.utc(2026, 3, day),
    endUtc: DateTime.utc(2026, 3, day + 1),
    year: 2026,
    month: 3,
    day: day,
  );

  static DayWindowCalculator calculator() =>
      FixedDayWindowCalculator(<DayWindow>[_day(9), _day(10), _day(11)]);
}
