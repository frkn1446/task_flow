// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sharePort)
final sharePortProvider = SharePortProvider._();

final class SharePortProvider
    extends $FunctionalProvider<SharePort, SharePort, SharePort>
    with $Provider<SharePort> {
  SharePortProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharePortProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharePortHash();

  @$internal
  @override
  $ProviderElement<SharePort> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SharePort create(Ref ref) {
    return sharePort(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharePort value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharePort>(value),
    );
  }
}

String _$sharePortHash() => r'3a83c2d5072a9733b03b9f7a921d6de2ac051211';

/// Takes what another app shared and makes an Inbox task of it (with the
/// picture attached); returns the title, or `null` when nothing was waiting
/// (ROADMAP 4.6.1).

@ProviderFor(shareImport)
final shareImportProvider = ShareImportProvider._();

/// Takes what another app shared and makes an Inbox task of it (with the
/// picture attached); returns the title, or `null` when nothing was waiting
/// (ROADMAP 4.6.1).

final class ShareImportProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  /// Takes what another app shared and makes an Inbox task of it (with the
  /// picture attached); returns the title, or `null` when nothing was waiting
  /// (ROADMAP 4.6.1).
  ShareImportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shareImportProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shareImportHash();

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    return shareImport(ref);
  }
}

String _$shareImportHash() => r'bde8db6903e18c246856fc284083fdb418a50e0e';
