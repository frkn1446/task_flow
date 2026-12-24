import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/today/presentation/timeline_view.dart';
import 'package:task_flow/features/today/presentation/today_screen.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the timeline of today.
const timelineLocation = '/timeline';

/// The day in time order, opened from the menu of Bugün (DNT-34 F2).
class TimelineScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.tokens.colors.background,
    body: SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            AppLocalizations.of(context).todayViewTimeline,
            onBack: context.closeScreen,
          ),
          Expanded(child: TimelineView(deviceBit: deviceVisibleBit(context))),
        ],
      ),
    ),
  );
}
