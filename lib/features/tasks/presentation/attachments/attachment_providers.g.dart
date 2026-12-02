// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attachment_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The folder holding `attachments/`: the app documents folder. Tests
/// override this with a temporary folder.

@ProviderFor(attachmentsRoot)
final attachmentsRootProvider = AttachmentsRootProvider._();

/// The folder holding `attachments/`: the app documents folder. Tests
/// override this with a temporary folder.

final class AttachmentsRootProvider
    extends
        $FunctionalProvider<
          Future<Directory> Function(),
          Future<Directory> Function(),
          Future<Directory> Function()
        >
    with $Provider<Future<Directory> Function()> {
  /// The folder holding `attachments/`: the app documents folder. Tests
  /// override this with a temporary folder.
  AttachmentsRootProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'attachmentsRootProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$attachmentsRootHash();

  @$internal
  @override
  $ProviderElement<Future<Directory> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<Directory> Function() create(Ref ref) {
    return attachmentsRoot(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<Directory> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<Directory> Function()>(value),
    );
  }
}

String _$attachmentsRootHash() => r'5afc0c2c46e559bd1975c3d88ea81bbe9728dd38';

@ProviderFor(attachmentStore)
final attachmentStoreProvider = AttachmentStoreProvider._();

final class AttachmentStoreProvider
    extends
        $FunctionalProvider<AttachmentStore, AttachmentStore, AttachmentStore>
    with $Provider<AttachmentStore> {
  AttachmentStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'attachmentStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$attachmentStoreHash();

  @$internal
  @override
  $ProviderElement<AttachmentStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AttachmentStore create(Ref ref) {
    return attachmentStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AttachmentStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AttachmentStore>(value),
    );
  }
}

String _$attachmentStoreHash() => r'5b31249306261333a0d44137e38b462983c2f1bc';

/// Camera, gallery and file chooser. Tests override it with a fake.

@ProviderFor(attachmentPicker)
final attachmentPickerProvider = AttachmentPickerProvider._();

/// Camera, gallery and file chooser. Tests override it with a fake.

final class AttachmentPickerProvider
    extends
        $FunctionalProvider<
          AttachmentPicker,
          AttachmentPicker,
          AttachmentPicker
        >
    with $Provider<AttachmentPicker> {
  /// Camera, gallery and file chooser. Tests override it with a fake.
  AttachmentPickerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'attachmentPickerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$attachmentPickerHash();

  @$internal
  @override
  $ProviderElement<AttachmentPicker> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AttachmentPicker create(Ref ref) {
    return attachmentPicker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AttachmentPicker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AttachmentPicker>(value),
    );
  }
}

String _$attachmentPickerHash() => r'784339aab95adf6bd80fd7ceb35075cae21aaa85';

@ProviderFor(imageShrinker)
final imageShrinkerProvider = ImageShrinkerProvider._();

final class ImageShrinkerProvider
    extends $FunctionalProvider<ImageShrinker, ImageShrinker, ImageShrinker>
    with $Provider<ImageShrinker> {
  ImageShrinkerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'imageShrinkerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$imageShrinkerHash();

  @$internal
  @override
  $ProviderElement<ImageShrinker> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ImageShrinker create(Ref ref) {
    return imageShrinker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImageShrinker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImageShrinker>(value),
    );
  }
}

String _$imageShrinkerHash() => r'ed4b95ea042eb7f095dde7ae72e13a63ec62dd5a';

/// Opens files and web addresses in other apps. Tests override it.

@ProviderFor(externalOpener)
final externalOpenerProvider = ExternalOpenerProvider._();

/// Opens files and web addresses in other apps. Tests override it.

final class ExternalOpenerProvider
    extends $FunctionalProvider<ExternalOpener, ExternalOpener, ExternalOpener>
    with $Provider<ExternalOpener> {
  /// Opens files and web addresses in other apps. Tests override it.
  ExternalOpenerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'externalOpenerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$externalOpenerHash();

  @$internal
  @override
  $ProviderElement<ExternalOpener> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ExternalOpener create(Ref ref) {
    return externalOpener(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExternalOpener value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExternalOpener>(value),
    );
  }
}

String _$externalOpenerHash() => r'e156c703a4f7cb7df0c4b98c8027e4dffe555ddb';

@ProviderFor(attachmentRepository)
final attachmentRepositoryProvider = AttachmentRepositoryProvider._();

