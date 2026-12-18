import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/atode_store.dart';
import '../../router.dart';
import '../../services/reminders.dart';
import '../../theme/atode_theme.dart';
import '../../theme/tokens.dart';
import '../../widgets/atode_screen.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';

/// Home (Figma 169:970): park a new worry, see the worry time, and collect
/// worries when they're ready.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AtodeScope.of(context);
    final blocked = ReminderScope.of(context).blocked;
    final textTheme = Theme.of(context).textTheme;
    final time = store.worryTime.label;
    final waiting = store.waiting();
    final parked = store.parked.length;
    final showReady = waiting.isNotEmpty && !store.saidNotToday;

    return AtodeScreen(
      title: 'Welcome back',
      children: [
        if (showReady) ...[
          _ReadyCard(count: waiting.length, time: time),
          const SizedBox(height: AtodeSpace.xl),
        ],
        Text('Your worry time is $time today.', style: textTheme.bodyLarge),
        const SizedBox(height: AtodeSpace.sm),
        Text(
          parked == 0
              ? 'Park a worry below whenever one pops up.'
              : 'Park a new worry below. Can’t make $time? '
                    'Pick up your worries now.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: AtodeSpace.xl),
        AtodeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What’s on your mind?',
                          style: textTheme.labelMedium?.copyWith(
                            color: AtodeExtras.of(context).mutedOnTinted,
                          ),
                        ),
                        const SizedBox(height: AtodeSpace.xs),
                        Semantics(
                          header: true,
                          child: Text(
                            'Park a worry',
                            style: textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AtodeSpace.md),
                  ExcludeSemantics(
                    child: Image.asset(
                      'assets/illustrations/onb-thought.png',
                      width: 88,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AtodeSpace.lg),
              PrimaryButton(
                label: 'Add a new worry',
                onPressed: () => context.push(Routes.quickAdd),
              ),
            ],
          ),
        ),
        const SizedBox(height: AtodeSpace.lg),
        AtodeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Worry time',
                      style: textTheme.labelMedium?.copyWith(
                        color: AtodeExtras.of(context).mutedOnTinted,
                      ),
                    ),
                    Text(time, style: textTheme.displaySmall),
                    Text(
                      !store.reminderOn
                          ? 'Reminder off'
                          : blocked
                          ? 'Reminder on, in Atode only'
                          : 'Reminder on',
                      style: textTheme.bodySmall?.copyWith(
                        color: AtodeExtras.of(context).mutedOnTinted,
                      ),
                    ),
                    if (store.reminderOn && blocked)
                      Text(
                        'Notifications are off for Atode in your phone’s '
                        'settings, so you’ll see it when you open Atode.',
                        style: textTheme.bodySmall?.copyWith(
                          color: AtodeExtras.of(context).mutedOnTinted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AtodeSpace.sm),
              LinkButton(
                label: parked == 0
                    ? 'See past worries'
                    : 'Review worries early ($parked parked)',
                arrow: true,
                onPressed: () => context.push(Routes.review),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Shown once worry time has passed and worries are waiting. In the app,
/// it can show a count; the notification never does.
class _ReadyCard extends StatelessWidget {
  const _ReadyCard({required this.count, required this.time});

  final int count;
  final String time;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final store = AtodeScope.read(context);
    return AtodeCard(
      color: AtodeColors.noteYellow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            count == 1 ? '1 worry waiting' : '$count worries waiting',
            style: textTheme.labelMedium?.copyWith(
              color: AtodeColors.mutedOnLilac,
            ),
          ),
          const SizedBox(height: AtodeSpace.xs),
          Semantics(
            header: true,
            child: Text(
              'Your worries are ready to collect',
              style: textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: AtodeSpace.sm),
          Text(
            'It’s past $time. Look at them now, or leave them for tomorrow.',
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: AtodeSpace.lg),
          PrimaryButton(
            label: 'Look at my worries',
            onPressed: () => context.push(Routes.review),
          ),
          Center(
            child: LinkButton(label: 'Not today', onPressed: store.notToday),
          ),
        ],
      ),
    );
  }
}
