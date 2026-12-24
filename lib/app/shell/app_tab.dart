import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The four main tabs, in navigation order (DESIGN §2.1, DNT-34 F1).
enum AppTab {
  today('/today', AppIcons.today, showsAddButton: true),
  routines('/routines', AppIcons.restore, showsAddButton: true),
  projects('/projects', AppIcons.projects, showsAddButton: true),
  more('/more', AppIcons.more);

  new(this.path, this.icon, {this.showsAddButton = false});

  /// Location of the tab's root route.
  final String path;

  /// Glyph from the embedded line icon set.
  final AppIconData icon;

  /// The floating "+" is on every tab but Diğer.
  final bool showsAddButton;

  String label(AppLocalizations l10n) => switch (this) {
    today => l10n.tabToday,
    routines => l10n.tabRoutines,
    projects => l10n.tabProjects,
    more => l10n.tabMore,
  };
}
