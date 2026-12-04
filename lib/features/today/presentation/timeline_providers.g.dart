// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timeline_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The remembered Bugün view: `true` = timeline (ROADMAP 2.5.2).
///
/// Until a choice is made the Akış theme opens on the timeline and the others
/// on the list (ROADMAP 4.1.2).

@ProviderFor(todayTimelineSelected)
final todayTimelineSelectedProvider = TodayTimelineSelectedProvider._();

/// The remembered Bugün view: `true` = timeline (ROADMAP 2.5.2).
///
/// Until a choice is made the Akış theme opens on the timeline and the others
/// on the list (ROADMAP 4.1.2).

final class TodayTimelineSelectedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// The remembered Bugün view: `true` = timeline (ROADMAP 2.5.2).
  ///
  /// Until a choice is made the Akış theme opens on the timeline and the others
  /// on the list (ROADMAP 4.1.2).
  TodayTimelineSelectedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayTimelineSelectedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayTimelineSelectedHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return todayTimelineSelected(ref);
  }
}

String _$todayTimelineSelectedHash() =>
    r'13dd0dfa446d59a4fb33e90979af9b6ead592ec6';

/// The Bugün timeline: routines with an exact time keep their hour, every
/// other open item flows from now in the order of the list (ROADMAP 2.5.1).

@ProviderFor(todayTimeline)
final todayTimelineProvider = TodayTimelineFamily._();

/// The Bugün timeline: routines with an exact time keep their hour, every
/// other open item flows from now in the order of the list (ROADMAP 2.5.1).

final class TodayTimelineProvider
    extends $FunctionalProvider<TimelineData, TimelineData, TimelineData>
    with $Provider<TimelineData> {
  /// The Bugün timeline: routines with an exact time keep their hour, every
  /// other open item flows from now in the order of the list (ROADMAP 2.5.1).
  TodayTimelineProvider._({
    required TodayTimelineFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'todayTimelineProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$todayTimelineHash();

  @override
  String toString() {
    return r'todayTimelineProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<TimelineData> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TimelineData create(Ref ref) {
    final argument = this.argument as int;
    return todayTimeline(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TimelineData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TimelineData>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TodayTimelineProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$todayTimelineHash() => r'27a7738a8d50f118393a64e375ac6cd9da477040';

/// The Bugün timeline: routines with an exact time keep their hour, every
/// other open item flows from now in the order of the list (ROADMAP 2.5.1).

final class TodayTimelineFamily extends $Family
    with $FunctionalFamilyOverride<TimelineData, int> {
  TodayTimelineFamily._()
    : super(
        retry: null,
        name: r'todayTimelineProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The Bugün timeline: routines with an exact time keep their hour, every
  /// other open item flows from now in the order of the list (ROADMAP 2.5.1).

  TodayTimelineProvider call(int deviceBit) =>
      TodayTimelineProvider._(argument: deviceBit, from: this);

  @override
  String toString() => r'todayTimelineProvider';
}
