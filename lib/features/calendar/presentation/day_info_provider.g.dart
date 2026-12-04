// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'day_info_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the calendar shows about [day] (ROADMAP 2.4.1–2.4.3).

@ProviderFor(dayInfo)
final dayInfoProvider = DayInfoFamily._();

/// What the calendar shows about [day] (ROADMAP 2.4.1–2.4.3).

final class DayInfoProvider
    extends $FunctionalProvider<DayInfo, DayInfo, DayInfo>
    with $Provider<DayInfo> {
  /// What the calendar shows about [day] (ROADMAP 2.4.1–2.4.3).
  DayInfoProvider._({
    required DayInfoFamily super.from,
    required LogicalDate super.argument,
  }) : super(
         retry: null,
         name: r'dayInfoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$dayInfoHash();

  @override
  String toString() {
    return r'dayInfoProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<DayInfo> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DayInfo create(Ref ref) {
    final argument = this.argument as LogicalDate;
    return dayInfo(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DayInfo value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DayInfo>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DayInfoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$dayInfoHash() => r'eb1d61938597e8ca8564e8856914e9487d3de946';

/// What the calendar shows about [day] (ROADMAP 2.4.1–2.4.3).

final class DayInfoFamily extends $Family
    with $FunctionalFamilyOverride<DayInfo, LogicalDate> {
  DayInfoFamily._()
    : super(
        retry: null,
        name: r'dayInfoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the calendar shows about [day] (ROADMAP 2.4.1–2.4.3).

  DayInfoProvider call(LogicalDate day) =>
      DayInfoProvider._(argument: day, from: this);

  @override
  String toString() => r'dayInfoProvider';
}
