import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../router.dart';
import '../widgets/atode_screen.dart';

// Placeholder screens with their Figma titles. Each is replaced by the real
// screen in its own block of the build plan. The buttons only show the
// way through the app.

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'Welcome to Atode',
    block: 7,
    next: const {'Get started': Routes.howItWorks},
  );
}

class HowItWorksScreen extends StatelessWidget {
  const HowItWorksScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'How it works',
    block: 7,
    showBack: true,
    next: const {'Get started': Routes.worryTime},
  );
}

class WorryTimeScreen extends StatelessWidget {
  const WorryTimeScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'When should you collect your worries?',
    block: 8,
    next: const {'Use 6pm': Routes.firstWorry},
  );
}

class FirstWorryScreen extends StatelessWidget {
  const FirstWorryScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'What’s on your mind right now?',
    block: 9,
    next: const {
      'Park it till 6pm': Routes.ticket,
      'Nothing right now, skip': Routes.home,
    },
  );
}

class TicketScreen extends StatelessWidget {
  const TicketScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'That’s how Atode works',
    block: 9,
    next: const {'Done': Routes.home},
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'Welcome back',
    block: 10,
    next: const {
      'Add a new worry': Routes.quickAdd,
      'Review worries early': Routes.review,
    },
  );
}

class QuickAddScreen extends StatelessWidget {
  const QuickAddScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'What’s on your mind?',
    block: 11,
    showBack: true,
    next: const {'Park it till 6pm': Routes.ticket},
  );
}

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'Review worries',
    block: 13,
    showBack: true,
    next: const {'Open a worry': Routes.reviewStillAffects},
  );
}

class ReviewStillAffectsScreen extends StatelessWidget {
  const ReviewStillAffectsScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'Does this still affect you?',
    block: 14,
    showBack: true,
    next: const {'No': Routes.reviewDone, 'Yes': Routes.reviewWhatCanBeDone},
  );
}

class ReviewWhatCanBeDoneScreen extends StatelessWidget {
  const ReviewWhatCanBeDoneScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'What can be done about this worry?',
    block: 14,
    showBack: true,
    next: const {'Update my thought': Routes.reviewDone},
  );
}

class ReviewDoneScreen extends StatelessWidget {
  const ReviewDoneScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'This has been updated',
    block: 15,
    next: const {'Done': Routes.review},
  );
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'You don’t have to carry this alone',
    block: 5,
    showBack: true,
    showHelp: false,
    next: const {},
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.title,
    required this.block,
    required this.next,
    this.showBack = false,
    this.showHelp = true,
  });

  final String title;
  final int block;
  final Map<String, String> next;
  final bool showBack;
  final bool showHelp;

  @override
  Widget build(BuildContext context) {
    return AtodeScreen(
      title: title,
      showBack: showBack,
      showHelp: showHelp,
      children: [
        Text('This screen is built in block $block.'),
        const SizedBox(height: 24),
        for (final entry in next.entries) ...[
          FilledButton(
            onPressed: () => context.push(entry.value),
            child: Text(entry.key),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
