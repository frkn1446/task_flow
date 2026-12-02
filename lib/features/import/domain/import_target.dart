/// Where the tasks of a pasted plan go (ROADMAP 1.4.4).
sealed class ImportTarget {
  const new();
}

/// Each `#` heading becomes a new project; tasks before the first heading
/// go to the Inbox.
final class ImportByHeadings extends ImportTarget {
  const new();
}

/// Every task goes to the Inbox; headings are not used.
final class ImportToInbox extends ImportTarget {
  const new();
}

/// Every task goes to the existing project (or pool) [projectId]; headings
/// are not used.
final class ImportToProject extends ImportTarget {
  const new(this.projectId);

  final String projectId;
}

/// What an import created.
class ImportSummary {
  const new({required this.projects, required this.tasks, required this.steps});

  final int projects;
  final int tasks;
  final int steps;
}
