import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/format/turkish_case.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/widgets/icons/app_icon.dart';
import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/core/widgets/kit/app_chip.dart';
import 'package:task_flow/core/widgets/kit/tappable.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// A section title inside a screen ("Sabah", "Rutinler", "PROJELER"): upper
/// case label (Sade), heading (Belge, Pastel), compact bold line with a
/// count (Gece) or quiet label (Akış).
class SectionHeader extends StatelessWidget {
  const new(this.label, {this.count, this.trailing, super.key});

  final String label;

  /// Quiet count next to the label (`2 / 3`).
  final String? count;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final type = tokens.typography;
    final layout = tokens.structure.sectionLayout;
    final text = switch (layout) {
      SectionLayout.uppercase => Text(upperTr(label), style: type.label),
      SectionLayout.heading => Text(label, style: type.heading),
      SectionLayout.compact => Text(
        label,
        style: type.caption.copyWith(
          color: tokens.colors.text,
          fontWeight: FontWeight.w600,
        ),
      ),
      SectionLayout.muted => Text(label, style: type.caption),
    };
    return Semantics(
      header: true,
      child: Padding(
        padding: EdgeInsets.only(
          top: tokens.space.xs,
          bottom: layout == SectionLayout.uppercase
              ? tokens.space.xxs
              : tokens.space.xs,
        ),
        child: Row(
          children: [
            text,
            if (count != null) ...[
              SizedBox(width: tokens.space.xs),
              Text(count!, style: type.caption),
            ],
            const Spacer(),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// A tag shown on a project header.
class ProjectTag {
  const new(this.label, this.tonalIndex);

  final String label;
  final int tonalIndex;
}

/// The title line of a project group. Sade and Akış: colour dot, name, meta;
/// Belge: collapsible heading with tags; Gece: compact bold name with quiet
/// meta; Pastel: a card with an icon tile, subtitle and progress bar.
class ProjectHeader extends StatelessWidget {
  const new({
    required this.name,
    this.colorIndex = 0,
    this.meta,
    this.trailing,
    this.tags = const [],
    this.progress,
    this.collapsed = false,
    this.onTap,
    super.key,
  });

  final String name;

  /// Index into the theme's project palette.
  final int colorIndex;

  /// Quiet line (`Bugün 3 / 10 sayfa · 12 gün`).
  final String? meta;

  /// Right-aligned quiet text (Gece).
  final String? trailing;

  /// Soft tags (Belge).
  final List<ProjectTag> tags;

  /// 0–1: progress bar (Pastel).
  final double? progress;

  /// Shows the closed chevron (Belge).
  final bool collapsed;

  /// Open/close or open the project.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final type = tokens.typography;
    final colors = tokens.colors;
    final palette = tokens.projectPalette;
    final projectColor = palette[colorIndex % palette.length];
    final l10n = AppLocalizations.of(context);

    final Widget body;
    switch (tokens.structure.headerLayout) {
      case HeaderLayout.dot:
        body = Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: projectColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            SizedBox(width: tokens.space.xs),
            Expanded(child: Text(name, style: type.bodyStrong)),
            if (meta != null) Text(meta!, style: type.caption),
          ],
        );
      case HeaderLayout.collapsible:
        body = Row(
          children: [
            AppIcon(
              collapsed ? AppIcons.chevronRight : AppIcons.chevronDown,
              size: 14,
              color: colors.textSecondary,
              semanticLabel: collapsed
                  ? l10n.projectExpand
                  : l10n.projectCollapse,
            ),
            SizedBox(width: tokens.space.xs),
            Expanded(child: Text(name, style: type.heading)),
            for (final tag in tags) ...[
              SizedBox(width: tokens.space.xxs + 2),
              AppChip(tag.label, tonalIndex: tag.tonalIndex),
            ],
            if (tags.isEmpty && meta != null) Text(meta!, style: type.caption),
          ],
        );
      case HeaderLayout.compact:
        body = Row(
          children: [
            Text(
              name,
              style: type.caption.copyWith(
                color: colors.text,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (meta != null) ...[
              SizedBox(width: tokens.space.xs),
              Text(meta!, style: type.caption),
            ],
            const Spacer(),
            if (trailing != null) Text(trailing!, style: type.caption),
          ],
        );
      case HeaderLayout.card:
        final tone = colors.tonals[colorIndex % colors.tonals.length];
        body = Container(
          padding: EdgeInsets.all(tokens.space.sm + 2),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(tokens.radii.card - 2),
            boxShadow: tokens.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tone.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: AppIcon(
                      AppIcons.projects,
                      size: 18,
                      color: tone.solid,
                    ),
                  ),
                  SizedBox(width: tokens.space.sm - 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: type.heading.copyWith(fontSize: 15)),
                        if (meta != null) Text(meta!, style: type.caption),
                      ],
                    ),
                  ),
                ],
              ),
              if (progress != null) ...[
                SizedBox(height: tokens.space.sm - 2),
                _ProgressBar(value: progress!, color: tone.solid),
              ],
            ],
          ),
        );
    }

    final padded = switch (tokens.structure.headerLayout) {
      HeaderLayout.card => Padding(
        padding: EdgeInsets.only(bottom: tokens.space.xs),
        child: body,
      ),
      _ => Padding(
        padding: EdgeInsets.only(
          top: tokens.space.xs,
          bottom: tokens.space.xxs,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: tokens.space.minTouch - 12),
          child: Align(alignment: Alignment.centerLeft, child: body),
        ),
      ),
    };
    if (onTap == null) return padded;
    return Tappable(
      onTap: onTap,
      semanticLabel: name,
      minSize: 1,
      child: padded,
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const new({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 6,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: tokens.colors.budgetFree)),
            FractionallySizedBox(
              widthFactor: value.clamp(0, 1).toDouble(),
              child: ColoredBox(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
