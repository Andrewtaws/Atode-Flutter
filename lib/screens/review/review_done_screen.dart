import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/atode_store.dart';
import '../../data/models.dart';
import '../../data/when.dart';
import '../../router.dart';
import '../../theme/atode_theme.dart';
import '../../theme/tokens.dart';
import '../../widgets/atode_screen.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import 'review_worry_screens.dart';

/// Ideas for afterwards, shown under every outcome.
const focusIdeas = [
  'Take 5 slow breaths',
  'Go for a short walk',
  'Text someone',
  'Put on a song',
  'Get back to what you were doing',
];

/// The end of a review: This has been updated (Figma 127:1407).
class ReviewDoneScreen extends StatelessWidget {
  const ReviewDoneScreen({super.key, this.outcome});

  /// An [Outcome] name, or "again" for "Not now, review tomorrow".
  final String? outcome;

  @override
  Widget build(BuildContext context) {
    final store = AtodeScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final again = outcome == 'again';
    final lines = switch (Outcome.fromName(outcome)) {
      Outcome.cantControl => [
        'You can let this one go for now. Some worries are out of our hands.',
        'Atode will keep it, so you don’t have to.',
      ],
      Outcome.canAct => [
        'You’ve spotted something you can do. Your note is kept with this '
            'worry.',
        'Pick one small step, and do it when you’re ready.',
      ],
      Outcome.faded => [
        'This one doesn’t affect you now. Many worries fade by the time you '
            'collect them, and that’s the point.',
      ],
      null when again => [
        'It’s parked again. Atode will hold it till '
            '${store.worryTime.label} tomorrow.',
      ],
      null => const <String>[],
    };
    // Back to the list while there is more to look at today.
    final more = store.waiting().isNotEmpty;
    return AtodeScreen(
      title: 'This has been updated',
      largeTitle: true,
      bottom: [
        PrimaryButton(
          label: more ? 'See my other worries' : 'Done',
          onPressed: () {
            if (more) {
              context.canPop() ? context.pop() : context.go(Routes.review);
            } else {
              context.go(Routes.home);
            }
          },
        ),
      ],
      children: [
        Text('Saved.', style: textTheme.titleLarge),
        const SizedBox(height: AtodeSpace.sm),
        for (final line in lines) ...[
          Text(line, style: textTheme.bodyLarge),
          const SizedBox(height: AtodeSpace.sm),
        ],
        const SizedBox(height: AtodeSpace.md),
        AtodeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Want something else to focus on?',
                  style: textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: AtodeSpace.sm),
              for (final idea in focusIdeas)
                Padding(
                  padding: const EdgeInsets.only(bottom: AtodeSpace.xs),
                  child: Text('•  $idea', style: textTheme.bodyLarge),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A reviewed worry, to read (from "Past worries").
class PastWorryScreen extends StatelessWidget {
  const PastWorryScreen({super.key, this.ticket});

  final int? ticket;

  @override
  Widget build(BuildContext context) {
    final store = AtodeScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final muted = AtodeExtras.of(context).mutedOnTinted;
    final worry = ticket == null ? null : store.byTicket(ticket!);
    if (worry == null || worry.isParked) {
      return AtodeScreen(
        title: 'Past worry',
        showBack: true,
        children: [
          Text('This worry can’t be found.', style: textTheme.bodyLarge),
        ],
      );
    }
    final now = store.now();
    return AtodeScreen(
      title: 'Past worry',
      showBack: true,
      aboveTitle: [WorryHeader(worry: worry)],
      children: [
        Text(
          'Added ${whenText(worry.parkedAt, now)} · '
          'Reviewed ${whenText(worry.reviewedAt!, now)}',
          style: textTheme.bodyMedium?.copyWith(color: muted),
        ),
        const SizedBox(height: AtodeSpace.lg),
        AtodeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('What you decided', style: textTheme.labelMedium),
              const SizedBox(height: AtodeSpace.xs),
              Text(worry.outcome!.label, style: textTheme.titleMedium),
              const SizedBox(height: AtodeSpace.lg),
              Text('Your note', style: textTheme.labelMedium),
              const SizedBox(height: AtodeSpace.xs),
              Text(
                worry.note.isEmpty
                    ? 'You didn’t add a note to this one.'
                    : worry.note,
                style: textTheme.bodyLarge?.copyWith(
                  color: worry.note.isEmpty ? muted : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
