import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/atode_store.dart';
import '../../data/models.dart';
import '../../router.dart';
import '../../theme/tokens.dart';
import '../../widgets/atode_screen.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/choices.dart';
import '../../widgets/fields.dart';

/// Short topic names for the chip (Figma 156:1955).
String topicChip(Topic topic) => switch (topic) {
  Topic.work => 'Work',
  Topic.money => 'Money',
  Topic.someone => 'Someone',
  Topic.health => 'Health',
  Topic.other => 'Other',
};

/// The worry being reviewed: its topic and words.
class WorryHeader extends StatelessWidget {
  const WorryHeader({super.key, required this.worry});

  final Worry worry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AtodeSpace.md,
            vertical: AtodeSpace.xs,
          ),
          decoration: BoxDecoration(
            color: AtodeColors.lilac200,
            borderRadius: BorderRadius.circular(AtodeRadius.pill),
          ),
          child: Text(
            topicChip(worry.topic),
            semanticsLabel: 'Topic: ${worry.topic.label}',
            style: textTheme.labelMedium,
          ),
        ),
        const SizedBox(height: AtodeSpace.md),
        Text(
          worry.words.isEmpty ? 'No words added.' : worry.words,
          style: textTheme.headlineSmall,
        ),
      ],
    );
  }
}

/// Shown when the worry can't be found, or was already reviewed: for
/// example after Back from the "updated" screen.
class _Gone extends StatelessWidget {
  const _Gone({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return AtodeScreen(
      title: title,
      showBack: true,
      children: [
        Text(
          'This worry has already been reviewed.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: AtodeSpace.lg),
        PrimaryButton(
          label: 'See all worries',
          onPressed: () => context.go(Routes.review),
        ),
      ],
    );
  }
}

/// "I'll look at these tomorrow": back Home, nothing more today.
Future<void> _later(BuildContext context) async {
  await AtodeScope.read(context).notToday();
  if (context.mounted) context.go(Routes.home);
}

class _LaterLink extends StatelessWidget {
  const _LaterLink();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: LinkButton(
      label: 'I’ll look at these tomorrow',
      arrow: true,
      onPressed: () => _later(context),
    ),
  );
}

/// Review step 1 of 2: Does this still affect you? (Figma 150:1653)
class ReviewStillAffectsScreen extends StatelessWidget {
  const ReviewStillAffectsScreen({super.key, this.ticket});

  final int? ticket;

  static const _title = 'Does this still affect you?';

  @override
  Widget build(BuildContext context) {
    final store = AtodeScope.of(context);
    final worry = ticket == null ? null : store.byTicket(ticket!);
    if (worry == null || !worry.isParked) return const _Gone(title: _title);
    return AtodeScreen(
      title: _title,
      showBack: true,
      aboveTitle: [
        const StepLabel(step: 1, of: 2),
        const SizedBox(height: AtodeSpace.lg),
        WorryHeader(worry: worry),
      ],
      children: [
        PillButton(
          label: 'No',
          expand: true,
          onPressed: () {
            // Move on first, so this screen never shows the worry as gone.
            context.pushReplacement(Routes.reviewDoneWith(Outcome.faded.name));
            unawaited(store.review(worry.ticket, Outcome.faded));
          },
        ),
        const SizedBox(height: AtodeSpace.sm),
        PillButton(
          label: 'Yes',
          expand: true,
          onPressed: () => context.push(Routes.reviewAct(worry.ticket)),
        ),
        const SizedBox(height: AtodeSpace.sm),
        PillButton(
          label: 'See all',
          expand: true,
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.review),
        ),
        const SizedBox(height: AtodeSpace.lg),
        const _LaterLink(),
      ],
    );
  }
}

/// What the person decides at step 2.
enum _Act { canAct, cantControl, again }

/// Review step 2 of 2: What can be done about this worry?
/// (Figma 150:1766 and 150:1859)
class ReviewWhatCanBeDoneScreen extends StatefulWidget {
  const ReviewWhatCanBeDoneScreen({super.key, this.ticket});

  final int? ticket;

  @override
  State<ReviewWhatCanBeDoneScreen> createState() =>
      _ReviewWhatCanBeDoneScreenState();
}

class _ReviewWhatCanBeDoneScreenState extends State<ReviewWhatCanBeDoneScreen> {
  static const _title = 'What can be done about this worry?';

  _Act? _act;
  String? _error;
  bool _busy = false;
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    final t = widget.ticket;
    _note.text = t == null
        ? ''
        : AtodeScope.read(context).byTicket(t)?.note ?? '';
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(Worry worry) async {
    final act = _act;
    if (act == null) {
      setState(() => _error = 'Pick the one that fits best');
      return;
    }
    setState(() => _busy = true);
    final store = AtodeScope.read(context);
    final note = _note.text;
    final result = switch (act) {
      _Act.canAct => Outcome.canAct.name,
      _Act.cantControl => Outcome.cantControl.name,
      _Act.again => 'again',
    };
    // Move on first, so this screen never shows the worry as gone. Both
    // review steps are replaced, so Back can't return to a finished review.
    final router = GoRouter.of(context);
    router.pop();
    unawaited(router.pushReplacement(Routes.reviewDoneWith(result)));
    await switch (act) {
      _Act.canAct => store.review(worry.ticket, Outcome.canAct, note: note),
      _Act.cantControl => store.review(
        worry.ticket,
        Outcome.cantControl,
        note: note,
      ),
      _Act.again => store.parkAgain(worry.ticket, note: note),
    };
  }

  @override
  Widget build(BuildContext context) {
    final store = AtodeScope.of(context);
    final t = widget.ticket;
    final worry = t == null ? null : store.byTicket(t);
    if (worry == null || !worry.isParked) return const _Gone(title: _title);
    final textTheme = Theme.of(context).textTheme;
    return AtodeScreen(
      title: _title,
      showBack: true,
      aboveTitle: [
        const StepLabel(step: 2, of: 2),
        const SizedBox(height: AtodeSpace.lg),
        WorryHeader(worry: worry),
      ],
      children: [
        Semantics(
          header: true,
          child: Text(
            'What can you do to help this thought?',
            style: textTheme.titleMedium,
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: AtodeSpace.sm),
          Semantics(
            liveRegion: true,
            child: Text(
              _error!,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        const SizedBox(height: AtodeSpace.md),
        ChoiceGroup<_Act>(
          label: 'What can you do to help this thought?',
          choices: const [
            Choice(_Act.canAct, 'I can do something'),
            Choice(_Act.cantControl, 'I can’t control this'),
            Choice(_Act.again, 'Not now, review tomorrow'),
          ],
          value: _act,
          onChanged: (a) => setState(() {
            _act = a;
            _error = null;
          }),
        ),
        const SizedBox(height: AtodeSpace.lg),
        LabeledTextField(
          label: 'Add a note (optional)',
          hint: _act == _Act.canAct ? 'One small step you could take' : null,
          controller: _note,
          maxLength: 280,
        ),
        const SizedBox(height: AtodeSpace.lg),
        PrimaryButton(
          label: 'Update my thought',
          onPressed: _busy ? null : () => _save(worry),
        ),
        const SizedBox(height: AtodeSpace.lg),
        const _LaterLink(),
      ],
    );
  }
}
