// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(jobFormService)
final jobFormServiceProvider = JobFormServiceProvider._();

final class JobFormServiceProvider
    extends $FunctionalProvider<JobFormService, JobFormService, JobFormService>
    with $Provider<JobFormService> {
  JobFormServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'jobFormServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$jobFormServiceHash();

  @$internal
  @override
  $ProviderElement<JobFormService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  JobFormService create(Ref ref) {
    return jobFormService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(JobFormService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<JobFormService>(value),
    );
  }
}

String _$jobFormServiceHash() => r'7d04a192f353259d028afdf4d66d6e8cb708e846';
