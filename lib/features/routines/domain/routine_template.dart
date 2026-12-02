import 'package:freezed_annotation/freezed_annotation.dart';

part 'routine_template.freezed.dart';

/// What a template describes (`templates.kind`).
enum TemplateKind {
  routine('routine'),
  project('project');

  new(this.storageName);

  final String storageName;

  static TemplateKind fromStorage(String value) => values.firstWhere(
    (kind) => kind.storageName == value,
    orElse: () => throw FormatException('Unknown template kind "$value"'),
  );
}

/// A saved structure to start a routine or project from (ROADMAP 1.5.9).
/// [payload] is the structure as a JSON map.
@freezed
abstract class Template with _$Template {
  const factory({
    required String id,
    required String name,
    required TemplateKind kind,
    required Map<String, Object?> payload,

    /// Built into the app (not a database row, cannot be deleted).
    @Default(false) bool builtin,
  }) = _Template;
}
