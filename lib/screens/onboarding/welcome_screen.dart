import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../router.dart';
import '../../theme/tokens.dart';
import '../../widgets/atode_screen.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/illustration.dart';

/// 1. Welcome (Figma 160:1957).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AtodeScreen(
      title: 'Welcome to Atode',
      largeTitle: true,
      aboveTitle: const [
        Illustration('onb-welcome.png', height: 220),
        SizedBox(height: AtodeSpace.xl),
      ],
      bottom: [
        PrimaryButton(
          label: 'Get started',
          onPressed: () => context.push(Routes.howItWorks),
        ),
      ],
      children: [
        Text(
          'Worrying all day keeps your brain on high alert. Giving worries '
          'a set time teaches your brain they can wait.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: AtodeSpace.md),
        Text(
          'Hand one over, and collect it later, like a coat in a cloakroom.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: AtodeSpace.md),
        Text(
          'A technique from cognitive behavioural therapy (CBT).',
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: AtodeSpace.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: LinkButton(
            label: 'How does it work?',
            onPressed: () => context.push(Routes.howItWorks),
          ),
        ),
        const SizedBox(height: AtodeSpace.sm),
        SafetyNote(onGetHelp: () => context.push(Routes.help)),
      ],
    );
  }
}
