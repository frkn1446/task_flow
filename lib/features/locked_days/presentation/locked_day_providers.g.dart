// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locked_day_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(lockedDayRepository)
final lockedDayRepositoryProvider = LockedDayRepositoryProvider._();

final class LockedDayRepositoryProvider
    extends
        $FunctionalProvider<
          LockedDayRepository,
          LockedDayRepository,
          LockedDayRepository
        >
    with $Provider<LockedDayRepository> {
  LockedDayRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lockedDayRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lockedDayRepositoryHash();

  @$internal
  @override
  $ProviderElement<LockedDayRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LockedDayRepository create(Ref ref) {
    return lockedDayRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LockedDayRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LockedDayRepository>(value),
    );
  }
}

String _$lockedDayRepositoryHash() =>
    r'5c96aebc950b225e3e128832ce340d8e4581d7bc';

/// The locked ranges, live.

@ProviderFor(lockedDays)
final lockedDaysProvider = LockedDaysProvider._();

/// The locked ranges, live.

final class LockedDaysProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LockedDay>>,
          List<LockedDay>,
          Stream<List<LockedDay>>
        >
    with $FutureModifier<List<LockedDay>>, $StreamProvider<List<LockedDay>> {
  /// The locked ranges, live.
  LockedDaysProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lockedDaysProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lockedDaysHash();

  @$internal
  @override
  $StreamProviderElement<List<LockedDay>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LockedDay>> create(Ref ref) {
    return lockedDays(ref);
  }
}

String _$lockedDaysHash() => r'a6ed6f4f13e0457b920ec14cdbf7a45ea62cf45c';

/// The ranges as the engines take them.

@ProviderFor(lockedRanges)
final lockedRangesProvider = LockedRangesProvider._();

/// The ranges as the engines take them.

final class LockedRangesProvider
    extends
        $FunctionalProvider<
          List<LockedRange>,
          List<LockedRange>,
          List<LockedRange>
        >
    with $Provider<List<LockedRange>> {
  /// The ranges as the engines take them.
  LockedRangesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lockedRangesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lockedRangesHash();

  @$internal
  @override
  $ProviderElement<List<LockedRange>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<LockedRange> create(Ref ref) {
    return lockedRanges(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<LockedRange> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<LockedRange>>(value),
    );
  }
}

String _$lockedRangesHash() => r'7d0cb9ce50d7650880d99c166cf5826ca49e200e';

/// The days routines stop on, for the engines' `lockedDays` arguments.

@ProviderFor(lockedDaySet)
final lockedDaySetProvider = LockedDaySetProvider._();

/// The days routines stop on, for the engines' `lockedDays` arguments.

final class LockedDaySetProvider
    extends
        $FunctionalProvider<
          Set<LogicalDate>,
          Set<LogicalDate>,
          Set<LogicalDate>
        >
    with $Provider<Set<LogicalDate>> {
  /// The days routines stop on, for the engines' `lockedDays` arguments.
  LockedDaySetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lockedDaySetProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lockedDaySetHash();

  @$internal
  @override
  $ProviderElement<Set<LogicalDate>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Set<LogicalDate> create(Ref ref) {
    return lockedDaySet(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<LogicalDate> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<LogicalDate>>(value),
    );
  }
}

String _$lockedDaySetHash() => r'872d6bac511c8f9dc9b2c55470f96a9aa8d83b09';
