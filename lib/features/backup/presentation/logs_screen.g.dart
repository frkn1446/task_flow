// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logs_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The text of the newest log files, newest entries last (ROADMAP 1.11.5).

@ProviderFor(logText)
final logTextProvider = LogTextProvider._();

/// The text of the newest log files, newest entries last (ROADMAP 1.11.5).

final class LogTextProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// The text of the newest log files, newest entries last (ROADMAP 1.11.5).
  LogTextProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logTextProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logTextHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return logText(ref);
  }
}

String _$logTextHash() => r'eef1ec1892f826f0f6133cb6e02d3e9a267f9071';