final class AttachmentRepositoryProvider
    extends
        $FunctionalProvider<
          AttachmentRepository,
          AttachmentRepository,
          AttachmentRepository
        >
    with $Provider<AttachmentRepository> {
  AttachmentRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'attachmentRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$attachmentRepositoryHash();

  @$internal
  @override
  $ProviderElement<AttachmentRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AttachmentRepository create(Ref ref) {
    return attachmentRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AttachmentRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AttachmentRepository>(value),
    );
  }
}

String _$attachmentRepositoryHash() =>
    r'27b86a2242fe815722b1d580eaae9825c548fdc8';

/// The live attachments of one owner.

@ProviderFor(attachmentsOf)
final attachmentsOfProvider = AttachmentsOfFamily._();

/// The live attachments of one owner.

final class AttachmentsOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Attachment>>,
          List<Attachment>,
          Stream<List<Attachment>>
        >
    with $FutureModifier<List<Attachment>>, $StreamProvider<List<Attachment>> {
  /// The live attachments of one owner.
  AttachmentsOfProvider._({
    required AttachmentsOfFamily super.from,
    required (AttachmentOwnerType, String) super.argument,
  }) : super(
         retry: null,
         name: r'attachmentsOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$attachmentsOfHash();

  @override
  String toString() {
    return r'attachmentsOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<Attachment>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Attachment>> create(Ref ref) {
    final argument = this.argument as (AttachmentOwnerType, String);
    return attachmentsOf(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is AttachmentsOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$attachmentsOfHash() => r'786c90bad69fce475701c710e10bf50a82084d73';

/// The live attachments of one owner.

final class AttachmentsOfFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<Attachment>>,
          (AttachmentOwnerType, String)
        > {
  AttachmentsOfFamily._()
    : super(
        retry: null,
        name: r'attachmentsOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The live attachments of one owner.

  AttachmentsOfProvider call(AttachmentOwnerType type, String ownerId) =>
      AttachmentsOfProvider._(argument: (type, ownerId), from: this);

  @override
  String toString() => r'attachmentsOfProvider';
}

/// One live attachment (the viewer page).

@ProviderFor(attachmentById)
final attachmentByIdProvider = AttachmentByIdFamily._();

/// One live attachment (the viewer page).

final class AttachmentByIdProvider
    extends
        $FunctionalProvider<
          AsyncValue<Attachment?>,
          Attachment?,
          Stream<Attachment?>
        >
    with $FutureModifier<Attachment?>, $StreamProvider<Attachment?> {
  /// One live attachment (the viewer page).
  AttachmentByIdProvider._({
    required AttachmentByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'attachmentByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$attachmentByIdHash();

  @override
  String toString() {
    return r'attachmentByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Attachment?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Attachment?> create(Ref ref) {
    final argument = this.argument as String;
    return attachmentById(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AttachmentByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$attachmentByIdHash() => r'21ffc7c21423a08eeb787e0a17ec730f708c3bbc';

/// One live attachment (the viewer page).

final class AttachmentByIdFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Attachment?>, String> {
  AttachmentByIdFamily._()
    : super(
        retry: null,
        name: r'attachmentByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One live attachment (the viewer page).

  AttachmentByIdProvider call(String id) =>
      AttachmentByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'attachmentByIdProvider';
}

/// The file of [attachment] on disk, `null` when it is gone.

@ProviderFor(attachmentFile)
final attachmentFileProvider = AttachmentFileFamily._();

/// The file of [attachment] on disk, `null` when it is gone.

final class AttachmentFileProvider
    extends $FunctionalProvider<AsyncValue<File?>, File?, FutureOr<File?>>
    with $FutureModifier<File?>, $FutureProvider<File?> {
  /// The file of [attachment] on disk, `null` when it is gone.
  AttachmentFileProvider._({
    required AttachmentFileFamily super.from,
    required Attachment super.argument,
  }) : super(
         retry: null,
         name: r'attachmentFileProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$attachmentFileHash();

  @override
  String toString() {
    return r'attachmentFileProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<File?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<File?> create(Ref ref) {
    final argument = this.argument as Attachment;
    return attachmentFile(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AttachmentFileProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$attachmentFileHash() => r'f45cb3165b74d97e7052ca19af4bfa1d42c10cf9';

/// The file of [attachment] on disk, `null` when it is gone.

final class AttachmentFileFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<File?>, Attachment> {
  AttachmentFileFamily._()
    : super(
        retry: null,
        name: r'attachmentFileProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The file of [attachment] on disk, `null` when it is gone.

  AttachmentFileProvider call(Attachment attachment) =>
      AttachmentFileProvider._(argument: attachment, from: this);

  @override
  String toString() => r'attachmentFileProvider';
}
