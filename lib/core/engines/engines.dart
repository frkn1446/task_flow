/// Pure Dart calculation engines (docs/ENGINES.md).
///
/// Rules: no `package:flutter`, `package:drift`, `dart:io` or `dart:ui`
/// imports; time comes from an injected `Clock`; 100% line coverage
/// (enforced by tool/check.ps1). One sub-folder per engine, e.g.
/// `day_boundary/`, `recurrence/`, `project_flow/`.
library;
