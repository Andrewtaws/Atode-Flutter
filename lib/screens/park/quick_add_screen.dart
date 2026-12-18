import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/atode_store.dart';
import '../../router.dart';
import '../../theme/tokens.dart';
import '../../widgets/atode_screen.dart';
import 'park_form.dart';

/// Quick add, from Home: the same tiles and words as onboarding, then
/// the ticket. Built to take under 10 seconds.
class QuickAddScreen extends StatelessWidget {
  const QuickAddScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AtodeScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    return AtodeScreen(
      title: 'What’s on your mind?',
      showBack: true,
      children: [
        Text(
          'Pick the closest one. You can add words if you want to.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: AtodeSpace.lg),
        ParkForm(
          buttonLabel: 'Park it till ${store.worryTime.label}',
          onSubmit: (input) async {
            final worry = await store.park(input.topic, words: input.words);
            if (context.mounted) {
              context.pushReplacement(
                Routes.ticketFor(worry.ticket, quickAdd: true),
              );
            }
          },
        ),
      ],
    );
  }
}
