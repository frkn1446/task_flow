// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_permission.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the user closed the Bugün strip.

@ProviderFor(permissionBannerDismissed)
final permissionBannerDismissedProvider = PermissionBannerDismissedProvider._();

/// Whether the user closed the Bugün strip.

final class PermissionBannerDismissedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Whether the user closed the Bugün strip.
  PermissionBannerDismissedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'permissionBannerDismissedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$permissionBannerDismissedHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return permissionBannerDismissed(ref);
  }
}

String _$permissionBannerDismissedHash() =>
    r'6b587c76c15330707b589fde1e533bee888a2791';
