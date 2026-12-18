import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../theme/tokens.dart';
import '../../widgets/buttons.dart';
import '../../widgets/choices.dart';
import '../../widgets/fields.dart';

/// What the person entered.
typedef ParkedInput = ({Topic topic, String words});

/// Topic tiles, a few optional words, and the park button. Used in
/// onboarding (block 9) and Quick add (block 11).
class ParkForm extends StatefulWidget {
  const ParkForm({
    super.key,
    required this.buttonLabel,
    required this.onSubmit,
    this.initialTopic,
    this.initialWords = '',
  });

  /// For example "Park it till 6pm".
  final String buttonLabel;
  final Future<void> Function(ParkedInput input) onSubmit;
  final Topic? initialTopic;
  final String initialWords;

  @override
  State<ParkForm> createState() => _ParkFormState();
}

class _ParkFormState extends State<ParkForm> {
  late Topic? _topic = widget.initialTopic;
  late final _words = TextEditingController(text: widget.initialWords);
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final words = _words.text.trim();
    if (_topic == null && words.isEmpty) {
      // Said in words beside the field, not by colour alone (WCAG 3.3.1).
      setState(() => _error = 'Pick a topic or add a few words');
      return;
    }
    setState(() => _busy = true);
    try {
      // Words with no topic count as "Something else".
      await widget.onSubmit((topic: _topic ?? Topic.other, words: words));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TopicGrid<Topic>(
          label: 'Topic',
          choices: [for (final t in Topic.values) Choice(t, t.label)],
          value: _topic,
          onChanged: (t) => setState(() {
            _topic = t;
            _error = null;
          }),
        ),
        const SizedBox(height: AtodeSpace.lg),
        LabeledTextField(
          label: 'A few words (optional)',
          hint: 'Just enough to remember it by',
          controller: _words,
          maxLength: 140,
          errorText: _error,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
        ),
        const SizedBox(height: AtodeSpace.lg),
        PrimaryButton(
          label: widget.buttonLabel,
          onPressed: _busy ? null : _submit,
        ),
      ],
    );
  }
}
