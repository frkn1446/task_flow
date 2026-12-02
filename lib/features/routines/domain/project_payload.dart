/// One task of a project template payload.
final class TaskPayload {
  const new({required this.title, this.estimateMin, this.priority, this.notes});

  factory fromJson(Map<String, Object?> json) => TaskPayload(
    title: json['title']! as String,
    estimateMin: json['estimateMin'] as int?,
    priority: json['priority'] as int?,
    notes: json['notes'] as String?,
  );

  final String title;
  final int? estimateMin;
  final int? priority;
  final String? notes;

  Map<String, Object?> toJson() => {
    'title': title,
    if (estimateMin != null) 'estimateMin': estimateMin,
    if (priority != null) 'priority': priority,
    if (notes != null) 'notes': notes,
  };
}

/// A project as a template payload (DATA_MODEL §4 `templates`): its type and
/// its open tasks in order. Dates, progress and attachments are not kept.
final class ProjectPayload {
  const new({
    required this.name,
    required this.type,
    this.poolPick,
    this.tasks = const [],
  });

  /// Reads a stored payload; throws [FormatException] when it is not one.
  factory fromJson(Map<String, Object?> json) {
    try {
      return ProjectPayload(
        name: json['name']! as String,
        type: json['type']! as String,
        poolPick: json['poolPick'] as String?,
        tasks: [
          for (final t in (json['tasks'] as List?) ?? const [])
            TaskPayload.fromJson((t as Map).cast<String, Object?>()),
        ],
      );
    } on Object catch (error) {
      throw FormatException('Invalid project template: $error', json);
    }
  }

  final String name;

  /// Storage name of the project type.
  final String type;
  final String? poolPick;
  final List<TaskPayload> tasks;

  Map<String, Object?> toJson() => {
    'name': name,
    'type': type,
    if (poolPick != null) 'poolPick': poolPick,
    'tasks': [for (final t in tasks) t.toJson()],
  };
}
