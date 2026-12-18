import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../router.dart';
import '../../theme/tokens.dart';
import '../../widgets/atode_screen.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';

/// 2. How it works (Figma 160:1992).
class HowItWorksScreen extends StatelessWidget {
  const HowItWorksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AtodeScreen(
      title: 'How it works',
      largeTitle: true,
      showBack: true,
      bottom: [
        PrimaryButton(
          label: 'Get started',
          onPressed: () => context.push(Routes.worryTime),
        ),
      ],
      children: [
        const SizedBox(height: AtodeSpace.sm),
        // A numbered list, read in order.
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: '3 steps',
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StepCard(
                number: 1,
                title: 'Notice it',
                body: 'A worry pops up while you’re busy.',
                tone: StepTone.yellow,
              ),
              SizedBox(height: AtodeSpace.md),
              StepCard(
                number: 2,
                title: 'Park it',
                body:
                    'One tap. You get a ticket, and go back to what you '
                    'were doing.',
                tone: StepTone.violet,
              ),
              SizedBox(height: AtodeSpace.md),
              StepCard(
                number: 3,
                title: 'Collect it at your time',
                body:
                    'Look at each one for a moment. Many will have faded '
                    'by then, and that’s the point.',
                tone: StepTone.lilac,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
