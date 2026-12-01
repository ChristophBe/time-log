// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(HistoryPeriodUnit)
final historyPeriodUnitProvider = HistoryPeriodUnitProvider._();

final class HistoryPeriodUnitProvider
    extends $NotifierProvider<HistoryPeriodUnit, HistoryPeriod> {
  HistoryPeriodUnitProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyPeriodUnitProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyPeriodUnitHash();

  @$internal
  @override
  HistoryPeriodUnit create() => HistoryPeriodUnit();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HistoryPeriod value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HistoryPeriod>(value),
    );
  }
}

String _$historyPeriodUnitHash() => r'3d37cd50f0247ed100e8dbf4e2ae797af1b7239a';

abstract class _$HistoryPeriodUnit extends $Notifier<HistoryPeriod> {
  HistoryPeriod build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HistoryPeriod, HistoryPeriod>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HistoryPeriod, HistoryPeriod>,
              HistoryPeriod,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// How many periods back from the current one is shown; 0 is the current one.

@ProviderFor(HistoryPeriodOffset)
final historyPeriodOffsetProvider = HistoryPeriodOffsetProvider._();

/// How many periods back from the current one is shown; 0 is the current one.
final class HistoryPeriodOffsetProvider
    extends $NotifierProvider<HistoryPeriodOffset, int> {
  /// How many periods back from the current one is shown; 0 is the current one.
  HistoryPeriodOffsetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyPeriodOffsetProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyPeriodOffsetHash();

  @$internal
  @override
  HistoryPeriodOffset create() => HistoryPeriodOffset();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$historyPeriodOffsetHash() =>
    r'459f257267c05c45a73c3e712ab8dc2e024afa0d';

/// How many periods back from the current one is shown; 0 is the current one.

abstract class _$HistoryPeriodOffset extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Bumped when something asks History to start searching.
///
/// A signal rather than a shared FocusNode: SPEC §10.5 makes Cmd/Ctrl+F global,
/// so the shortcut lives in the shell — which has no business holding the
/// search field's focus node, and may not even have built History yet.

@ProviderFor(HistorySearchRequest)
final historySearchRequestProvider = HistorySearchRequestProvider._();

/// Bumped when something asks History to start searching.
///
/// A signal rather than a shared FocusNode: SPEC §10.5 makes Cmd/Ctrl+F global,
/// so the shortcut lives in the shell — which has no business holding the
/// search field's focus node, and may not even have built History yet.
final class HistorySearchRequestProvider
    extends $NotifierProvider<HistorySearchRequest, int> {
  /// Bumped when something asks History to start searching.
  ///
  /// A signal rather than a shared FocusNode: SPEC §10.5 makes Cmd/Ctrl+F global,
  /// so the shortcut lives in the shell — which has no business holding the
  /// search field's focus node, and may not even have built History yet.
  HistorySearchRequestProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historySearchRequestProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historySearchRequestHash();

  @$internal
  @override
  HistorySearchRequest create() => HistorySearchRequest();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$historySearchRequestHash() =>
    r'9cb06582714b06d9a2f4279e9635cc78cf755499';

/// Bumped when something asks History to start searching.
///
/// A signal rather than a shared FocusNode: SPEC §10.5 makes Cmd/Ctrl+F global,
/// so the shortcut lives in the shell — which has no business holding the
/// search field's focus node, and may not even have built History yet.

abstract class _$HistorySearchRequest extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// What is typed in the search field (SPEC §8.5).

@ProviderFor(HistoryQuery)
final historyQueryProvider = HistoryQueryProvider._();

/// What is typed in the search field (SPEC §8.5).
final class HistoryQueryProvider
    extends $NotifierProvider<HistoryQuery, String> {
  /// What is typed in the search field (SPEC §8.5).
  HistoryQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyQueryHash();

  @$internal
  @override
  HistoryQuery create() => HistoryQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$historyQueryHash() => r'eecccd4232e5e1623b4a175d052e3b6bab438b07';

/// What is typed in the search field (SPEC §8.5).

abstract class _$HistoryQuery extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The activity the list is filtered to, or null for all of them.

@ProviderFor(HistoryActivityFilter)
final historyActivityFilterProvider = HistoryActivityFilterProvider._();

/// The activity the list is filtered to, or null for all of them.
final class HistoryActivityFilterProvider
    extends $NotifierProvider<HistoryActivityFilter, String?> {
  /// The activity the list is filtered to, or null for all of them.
  HistoryActivityFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyActivityFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyActivityFilterHash();

  @$internal
  @override
  HistoryActivityFilter create() => HistoryActivityFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$historyActivityFilterHash() =>
    r'f804fe92c2fa3c798c0a699498b733a1db812d78';

/// The activity the list is filtered to, or null for all of them.

abstract class _$HistoryActivityFilter extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The selected period as local calendar days; weeks start on Monday.

@ProviderFor(historyRange)
final historyRangeProvider = HistoryRangeProvider._();

/// The selected period as local calendar days; weeks start on Monday.

final class HistoryRangeProvider
    extends $FunctionalProvider<HistoryRange, HistoryRange, HistoryRange>
    with $Provider<HistoryRange> {
  /// The selected period as local calendar days; weeks start on Monday.
  HistoryRangeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyRangeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyRangeHash();

  @$internal
  @override
  $ProviderElement<HistoryRange> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HistoryRange create(Ref ref) {
    return historyRange(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HistoryRange value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HistoryRange>(value),
    );
  }
}

String _$historyRangeHash() => r'3663521a696b175e78af0e59099c2f5a36cfabc0';

/// Every live entry in the selected period, newest first.

@ProviderFor(historyEntries)
final historyEntriesProvider = HistoryEntriesProvider._();

/// Every live entry in the selected period, newest first.

final class HistoryEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TimeEntry>>,
          List<TimeEntry>,
          Stream<List<TimeEntry>>
        >
    with $FutureModifier<List<TimeEntry>>, $StreamProvider<List<TimeEntry>> {
  /// Every live entry in the selected period, newest first.
  HistoryEntriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyEntriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyEntriesHash();

  @$internal
  @override
  $StreamProviderElement<List<TimeEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TimeEntry>> create(Ref ref) {
    return historyEntries(ref);
  }
}

String _$historyEntriesHash() => r'4b49a4aedb7718e73831c91116cc96b867cd9dd0';

/// The entries the list should show: loaded, then filtered, then searched.
///
/// Search covers the activity's name *and* the entry's note, because the note
/// is what distinguishes two spans of the same activity (SPEC §5.1) and is
/// therefore what you remember about one.

@ProviderFor(visibleHistory)
final visibleHistoryProvider = VisibleHistoryProvider._();

/// The entries the list should show: loaded, then filtered, then searched.
///
/// Search covers the activity's name *and* the entry's note, because the note
/// is what distinguishes two spans of the same activity (SPEC §5.1) and is
/// therefore what you remember about one.

final class VisibleHistoryProvider
    extends
        $FunctionalProvider<List<TimeEntry>, List<TimeEntry>, List<TimeEntry>>
    with $Provider<List<TimeEntry>> {
  /// The entries the list should show: loaded, then filtered, then searched.
  ///
  /// Search covers the activity's name *and* the entry's note, because the note
  /// is what distinguishes two spans of the same activity (SPEC §5.1) and is
  /// therefore what you remember about one.
  VisibleHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleHistoryHash();

  @$internal
  @override
  $ProviderElement<List<TimeEntry>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<TimeEntry> create(Ref ref) {
    return visibleHistory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TimeEntry> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TimeEntry>>(value),
    );
  }
}

String _$visibleHistoryHash() => r'98331dc8ef2b63c7931f0a7bf9d56a31edf697b8';

/// The visible entries grouped by project, then activity, with sums.

@ProviderFor(historyProjectGroups)
final historyProjectGroupsProvider = HistoryProjectGroupsProvider._();

/// The visible entries grouped by project, then activity, with sums.

final class HistoryProjectGroupsProvider
    extends
        $FunctionalProvider<
          List<ProjectTotal>,
          List<ProjectTotal>,
          List<ProjectTotal>
        >
    with $Provider<List<ProjectTotal>> {
  /// The visible entries grouped by project, then activity, with sums.
  HistoryProjectGroupsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyProjectGroupsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyProjectGroupsHash();

  @$internal
  @override
  $ProviderElement<List<ProjectTotal>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<ProjectTotal> create(Ref ref) {
    return historyProjectGroups(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ProjectTotal> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ProjectTotal>>(value),
    );
  }
}

String _$historyProjectGroupsHash() =>
    r'0c77fb0a96cbed88ac462e9b8c8f134c8b6bfebc';

/// The selected period's active total (SPEC §9.9), or null when it has no
/// sessions, so the screen can leave it out like the Today header does.

@ProviderFor(historyActiveTotal)
final historyActiveTotalProvider = HistoryActiveTotalProvider._();

/// The selected period's active total (SPEC §9.9), or null when it has no
/// sessions, so the screen can leave it out like the Today header does.

final class HistoryActiveTotalProvider
    extends
        $FunctionalProvider<AsyncValue<Duration?>, Duration?, Stream<Duration?>>
    with $FutureModifier<Duration?>, $StreamProvider<Duration?> {
  /// The selected period's active total (SPEC §9.9), or null when it has no
  /// sessions, so the screen can leave it out like the Today header does.
  HistoryActiveTotalProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyActiveTotalProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyActiveTotalHash();

  @$internal
  @override
  $StreamProviderElement<Duration?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Duration?> create(Ref ref) {
    return historyActiveTotal(ref);
  }
}

String _$historyActiveTotalHash() =>
    r'34be7d1187bb36a72fc16bd1825416d5aca5f932';
