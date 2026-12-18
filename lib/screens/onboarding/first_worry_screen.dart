import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/atode_store.dart';
import '../../router.dart';
import '../../theme/tokens.dart';
import '../../widgets/atode_screen.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/illustration.dart';
import '../park/park_form.dart';

/// 4. What's on your mind right now? (Figma 160:2077)
///
/// With [editTicket], it changes that worry instead ("Edit my thought").
class FirstWorryScreen extends StatelessWidget {
  const FirstWorryScreen({super.key, this.editTicket});

  final int? editTicket;

  @override
  Widget build(BuildContext context) {
    final store = AtodeScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final editing = editTicket == null ? null : store.byTicket(editTicket!);
    final when = store.worryTime.label;

    return AtodeScreen(
      title: 'What’s on your mind right now?',
      showBack: editing != null,
      aboveTitle: editing == null
          ? const [StepLabel(step: 2, of: 2), SizedBox(height: AtodeSpace.sm)]
          : const [],
      bottom: [
        if (editing == null)
          Center(
            child: LinkButton(
              label: 'Nothing right now, skip',
              arrow: true,
              onPressed: () async {
                await store.completeOnboarding();
                if (context.mounted) context.go(Routes.home);
              },
            ),
          ),
      ],
      children: [
        Text(
          'Pick the closest one. You can add words if you want to.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: AtodeSpace.md),
        const Illustration('onb-thought.png', height: 100),
        const SizedBox(height: AtodeSpace.lg),
        ParkForm(
          buttonLabel: editing == null ? 'Park it till $when' : 'Save changes',
          initialTopic: editing?.topic,
          initialWords: editing?.words ?? '',
          onSubmit: (input) async {
            if (editing != null) {
              await store.edit(
                editing.ticket,
                topic: input.topic,
                words: input.words,
              );
              if (context.mounted) context.pop();
              return;
            }
            final worry = await store.park(input.topic, words: input.words);
            await store.completeOnboarding();
            if (context.mounted) {
              await context.push(Routes.ticketFor(worry.ticket));
            }
          },
        ),
      ],
    );
  }
}
