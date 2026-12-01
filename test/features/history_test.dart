import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:time_log/src/domain/models/activity.dart';
import 'package:time_log/src/domain/models/time_entry.dart';
import 'package:time_log/src/domain/presence/active_session.dart';
import 'package:time_log/src/domain/timeline_writer.dart';
import 'package:time_log/src/features/entry/entry_sheet.dart';
import 'package:time_log/src/features/history/history_screen.dart';

import '../support/pump_app.dart';
import '../support/tap_targets.dart';

/// SPEC §8.5.
void main() {
  final now = DateTime.utc(2026, 3, 11, 12);
  const specs = Activity(id: 'a1', name: 'Writing specs', colorSeed: 0);
  const email = Activity(id: 'a2', name: 'Email', colorSeed: 1);
  const activities = <String, Activity>{'a1': specs, 'a2': email};

  TimeEntry entry({
    required String id,
    required String activityId,
    required DateTime start,
    DateTime? end,
    String? note,
  }) => TimeEntry(
    id: id,
    activityId: activityId,
    startUtc: start,
    endUtc: end ?? start.add(const Duration(hours: 1)),
    tzName: 'Europe/Berlin',
    note: note,
  );

  List<TimeEntry> twoDays() => <TimeEntry>[
    entry(
      id: 'e1',
      activityId: 'a1',
      start: DateTime.utc(2026, 3, 10, 9),
      note: 'chapter 3',
    ),
    entry(id: 'e2', activityId: 'a2', start: DateTime.utc(2026, 3, 10, 14)),
    entry(id: 'e3', activityId: 'a1', start: DateTime.utc(2026, 3, 11, 9)),
  ];

  Future<WidgetHarness> pumpHistory(
    WidgetTester tester, {
    List<TimeEntry>? entries,
    bool expand = true,
  }) async {
    final h = WidgetHarness(
      now: now,
      activities: activities,
      entries: entries ?? twoDays(),
    );
    when(() => h.writer.delete(any()))
        .thenAnswer((_) async => UndoToken('x', () async {}));
    await h.pump(tester, const HistoryScreen());
    // Activity groups start collapsed; most tests want the rows.
    if (expand) {
      for (final header in find.byType(ExpansionTile).evaluate().toList()) {
        await tester.tap(
          find
              .descendant(
                of: find.byWidget(header.widget),
                matching: find.byType(Row),
              )
              .first,
        );
      }
      await tester.pumpAndSettle();
    }
    return h;
  }

  testWidgets('shows the active total when the period has sessions', (
    tester,
  ) async {
    final h = WidgetHarness(
      now: now,
      activities: activities,
      entries: twoDays(),
      sessions: <ActiveSession>[
        sessionFor(
          id: 's1',
          start: DateTime.utc(2026, 3, 10, 8),
          end: DateTime.utc(2026, 3, 10, 10, 30),
        ),
      ],
    );
    await h.pump(tester, const HistoryScreen());

    expect(find.text('Active 2 h 30 min'), findsOneWidget);
  });

  testWidgets('leaves the active total out when there are no sessions', (
    tester,
  ) async {
    await pumpHistory(tester);

    expect(find.byKey(const Key('history-active-total')), findsNothing);
  });

  testWidgets('entries are grouped by project and activity with sums', (
    tester,
  ) async {
    await pumpHistory(tester);

    // None of the sample entries has a project, so they share one group.
    expect(find.byKey(const Key('project-header-null')), findsOneWidget);
    expect(find.text('No project'), findsOneWidget);
    // Project total 3 h; Writing specs 2 h, Email 1 h. The grand total repeats
    // the project's 3 h.
    expect(find.text('3 h'), findsNWidgets(2));
    expect(find.text('2 h'), findsOneWidget);
    expect(find.text('1 h'), findsWidgets);
    expect(find.byKey(const Key('activity-group-null-a1')), findsOneWidget);
    expect(find.byKey(const Key('activity-group-null-a2')), findsOneWidget);
  });

  testWidgets('switching to day shows only today\'s entries', (tester) async {
    await pumpHistory(tester);

    await tester.tap(find.text('Day'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('history-grand-total')), findsOneWidget);
    expect(find.text('1 h'), findsWidgets);
    expect(find.text('3 h'), findsNothing);
  });

  testWidgets('activity groups start collapsed with a chevron', (tester) async {
    await pumpHistory(tester, expand: false);

    expect(find.byKey(const ValueKey<String>('row-e1')), findsNothing);
    expect(find.byIcon(Icons.expand_more_rounded), findsNWidgets(2));
    // Sums stay visible while collapsed.
    expect(find.text('2 h'), findsOneWidget);
  });

  testWidgets('an activity group expands and collapses', (tester) async {
    await pumpHistory(tester, expand: false);
    const row = ValueKey<String>('row-e1');
    // The header, not the tile's centre: that lands on an entry row.
    final header = find
        .descendant(
          of: find.byKey(const Key('activity-group-null-a1')),
          matching: find.byType(Row),
        )
        .first;

    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.byKey(row), findsOneWidget);

    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.byKey(row), findsNothing);
  });

  testWidgets('a row shows its range, duration and note', (tester) async {
    await pumpHistory(tester);

    expect(
      find.textContaining('chapter 3'),
      findsOneWidget,
      reason: 'the note is what tells two spans of one activity apart',
    );
    expect(find.textContaining('1 h'), findsWidgets);
  });

  testWidgets('search covers both the activity name and the note', (
    tester,
  ) async {
    await pumpHistory(tester);

    // Scoped to the rows: the filter chips carry the same names.
    await tester.enterText(find.byKey(const Key('history-search')), 'chapter');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('row-e1')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('row-e2')), findsNothing);

    await tester.enterText(find.byKey(const Key('history-search')), 'email');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('row-e2')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('row-e1')), findsNothing);
  });

  testWidgets('a search that matches nothing says so', (tester) async {
    await pumpHistory(tester);

    await tester.enterText(find.byKey(const Key('history-search')), 'zzz');
    await tester.pumpAndSettle();

    expect(find.text('Nothing matches'), findsOneWidget);
  });

  testWidgets('the activity filter narrows the list', (tester) async {
    await pumpHistory(tester);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Email'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('row-e2')), findsWidgets);
    expect(
      find.byKey(const ValueKey<String>('row-e1')),
      findsNothing,
      reason: 'filtered out',
    );
  });

  testWidgets('an empty history explains itself', (tester) async {
    await pumpHistory(tester, entries: const <TimeEntry>[]);

    expect(find.text('Nothing tracked yet'), findsOneWidget);
  });

  testWidgets('tapping a row opens its entry sheet', (tester) async {
    await pumpHistory(tester);

    await tester.tap(find.byKey(const ValueKey<String>('row-e2')));
    await tester.pumpAndSettle();

    expect(find.byType(EntrySheet), findsOneWidget);
  });

  testWidgets('the row menu deletes, with undo (SPEC §10.1)', (tester) async {
    // The non-gesture equivalent of the swipe, which is what §10.1 requires.
    final h = await pumpHistory(tester);

    await tester.tap(find.byTooltip('Entry actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    verify(() => h.writer.delete(any())).called(1);
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('swiping a row deletes it too', (tester) async {
    final h = await pumpHistory(tester);

    await tester.drag(
      find.byKey(const ValueKey<String>('row-e2')),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();

    verify(() => h.writer.delete('e2')).called(1);
  });

  testWidgets('stepping back asks the database for the earlier period', (
    tester,
  ) async {
    final h = await pumpHistory(tester);

    await tester.tap(find.byTooltip('Earlier'));
    await tester.pumpAndSettle();

    verify(() => h.entryRepository.watchEntriesInRange(any(), any()))
        .called(greaterThan(1));
  });

  testWidgets('meets SPEC §10 on labelling, targets and contrast', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpHistory(tester);

    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(desktopTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('renders at 2x text scale without overflow', (tester) async {
    final h = WidgetHarness(
      now: now,
      activities: activities,
      entries: twoDays(),
    );
    await h.pump(
      tester,
      const HistoryScreen(),
      textScaler: const TextScaler.linear(2),
    );
    expect(tester.takeException(), isNull);
  });
}
