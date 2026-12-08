// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(weeklyReviewRepository)
final weeklyReviewRepositoryProvider = WeeklyReviewRepositoryProvider._();

final class WeeklyReviewRepositoryProvider
    extends
        $FunctionalProvider<
          WeeklyReviewRepository,
          WeeklyReviewRepository,
          WeeklyReviewRepository
        >
    with $Provider<WeeklyReviewRepository> {
  WeeklyReviewRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weeklyReviewRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weeklyReviewRepositoryHash();

  @$internal
  @override
  $ProviderElement<WeeklyReviewRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WeeklyReviewRepository create(Ref ref) {
    return weeklyReviewRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WeeklyReviewRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WeeklyReviewRepository>(value),
    );
  }
}

String _$weeklyReviewRepositoryHash() =>
    r'7d3acf5f275111ec4e2c34c0f34e5c22d2fcc5ac';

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

String _$weekSummaryHash() => r'170e13c134bec75c91fe8d1a41fc1f821c1a38c9';
