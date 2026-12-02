import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Asks for a new length of the current step in minutes (decimals allowed);
/// resolves to seconds, or `null` when dismissed.
Future<int?> showRunDurationSheet(BuildContext context, {int? currentSec}) =>
    showAppBottomSheet<int>(
      context,
      title: AppLocalizations.of(context).runDurationTitle,
      builder: (_) => _DurationForm(currentSec: currentSec),
    );

class _DurationForm extends StatefulWidget {
  const new({this.currentSec});

  final int? currentSec;

  @override
  State<_DurationForm> createState() => _DurationFormState();
}

class _DurationFormState extends State<_DurationForm> {
  late final _minutes = TextEditingController(
    text: widget.currentSec == null ? '' : _text(widget.currentSec! / 60),
  );
  bool _error = false;

  @override
  void dispose() {
    _minutes.dispose();
    super.dispose();
  }

  static String _text(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';

  void _save() {
    final value = double.tryParse(_minutes.text.trim().replaceAll(',', '.'));
    if (value == null || value <= 0) {
      setState(() => _error = true);
      return;
    }
    Navigator.of(context).pop((value * 60).round());
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTextField(
          controller: _minutes,
          label: l10n.runDurationLabel,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: _error ? l10n.runDurationInvalid : null,
          onSubmitted: (_) => _save(),
        ),
        SizedBox(height: tokens.space.lg),
        AppButton(label: l10n.runDurationSave, expand: true, onPressed: _save),
      ],
    );
  }
}

/// A one-off step: its name and an optional length in seconds.
typedef OneOffStep = ({String title, int? durationSec});

/// Asks for a step to add to this run only; `null` when dismissed.
Future<OneOffStep?> showRunExtraSheet(BuildContext context) =>
    showAppBottomSheet<OneOffStep>(
      context,
      title: AppLocalizations.of(context).runExtraTitle,
      builder: (_) => const _ExtraForm(),
    );

class _ExtraForm extends StatefulWidget {
  const new();

  @override
  State<_ExtraForm> createState() => _ExtraFormState();
}

class _ExtraFormState extends State<_ExtraForm> {
  final _title = TextEditingController();
  final _minutes = TextEditingController();
  bool _error = false;

  @override
  void dispose() {
    _title.dispose();
    _minutes.dispose();
    super.dispose();
  }

  void _add() {
    final minutesText = _minutes.text.trim().replaceAll(',', '.');
    final minutes = minutesText.isEmpty ? null : double.tryParse(minutesText);
    final badMinutes =
        minutesText.isNotEmpty && (minutes == null || minutes <= 0);
    if (_title.text.trim().isEmpty || badMinutes) {
      setState(() => _error = true);
      return;
    }
    Navigator.of(context).pop((
      title: _title.text.trim(),
      durationSec: minutes == null ? null : (minutes * 60).round(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTextField(
          controller: _title,
          label: l10n.runExtraNameLabel,
          autofocus: true,
          errorText: _error && _title.text.trim().isEmpty
              ? l10n.routineNameRequired
              : null,
        ),
        SizedBox(height: tokens.space.sm),
        AppTextField(
          controller: _minutes,
          label: l10n.runDurationLabel,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: _error && _title.text.trim().isNotEmpty
              ? l10n.runDurationInvalid
              : null,
          onSubmitted: (_) => _add(),
        ),
        SizedBox(height: tokens.space.lg),
        AppButton(label: l10n.runExtraAdd, expand: true, onPressed: _add),
      ],
    );
  }
}
