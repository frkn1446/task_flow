// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The week under review.

@ProviderFor(reviewWeek)
final reviewWeekProvider = ReviewWeekProvider._();

/// The week under review.

final class ReviewWeekProvider
    extends $FunctionalProvider<ReviewWeek, ReviewWeek, ReviewWeek>
    with $Provider<ReviewWeek> {
  /// The week under review.
  ReviewWeekProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reviewWeekProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reviewWeekHash();

  @$internal
  @override
  $ProviderElement<ReviewWeek> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReviewWeek create(Ref ref) {
    return reviewWeek(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReviewWeek value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReviewWeek>(value),
    );
  }
}

String _$reviewWeekHash() => r'8580cf6ebb373974f9f2870cf521c8aea8ae22ef';

/// The numbers of the reviewed week (ROADMAP 2.7.1).

@ProviderFor(weekSummary)
final weekSummaryProvider = WeekSummaryProvider._();

/// The numbers of the reviewed week (ROADMAP 2.7.1).

final class WeekSummaryProvider
    extends $FunctionalProvider<WeekSummary, WeekSummary, WeekSummary>
    with $Provider<WeekSummary> {
  /// The numbers of the reviewed week (ROADMAP 2.7.1).
  WeekSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weekSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weekSummaryHash();

  @$internal
  @override
  $ProviderElement<WeekSummary> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WeekSummary create(Ref ref) {
    return weekSummary(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WeekSummary value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WeekSummary>(value),
    );
  }
}

String _$weekSummaryHash() => r'ed66c21066d2e8516529954a01539e38f7beae5c';
