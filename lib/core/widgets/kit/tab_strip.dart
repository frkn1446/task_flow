import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/kit/tappable.dart';

/// The views of one page: text tabs on a line, the open one underlined with
/// the accent. They read as navigation, unlike the filter chips below them.
/// The row scrolls sideways when the labels do not fit.
class AppTabStrip extends StatelessWidget {
  const new({
    required this.labels,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.divider)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Tappable(
                onTap: () => onSelected(i),
                semanticLabel: labels[i],
                selected: i == selected,
                child: Container(
                  constraints: BoxConstraints(minHeight: tokens.space.minTouch),
                  padding: EdgeInsets.symmetric(horizontal: tokens.space.xs),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 2,
                        color: i == selected
                            ? colors.accentStrong
                            : colors.accentStrong.withValues(alpha: 0),
                      ),
                    ),
                  ),
                  child: Text(
                    labels[i],
                    style: i == selected
                        ? tokens.typography.meta.copyWith(
                            color: colors.text,
                            fontWeight: FontWeight.w700,
                          )
                        : tokens.typography.meta,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
