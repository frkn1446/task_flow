import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/shell/app_tab.dart';
import 'package:task_flow/core/platform/device_class.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/app_bottom_sheet.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Navigation shell (DESIGN §2): bottom navigation bar on phones, a
/// NavigationRail from 600 dp on (tablet and desktop), and the floating "+"
/// on the tabs that offer quick add (it opens a placeholder sheet for now).
///
/// Uses stock navigation widgets, restyled through the theme, until the
/// component kit provides the themed tab bar (ROADMAP 0.4.3).
class AppShell extends StatelessWidget {
  const new({required this.navigationShell, this.onAdd, super.key});

  final StatefulNavigationShell navigationShell;

  /// Called when the floating "+" is pressed.
  final VoidCallback? onAdd;

  void _select(int index) {
    // Tapping the active tab again returns to its root.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  /// Stand-in until the real quick-add sheet exists (ROADMAP 1.4).
  Future<void> _showQuickAddPlaceholder(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return showAppBottomSheet<void>(
      context,
      title: l10n.quickAddTitle,
      builder: (context) =>
          Text(l10n.quickAddComingSoon, style: context.tokens.typography.meta),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final tab = AppTab.values[navigationShell.currentIndex];
    final wide = MediaQuery.sizeOf(context).width >= tabletShortestSideDp;

    final addButton = tab.showsAddButton
        ? FloatingActionButton(
            onPressed:
                onAdd ?? () => unawaited(_showQuickAddPlaceholder(context)),
            tooltip: l10n.addButtonLabel,
            backgroundColor: tokens.colors.fab,
            foregroundColor: tokens.colors.onFab,
            elevation: 0,
            focusElevation: 0,
            hoverElevation: 0,
            highlightElevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radii.fab),
            ),
            child: const Icon(Icons.add),
          )
        : null;

    if (wide) {
      return Scaffold(
        floatingActionButton: addButton,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              backgroundColor: tokens.colors.background,
              destinations: [
                for (final t in AppTab.values)
                  NavigationRailDestination(
                    icon: Icon(t.icon),
                    label: Text(t.label(l10n)),
                  ),
              ],
            ),
            VerticalDivider(width: tokens.borders.hairline),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }
    return Scaffold(
      floatingActionButton: addButton,
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _select,
        backgroundColor: tokens.colors.background,
        indicatorColor: tokens.colors.surfaceMuted,
        elevation: 0,
        destinations: [
          for (final t in AppTab.values)
            NavigationDestination(icon: Icon(t.icon), label: t.label(l10n)),
        ],
      ),
    );
  }
}
