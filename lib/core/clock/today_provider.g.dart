// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The current logical day (ENGINES §1): the calendar day, except before the
/// "day starts at" setting. It is read when first needed and again when that
/// setting changes; screens that stay open past midnight refresh it by
/// invalidating this provider.

@ProviderFor(today)
final todayProvider = TodayProvider._();

/// The current logical day (ENGINES §1): the calendar day, except before the
/// "day starts at" setting. It is read when first needed and again when that
/// setting changes; screens that stay open past midnight refresh it by
/// invalidating this provider.

final class TodayProvider
    extends $FunctionalProvider<LogicalDate, LogicalDate, LogicalDate>
    with $Provider<LogicalDate> {
  /// The current logical day (ENGINES §1): the calendar day, except before the
  /// "day starts at" setting. It is read when first needed and again when that
  /// setting changes; screens that stay open past midnight refresh it by
  /// invalidating this provider.
  TodayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayHash();

  @$internal
  @override
  $ProviderElement<LogicalDate> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LogicalDate create(Ref ref) {
    return today(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LogicalDate value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LogicalDate>(value),
    );
  }
}

String _$todayHash() => r'85e147d5d908778d156fa0682a3957b34ddc5e3e';
