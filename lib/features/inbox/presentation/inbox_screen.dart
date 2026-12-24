import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/inbox/presentation/inbox_view.dart';
import 'package:task_flow/features/jobs/domain/job_draft.dart';
import 'package:task_flow/features/jobs/presentation/job_add_sheet.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the Gelen kutusu page.
const inboxLocation = '/inbox';

/// Gelen kutusu: the jobs without a project, opened from the top of
/// Projeler. "+" adds one for later.
class InboxScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.tokens.colors.background,
      floatingActionButton: AddFab(
        onPressed: () => showJobAddSheet(context, when: JobWhen.later),
        label: l10n.addButtonLabel,
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(l10n.inboxTitle, onBack: context.closeScreen),
            const Expanded(child: InboxView()),
          ],
        ),
      ),
    );
  }
}
