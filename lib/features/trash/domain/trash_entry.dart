/// What a trash row is.
enum TrashKind { project, task, routine, attachment, checklistItem }

/// One thing in the trash (ROADMAP 1.9.1). A project or routine stands for
/// everything that went with it.
class TrashEntry {
  const new({
    required this.kind,
    required this.id,
    required this.title,
    required this.deletedAt,
    this.subtitle,
  });

  final TrashKind kind;
  final String id;
  final String title;

  /// Where it was: the project of a task, the task of an attachment.
  final String? subtitle;

  /// When it was thrown away.
  final DateTime deletedAt;
}
