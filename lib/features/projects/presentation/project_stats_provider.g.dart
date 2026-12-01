// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_stats_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Progress numbers of every project that has tasks, by project id.

@ProviderFor(projectStatsMap)
final projectStatsMapProvider = ProjectStatsMapProvider._();

/// Progress numbers of every project that has tasks, by project id.

final class ProjectStatsMapProvider
    extends
        $FunctionalProvider<
          Map<String, ProjectStats>,
          Map<String, ProjectStats>,
          Map<String, ProjectStats>
        >
    with $Provider<Map<String, ProjectStats>> {
  /// Progress numbers of every project that has tasks, by project id.
  ProjectStatsMapProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectStatsMapProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectStatsMapHash();

  @$internal
  @override
  $ProviderElement<Map<String, ProjectStats>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, ProjectStats> create(Ref ref) {
    return projectStatsMap(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, ProjectStats> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, ProjectStats>>(value),
    );
  }
}

String _$projectStatsMapHash() => r'4527631b8a5e945a5e4c61cd8ee7d0ee0e72ca25';
