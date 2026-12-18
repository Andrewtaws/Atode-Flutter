import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/atode_store.dart';
import '../../data/models.dart';
import '../../router.dart';
import '../../services/reminders.dart';
import '../../theme/tokens.dart';
import '../../widgets/atode_screen.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/choices.dart';
import '../../widgets/fields.dart';
import '../../widgets/illustration.dart';

enum _Preset { sixPm, eightPm, other }

/// 3. When should you collect your worries? (Figma 160:2036)
class WorryTimeScreen extends StatefulWidget {
  const WorryTimeScreen({super.key});

  @override
  State<WorryTimeScreen> createState() => _WorryTimeScreenState();
}

class _WorryTimeScreenState extends State<WorryTimeScreen> {
  late _Preset _preset;
  late WorryTime _other;
  late bool _reminder;

  @override
  void initState() {
    super.initState();
    final store = AtodeScope.read(context);
    final saved = store.worryTime;
    _preset = switch (saved) {
      WorryTime.sixPm => _Preset.sixPm,
      WorryTime.eightPm => _Preset.eightPm,
      _ => _Preset.other,
    };
    _other = _preset == _Preset.other ? saved : const WorryTime(19, 0);
    _reminder = store.reminderOn;
  }

  WorryTime get _time => switch (_preset) {
    _Preset.sixPm => WorryTime.sixPm,
    _Preset.eightPm => WorryTime.eightPm,
    _Preset.other => _other,
  };

  /// The time picker opens only when asked, never just because an option
  /// was chosen (WCAG 3.2.2). It starts in typing mode, which works well
  /// with screen readers and switches; the clock face is one tap away.
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _other.hour, minute: _other.minute),
      initialEntryMode: TimePickerEntryMode.input,
      helpText: 'Your worry time',
      confirmText: 'Use this time',
    );
    if (picked != null && mounted) {
      setState(() => _other = WorryTime(picked.hour, picked.minute));
    }
  }

  Future<void> _continue() async {
    final store = AtodeScope.read(context);
    await store.setWorryTime(_time);
    await store.setReminder(_reminder);
    // Ask for notifications now, when the person has just said yes to a
    // reminder, never at start.
    if (_reminder && mounted) await ReminderScope.read(context).askPermission();
    if (mounted) await context.push(Routes.firstWorry);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final label = _time.label;
    return AtodeScreen(
      title: 'When should you collect your worries?',
      aboveTitle: const [
        StepLabel(step: 1, of: 2),
        SizedBox(height: AtodeSpace.sm),
      ],
      bottom: [PrimaryButton(label: 'Use $label', onPressed: _continue)],
      children: [
        Text(
          'Pick a time most days. Not too close to bed.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: AtodeSpace.md),
        const Illustration('onb-clock.png', height: 160),
        const SizedBox(height: AtodeSpace.lg),
        ChoiceGroup<_Preset>(
          label: 'Worry time',
          choices: const [
            Choice(_Preset.sixPm, 'Early evening · 6pm'),
            Choice(_Preset.eightPm, 'After dinner · 8pm'),
            Choice(_Preset.other, 'Pick another time'),
          ],
          value: _preset,
          onChanged: (value) => setState(() => _preset = value),
        ),
        if (_preset == _Preset.other) ...[
          const SizedBox(height: AtodeSpace.md),
          _OtherTime(time: _other, onChange: _pickTime),
        ],
        const SizedBox(height: AtodeSpace.md),
        const Divider(),
        SwitchRow(
          title: 'Remind me at $label',
          subtitle: 'The reminder never shows your worries.',
          value: _reminder,
          onChanged: (on) => setState(() => _reminder = on),
        ),
      ],
    );
  }
}

/// "Your time: 7pm" with a button to change it.
class _OtherTime extends StatelessWidget {
  const _OtherTime({required this.time, required this.onChange});

  final WorryTime time;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AtodeCard(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AtodeSpace.md,
        runSpacing: AtodeSpace.sm,
        children: [
          Text.rich(
            TextSpan(
              text: 'Your time: ',
              style: textTheme.bodyLarge,
              children: [
                TextSpan(
                  text: time.label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: onChange,
            child: Text(
              'Change time',
              semanticsLabel: 'Change time, now ${time.label}',
            ),
          ),
        ],
      ),
    );
  }
}
