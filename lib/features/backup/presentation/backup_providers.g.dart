// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The system save/choose dialogs; tests override it with a fake.

@ProviderFor(backupFiles)
final backupFilesProvider = BackupFilesProvider._();

/// The system save/choose dialogs; tests override it with a fake.

final class BackupFilesProvider
    extends $FunctionalProvider<BackupFiles, BackupFiles, BackupFiles>
    with $Provider<BackupFiles> {
  /// The system save/choose dialogs; tests override it with a fake.
  BackupFilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupFilesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupFilesHash();

  @$internal
  @override
  $ProviderElement<BackupFiles> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BackupFiles create(Ref ref) {
    return backupFiles(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackupFiles value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackupFiles>(value),
    );
  }
}

String _$backupFilesHash() => r'41887dc2dbff7cadd4504baf0a595863ad50b4d9';

@ProviderFor(backupService)
final backupServiceProvider = BackupServiceProvider._();

final class BackupServiceProvider
    extends $FunctionalProvider<BackupService, BackupService, BackupService>
    with $Provider<BackupService> {
  BackupServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupServiceHash();

  @$internal
  @override
  $ProviderElement<BackupService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BackupService create(Ref ref) {
    return backupService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackupService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackupService>(value),
    );
  }
}

String _$backupServiceHash() => r'7a37a09a7208958a395fcb4d515925988544a25b';

/// The app's own backup folder (`<documents>/backups`).

@ProviderFor(defaultBackupDir)
final defaultBackupDirProvider = DefaultBackupDirProvider._();

/// The app's own backup folder (`<documents>/backups`).

final class DefaultBackupDirProvider
    extends
        $FunctionalProvider<
          Future<Directory> Function(),
          Future<Directory> Function(),
          Future<Directory> Function()
        >
    with $Provider<Future<Directory> Function()> {
  /// The app's own backup folder (`<documents>/backups`).
  DefaultBackupDirProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'defaultBackupDirProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$defaultBackupDirHash();

  @$internal
  @override
  $ProviderElement<Future<Directory> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<Directory> Function() create(Ref ref) {
    return defaultBackupDir(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<Directory> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<Directory> Function()>(value),
    );
  }
}

String _$defaultBackupDirHash() => r'ecdb6a269ce59468ee4f89a28ce5142658c2312e';

@ProviderFor(autoBackup)
final autoBackupProvider = AutoBackupProvider._();

final class AutoBackupProvider
    extends $FunctionalProvider<AutoBackup, AutoBackup, AutoBackup>
    with $Provider<AutoBackup> {
  AutoBackupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoBackupProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoBackupHash();

  @$internal
  @override
  $ProviderElement<AutoBackup> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AutoBackup create(Ref ref) {
    return autoBackup(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AutoBackup value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AutoBackup>(value),
    );
  }
}

String _$autoBackupHash() => r'69d2a6a0027d536e310daa241ad2495e66c95aab';

@ProviderFor(csvExport)
final csvExportProvider = CsvExportProvider._();

final class CsvExportProvider
    extends $FunctionalProvider<CsvExport, CsvExport, CsvExport>
    with $Provider<CsvExport> {
  CsvExportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'csvExportProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$csvExportHash();

  @$internal
  @override
  $ProviderElement<CsvExport> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CsvExport create(Ref ref) {
    return csvExport(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CsvExport value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CsvExport>(value),
    );
  }
}

String _$csvExportHash() => r'ed33a151f4fbd1adcac00c9d1e06108d214ca723';

/// The day of the last backup and the folder the user chose for the next one
/// (`null`: the app's own).

@ProviderFor(backupStatus)
final backupStatusProvider = BackupStatusProvider._();

/// The day of the last backup and the folder the user chose for the next one
/// (`null`: the app's own).

final class BackupStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<(LogicalDate?, String?)>,
          (LogicalDate?, String?),
          FutureOr<(LogicalDate?, String?)>
        >
    with
        $FutureModifier<(LogicalDate?, String?)>,
        $FutureProvider<(LogicalDate?, String?)> {
  /// The day of the last backup and the folder the user chose for the next one
  /// (`null`: the app's own).
  BackupStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupStatusHash();

  @$internal
  @override
  $FutureProviderElement<(LogicalDate?, String?)> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<(LogicalDate?, String?)> create(Ref ref) {
    return backupStatus(ref);
  }
}

String _$backupStatusHash() => r'4a27e4d775a72de572dae530e7b0984e2c822701';

/// Where the log files are (`<support>/logs`); tests override it.

@ProviderFor(logDirectory)
final logDirectoryProvider = LogDirectoryProvider._();

/// Where the log files are (`<support>/logs`); tests override it.

final class LogDirectoryProvider
    extends
        $FunctionalProvider<
          Future<Directory> Function(),
          Future<Directory> Function(),
          Future<Directory> Function()
        >
    with $Provider<Future<Directory> Function()> {
  /// Where the log files are (`<support>/logs`); tests override it.
  LogDirectoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logDirectoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logDirectoryHash();

  @$internal
  @override
  $ProviderElement<Future<Directory> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<Directory> Function() create(Ref ref) {
    return logDirectory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<Directory> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<Directory> Function()>(value),
    );
  }
}

String _$logDirectoryHash() => r'cd51f8beb7e5bebf3ecf4b807bd3616f04e3c00d';
