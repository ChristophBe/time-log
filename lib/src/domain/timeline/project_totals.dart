import '../models/time_entry.dart';
import 'clipping.dart';

/// Tracked time for one activity inside a project, with the entries behind it.
class ActivityTotal {
  const ActivityTotal({
    required this.activityId,
    required this.total,
    required this.entries,
  });

  final String activityId;
  final Duration total;

  /// Newest first.
  final List<TimeEntry> entries;
}

/// Tracked time for one project, split by activity. [projectId] is null for
/// entries that belong to no project.
class ProjectTotal {
  const ProjectTotal({
    required this.projectId,
    required this.total,
    required this.activities,
  });

  final String? projectId;
  final Duration total;

  /// Longest first.
  final List<ActivityTotal> activities;
}

/// Groups [entries] by project, then by activity, and sums the parts that fall
/// inside `[from, to)`.
///
/// Clipped like the day totals (SPEC §5.3), so an entry crossing the edge of
/// the period only counts its slice. Projects and activities come out longest
/// first; the "no project" group always comes last.
List<ProjectTotal> computeProjectTotals({
  required Iterable<TimeEntry> entries,
  required DateTime from,
  required DateTime to,
  required DateTime now,
}) {
  final byProject = <String?, Map<String, List<TimeEntry>>>{};
  final sums = <String?, Map<String, Duration>>{};

  for (final entry in entries) {
    final span = clipToWindow(entry, from: from, to: to, now: now);
    if (span == null) continue;

    final slice = span.end.difference(span.start);
    (byProject[entry.projectId] ??= <String, List<TimeEntry>>{})
        .putIfAbsent(entry.activityId, () => <TimeEntry>[])
        .add(entry);
    final activitySums = sums[entry.projectId] ??= <String, Duration>{};
    activitySums[entry.activityId] =
        (activitySums[entry.activityId] ?? Duration.zero) + slice;
  }

  final projects = <ProjectTotal>[
    for (final project in byProject.entries)
      () {
        final activitySums = sums[project.key]!;
        final activities = <ActivityTotal>[
          for (final activity in project.value.entries)
            ActivityTotal(
              activityId: activity.key,
              total: activitySums[activity.key]!,
              entries: activity.value.toList()
                ..sort((a, b) => b.startUtc.compareTo(a.startUtc)),
            ),
        ]..sort((a, b) => b.total.compareTo(a.total));
        return ProjectTotal(
          projectId: project.key,
          total: activities.fold(Duration.zero, (sum, a) => sum + a.total),
          activities: activities,
        );
      }(),
  ];

  projects.sort((a, b) {
    if (a.projectId == null) return b.projectId == null ? 0 : 1;
    if (b.projectId == null) return -1;
    return b.total.compareTo(a.total);
  });
  return projects;
}
