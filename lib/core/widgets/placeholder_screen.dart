import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Empty screen shown for destinations that are built in later ROADMAP
/// steps: a title and a quiet "coming soon" line.
class PlaceholderScreen extends StatelessWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.space.pageGutter,
          tokens.space.xl,
          tokens.space.pageGutter,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: tokens.typography.display),
            SizedBox(height: tokens.space.xs),
            Text(
              AppLocalizations.of(context).placeholderComingSoon,
              style: tokens.typography.meta,
            ),
          ],
        ),
      ),
    );
  }
}
