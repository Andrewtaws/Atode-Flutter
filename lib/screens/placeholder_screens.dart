import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../router.dart';
import '../widgets/atode_screen.dart';

// Placeholder screens with their Figma titles. Each is replaced by the real
// screen in its own block of the build plan. The buttons only show the
// way through the app.

class ReviewDoneScreen extends StatelessWidget {
  const ReviewDoneScreen({super.key});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'This has been updated',
    block: 15,
    next: const {'Done': Routes.review},
  );
}

class PastWorryScreen extends StatelessWidget {
  const PastWorryScreen({super.key});

  @override
  Widget build(BuildContext context) => const _Placeholder(
    title: 'Past worry',
    block: 15,
    showBack: true,
    next: {},
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.title,
    required this.block,
    required this.next,
    this.showBack = false,
  });

  final String title;
  final int block;
  final Map<String, String> next;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return AtodeScreen(
      title: title,
      showBack: showBack,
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
