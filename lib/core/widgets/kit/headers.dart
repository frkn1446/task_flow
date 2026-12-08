import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/format/turkish_case.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/theme/tokens/token_typography.dart';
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
          top: tokens.space.sectionGap,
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
    this.onLongPress,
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

  /// Basılı tut: the edit mode of the project (DECISIONS D6).
  final VoidCallback? onLongPress;

  /// Quiet text at the right end of a header row: up to [maxWidth] wide, it
  /// wraps to a second line and then cuts instead of overflowing.
  static Widget _quiet(String text, double maxWidth, TokenTypography type) =>
      ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Text(
          text,
          style: type.caption,
          textAlign: TextAlign.end,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      );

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
        body = LayoutBuilder(
          builder: (context, box) => Row(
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
              Expanded(
                child: Text(
                  name,
                  style: type.bodyStrong,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (progress != null) ...[
                SizedBox(
                  width: 36,
                  child: AppProgressBar(value: progress!, color: projectColor),
                ),
                SizedBox(width: tokens.space.xs),
              ],
              if (meta != null) _quiet(meta!, box.maxWidth * 0.5, type),
            ],
          ),
        );
      case HeaderLayout.collapsible:
        body = LayoutBuilder(
          builder: (context, box) => Row(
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
              Expanded(
                child: Text(
                  name,
                  style: type.heading,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (tags.isNotEmpty)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: tokens.space.xxs + 2,
                    runSpacing: tokens.space.xxs,
                    children: [
                      for (final tag in tags)
                        AppChip(tag.label, tonalIndex: tag.tonalIndex),
                    ],
                  ),
                ),
              if (tags.isEmpty && meta != null)
                _quiet(meta!, box.maxWidth * 0.5, type),
            ],
          ),
        );
      case HeaderLayout.compact:
        // The name takes at most half of the row; the quiet meta gets all the
        // rest (it used to be cut at half of it with free space beside it).
        body = LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth * 0.5),
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.caption.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (meta != null) ...[
                SizedBox(width: tokens.space.xs),
                Expanded(
                  child: Text(
                    meta!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.caption,
                  ),
                ),
              ] else
                const Spacer(),
              if (trailing != null) ...[
                SizedBox(width: tokens.space.xs),
                Text(trailing!, style: type.caption),
              ],
            ],
          ),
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
                AppProgressBar(value: progress!, color: tone.solid),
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
    if (onTap == null && onLongPress == null) return padded;
    return Tappable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: name,
      minSize: 1,
      child: padded,
    );
  }
}

/// The full-width track with the filled part from the start edge.
class AppProgressBar extends StatelessWidget {
  const new({required this.value, required this.color, super.key});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 6,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: tokens.colors.budgetFree),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: value.clamp(0, 1).toDouble(),
                heightFactor: 1,
                child: ColoredBox(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
