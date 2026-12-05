import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_colors.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/widgets/icons/app_icon.dart';
import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/core/widgets/kit/tappable.dart';

/// One destination of the tab bar or rail.
class AppTabItem {
  const new({required this.icon, required this.label});

  final AppIconData icon;
  final String label;
}

/// The bottom tab bar. Shape follows the theme: a flat bar with a hairline
/// (Sade, Belge, Gece), a floating rounded card (Akış) or a bar with rounded
/// top corners and a pill behind the active icon (Pastel).
class AppTabBar extends StatelessWidget {
  const new({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<AppTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final layout = tokens.structure.tabLayout;
    final row = Row(
      children: [
        for (var i = 0; i < items.length; i++)
          Expanded(
            child: _TabButton(
              item: items[i],
              selected: i == selectedIndex,
              onTap: () => onSelected(i),
            ),
          ),
      ],
    );
    final height = tokens.structure.tabBarHeight;
    // The bar has a fixed height: its labels grow with the text size only
    // up to 1.3 (the usual rule for bottom navigation, ROADMAP 4.7.2).
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: _bar(tokens, colors, layout, height, row),
    );
  }

  Widget _bar(
    ThemeTokens tokens,
    TokenColors colors,
    TabLayout layout,
    double height,
    Widget row,
  ) {
    switch (layout) {
      case TabLayout.flat:
        return DecoratedBox(
          decoration: BoxDecoration(
            color: colors.barBackground,
            border: colors.barBorder == null
                ? null
                : Border(top: BorderSide(color: colors.barBorder!)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(height: height, child: row),
          ),
        );
      case TabLayout.floating:
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.all(tokens.space.sm),
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: colors.barBackground,
                borderRadius: BorderRadius.circular(22),
                boxShadow: tokens.tabBarShadow,
              ),
              child: row,
            ),
          ),
        );
      case TabLayout.roundedTop:
        return Container(
          decoration: BoxDecoration(
            color: colors.barBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            boxShadow: tokens.tabBarShadow,
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(height: height, child: row),
          ),
        );
    }
  }
}

class _TabButton extends StatelessWidget {
  const new({required this.item, required this.selected, required this.onTap});

  final AppTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final color = selected ? colors.tabActive : colors.tabInactive;
    final pill = tokens.structure.tabLayout == TabLayout.roundedTop;
    final bold = selected && (tokens.structure.tabLabelBold || pill);
    final icon = AppIcon(item.icon, size: 22, color: color);
    return Tappable(
      onTap: onTap,
      semanticLabel: item.label,
      selected: selected,
      minSize: 44,
      child: Padding(
        padding: EdgeInsets.only(top: tokens.space.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (pill)
              Container(
                width: 44,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? colors.tabIndicator : null,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: icon,
              )
            else
              icon,
            SizedBox(height: tokens.space.xxs),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.caption.copyWith(
                fontSize: 10,
                color: color,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The side rail used from 600 dp (tablet and desktop): the same items as
/// the tab bar, stacked, with the theme's active colour.
class AppNavRail extends StatelessWidget {
  const new({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<AppTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.barBackground,
        border: Border(
          right: BorderSide(color: colors.barBorder ?? colors.divider),
        ),
      ),
      child: SafeArea(
        child: SizedBox(
          width: 80,
          child: Column(
            children: [
              SizedBox(height: tokens.space.sm),
              for (var i = 0; i < items.length; i++)
                _RailButton(
                  item: items[i],
                  selected: i == selectedIndex,
                  onTap: () => onSelected(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const new({required this.item, required this.selected, required this.onTap});

  final AppTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final color = selected ? colors.tabActive : colors.tabInactive;
    return Tappable(
      onTap: onTap,
      semanticLabel: item.label,
      selected: selected,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.space.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? (colors.tabIndicator ?? colors.surfaceMuted)
                    : null,
                borderRadius: BorderRadius.circular(14),
              ),
              child: AppIcon(item.icon, size: 22, color: color),
            ),
            SizedBox(height: tokens.space.xxs),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.caption.copyWith(
                fontSize: 10,
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
