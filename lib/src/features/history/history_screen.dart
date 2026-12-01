import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/design.dart';
import '../../app/palette.dart';
import '../../core/clock.dart';
import '../../core/formatters.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/models/activity.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/time_entry.dart';
import '../../domain/models/project.dart';
import '../../domain/timeline/project_totals.dart';
import '../../domain/timeline_writer.dart';
import '../entry/entry_sheet.dart';
import '../today/action_feedback.dart';
import '../today/resume_action.dart';
import '../today/today_providers.dart';
import 'history_providers.dart';

/// Everything you have tracked, newest first (SPEC §8.5).
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode(debugLabel: 'history search');

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _delete(TimeEntry entry) async {
    final undo = await ref.read(timelineWriterProvider).delete(entry.id);
    if (!mounted) return;
    showUndoableFeedback(context, message: 'Entry deleted', undo: undo);
  }

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(historyProjectGroupsProvider);
    final projects =
        ref.watch(projectsByIdProvider).value ?? const <String, Project>{};
    final active = ref.watch(historyActiveTotalProvider).value;
    final grandTotal = groups.fold<Duration>(
      Duration.zero,
      (sum, g) => sum + g.total,
    );
    final activities =
        ref.watch(activitiesByIdProvider).value ?? const <String, Activity>{};
    final filter = ref.watch(historyActivityFilterProvider);
    final searching = ref.watch(historyQueryProvider).trim().isNotEmpty;

    // The shortcut itself is global and lives in the shell (SPEC §10.5); this
    // is the half that knows where the cursor goes.
    ref.listen<int>(
      historySearchRequestProvider,
      (_, _) => _searchFocus.requestFocus(),
    );

    return Builder(
      builder: (context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: <Widget>[
              const _PeriodBar(),
              _SearchBar(
                controller: _search,
                focusNode: _searchFocus,
                onChanged: (value) =>
                    ref.read(historyQueryProvider.notifier).set(value),
              ),
              if (activities.length > 1)
                _ActivityFilter(
                  activities: activities.values.toList(),
                  selected: filter,
                  onSelected: (id) =>
                      ref.read(historyActivityFilterProvider.notifier).set(id),
                ),
              if (groups.isNotEmpty || active != null)
                _GrandTotal(total: grandTotal, active: active),
              Expanded(
                child: groups.isEmpty
                    ? const _NothingFound()
                    : CustomScrollView(
                        slivers: <Widget>[
                          for (final group in groups)
                            SliverMainAxisGroup(
                              slivers: <Widget>[
                                SliverPersistentHeader(
                                  pinned: true,
                                  delegate: _TotalHeaderDelegate(
                                    key: 'project-header-${group.projectId}',
                                    title: group.projectId == null
                                        ? 'No project'
                                        : projects[group.projectId]?.name ??
                                              'Project',
                                    total: group.total,
                                    context: context,
                                  ),
                                ),
                                SliverList.list(
                                  children: <Widget>[
                                    for (final activity in group.activities)
                                      _ActivityGroup(
                                        key: ValueKey<String>(
                                          'activity-group-'
                                          '${group.projectId}-'
                                          '${activity.activityId}',
                                        ),
                                        total: activity,
                                        activity:
                                            activities[activity.activityId],
                                        onDelete: _delete,
                                        // A search is looking for entries, so show them.
                                        expanded: searching,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Day/Week/Month with arrows to step back through earlier periods.
class _PeriodBar extends ConsumerWidget {
  const _PeriodBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(historyPeriodUnitProvider);
    final offset = ref.watch(historyPeriodOffsetProvider);
    final range = ref.watch(historyRangeProvider);
    final format = period == HistoryPeriod.month
        ? DateFormat.yMMMM()
        : DateFormat.MMMd();
    final label = switch (period) {
      HistoryPeriod.day => DateFormat.yMMMEd().format(range.firstDay),
      HistoryPeriod.week =>
        '${format.format(range.firstDay)} – '
            '${format.format(range.lastDay)}',
      HistoryPeriod.month => format.format(range.firstDay),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, 0),
      child: Column(
        children: <Widget>[
          SegmentedButton<HistoryPeriod>(
            key: const Key('history-period'),
            showSelectedIcon: false,
            segments: const <ButtonSegment<HistoryPeriod>>[
              ButtonSegment(value: HistoryPeriod.day, label: Text('Day')),
              ButtonSegment(value: HistoryPeriod.week, label: Text('Week')),
              ButtonSegment(value: HistoryPeriod.month, label: Text('Month')),
            ],
            selected: <HistoryPeriod>{period},
            onSelectionChanged: (selection) {
              ref.read(historyPeriodUnitProvider.notifier).set(selection.first);
              ref.read(historyPeriodOffsetProvider.notifier).reset();
            },
          ),
          Row(
            children: <Widget>[
              IconButton(
                tooltip: 'Earlier',
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () =>
                    ref.read(historyPeriodOffsetProvider.notifier).earlier(),
              ),
              Expanded(
                child: Text(
                  label,
                  key: const Key('history-range-label'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              IconButton(
                tooltip: 'Later',
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: offset == 0
                    ? null
                    : () => ref
                          .read(historyPeriodOffsetProvider.notifier)
                          .later(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GrandTotal extends StatelessWidget {
  const _GrandTotal({required this.total, required this.active});

  final Duration total;

  /// Time at the computer (SPEC §9.9); null when none was recorded.
  final Duration? active;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
    child: Row(
      children: <Widget>[
        Expanded(
          child: Text('Total', style: Theme.of(context).textTheme.titleSmall),
        ),
        if (active != null) ...<Widget>[
          Text(
            'Active ${formatDuration(active!)}',
            key: const Key('history-active-total'),
            style: AppType.numeric(
              Theme.of(context).textTheme.labelMedium,
            )?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            semanticsLabel: 'Active ${formatDurationVerbose(active!)}',
          ),
          const SizedBox(width: Insets.md),
        ],
        Text(
          formatDuration(total),
          key: const Key('history-grand-total'),
          style: AppType.numeric(Theme.of(context).textTheme.titleSmall),
          semanticsLabel: 'Total ${formatDurationVerbose(total)}',
        ),
      ],
    ),
  );
}

/// One activity inside a project: its sum, expanding to the entries.
class _ActivityGroup extends ConsumerStatefulWidget {
  const _ActivityGroup({
    required this.total,
    required this.activity,
    required this.onDelete,
    required this.expanded,
    super.key,
  });

  final bool expanded;
  final ActivityTotal total;
  final Activity? activity;
  final void Function(TimeEntry) onDelete;

  @override
  ConsumerState<_ActivityGroup> createState() => _ActivityGroupState();
}

class _ActivityGroupState extends ConsumerState<_ActivityGroup> {
  late bool _open = widget.expanded;

  @override
  Widget build(BuildContext context) {
    final total = widget.total;
    final activity = widget.activity;
    final colors = ActivityPalette.forSeed(
      activity?.colorSeed ?? 0,
      Theme.of(context).brightness,
    );
    return ExpansionTile(
      initiallyExpanded: widget.expanded,
      onExpansionChanged: (open) => setState(() => _open = open),
      // Our own chevron rather than the tile's default, so it is always drawn
      // and always in the same colour as the other secondary icons.
      trailing: AnimatedRotation(
        turns: _open ? 0.5 : 0,
        duration: const Duration(milliseconds: 200),
        child: Icon(
          Icons.expand_more_rounded,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      maintainState: false,
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: Insets.lg),
      leading: Container(
        width: Metrics.colorDot,
        height: Metrics.colorDot,
        decoration: BoxDecoration(color: colors.edge, shape: BoxShape.circle),
      ),
      // The sum sits in the title so the tile keeps its expand chevron, which
      // is what tells you the group collapses.
      title: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              activity?.name ?? 'Activity',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            formatDuration(total.total),
            style: AppType.numeric(Theme.of(context).textTheme.labelLarge),
            semanticsLabel: formatDurationVerbose(total.total),
          ),
        ],
      ),
      children: <Widget>[
        for (final entry in total.entries)
          _HistoryRow(
            key: ValueKey<String>('row-${entry.id}'),
            entry: entry,
            activity: activity,
            onDelete: () => widget.onDelete(entry),
          ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      Insets.lg,
      Insets.md,
      Insets.lg,
      Insets.sm,
    ),
    child: TextField(
      key: const Key('history-search'),
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search activities and notes',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              ),
      ),
    ),
  );
}

/// Filter by activity, as chips: the set is small and already colour-coded.
class _ActivityFilter extends StatelessWidget {
  const _ActivityFilter({
    required this.activities,
    required this.selected,
    required this.onSelected,
  });

  final List<Activity> activities;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(right: Insets.sm),
          child: ChoiceChip(
            label: const Text('All'),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
        ),
        for (final activity in activities)
          Padding(
            padding: const EdgeInsets.only(right: Insets.sm),
            child: ChoiceChip(
              label: Text(activity.name),
              selected: selected == activity.id,
              onSelected: (isSelected) =>
                  onSelected(isSelected ? activity.id : null),
            ),
          ),
      ],
    ),
  );
}

/// A project's name and what it came to, pinned while its activities scroll.
class _TotalHeaderDelegate extends SliverPersistentHeaderDelegate {
  _TotalHeaderDelegate({
    required this.key,
    required this.title,
    required this.total,
    required BuildContext context,
  }) : _extent = MediaQuery.textScalerOf(context).scale(40);

  final String key;
  final String title;
  final Duration total;
  final double _extent;

  @override
  double get minExtent => _extent;

  @override
  double get maxExtent => _extent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      key: Key(key),
      color: scheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
      alignment: Alignment.centerLeft,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            formatDuration(total),
            style: AppType.numeric(Theme.of(context).textTheme.labelMedium)
                ?.copyWith(color: scheme.onSurfaceVariant),
            semanticsLabel: 'Tracked ${formatDurationVerbose(total)}',
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_TotalHeaderDelegate old) =>
      old.key != key ||
      old.title != title ||
      old.total != total ||
      old._extent != _extent;
}

/// One entry: what it was, when, how long, and how to pick it back up.
class _HistoryRow extends ConsumerWidget {
  const _HistoryRow({
    required this.entry,
    required this.activity,
    required this.onDelete,
    super.key,
  });

  final TimeEntry entry;
  final Activity? activity;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final now = ref.watch(appClockProvider).nowUtc();
    final colors = ActivityPalette.forSeed(
      activity?.colorSeed ?? 0,
      Theme.of(context).brightness,
    );
    final use24h = settings.use24HourClock;
    final start = entry.startUtc.toLocal();
    final end = entry.endUtc?.toLocal();

    return Dismissible(
      key: ValueKey<String>('dismiss-${entry.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
        child: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.onErrorContainer,
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: Insets.lg),
        onTap: () => showEntrySheet(context, entry),
        leading: Container(
          width: Metrics.colorDot,
          height: Metrics.colorDot,
          decoration: BoxDecoration(color: colors.edge, shape: BoxShape.circle),
        ),
        title: Text(
          activity?.name ?? 'Activity',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          <String>[
            DateFormat.MMMd().format(start),
            '${formatTimeOfDay(start, use24h: use24h)} – '
                '${end == null ? 'now' : formatTimeOfDay(end, use24h: use24h)}',
            formatDuration(entry.durationAt(now)),
            if (entry.note != null && entry.note!.isNotEmpty) entry.note!,
          ].join('  ·  '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        // The swipe has a non-gesture equivalent, as every gesture must
        // (SPEC §10.1): this menu carries delete, and resume, and open.
        trailing: _RowMenu(entry: entry, onDelete: onDelete),
      ),
    );
  }
}

class _RowMenu extends ConsumerWidget {
  const _RowMenu({required this.entry, required this.onDelete});

  final TimeEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MenuAnchor(
    builder: (context, controller, _) => IconButton(
      tooltip: 'Entry actions',
      icon: const Icon(Icons.more_vert_rounded),
      onPressed: () =>
          controller.isOpen ? controller.close() : controller.open(),
    ),
    menuChildren: <Widget>[
      MenuItemButton(
        leadingIcon: const Icon(Icons.play_arrow_rounded),
        onPressed: entry.isRunning
            ? null
            : () => resumeOrContinue(context, ref, entry),
        child: const Text('Resume'),
      ),
      MenuItemButton(
        leadingIcon: const Icon(Icons.edit_outlined),
        onPressed: () => showEntrySheet(context, entry),
        child: const Text('Open'),
      ),
      MenuItemButton(
        leadingIcon: const Icon(Icons.delete_outline),
        onPressed: onDelete,
        child: const Text('Delete'),
      ),
    ],
  );
}

class _NothingFound extends ConsumerWidget {
  const _NothingFound();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searching = ref.watch(historyQueryProvider).trim().isNotEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Insets.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              searching ? 'Nothing matches' : 'Nothing tracked yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: Insets.xs),
            Text(
              searching
                  ? 'Try fewer words, or a different activity.'
                  : 'Start something on Today and it will appear here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
