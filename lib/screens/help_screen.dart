import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../router.dart';
import '../services/contact_launcher.dart';
import '../theme/tokens.dart';
import '../widgets/atode_screen.dart';
import '../widgets/buttons.dart';

/// One way to get help.
class SupportLine {
  const SupportLine({
    required this.heading,
    required this.label,
    required this.spoken,
    required this.number,
    this.textBody,
  });

  /// "In danger right now"
  final String heading;

  /// What the button says.
  final String label;

  /// What a screen reader says, with numbers read digit by digit.
  final String spoken;
  final String number;

  /// When set, the button sends a text with this body instead of calling.
  final String? textBody;

  bool get isText => textBody != null;
}

/// UK support lines, from the build plan of 4 December 2026.
const supportLines = [
  SupportLine(
    heading: 'In danger right now',
    label: 'Call 999',
    spoken: 'Call 9 9 9',
    number: '999',
  ),
  SupportLine(
    heading: 'Need urgent mental health help',
    label: 'Call NHS 111, then choose option 2',
    spoken: 'Call NHS 1 1 1, then choose option 2',
    number: '111',
  ),
  SupportLine(
    heading: 'Want to talk to someone',
    label: 'Call Samaritans · 116 123',
    spoken: 'Call Samaritans on 1 1 6, 1 2 3',
    number: '116123',
  ),
  SupportLine(
    heading: 'Prefer to text',
    label: 'Text SHOUT to 85258',
    spoken: 'Text SHOUT to 8 5 2 5 8',
    number: '85258',
    textBody: 'SHOUT',
  ),
];

/// "You don't have to carry this alone" (Figma 160:2154).
///
/// Everything here is built into the app, so it works with no signal and
/// no data (except the calls themselves).
class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final _call999Key = GlobalKey();
  final _call999Focus = FocusNode(debugLabel: 'Call 999');

  @override
  void dispose() {
    _call999Focus.dispose();
    super.dispose();
  }

  /// "I need help now" on this screen goes straight to "Call 999".
  Future<void> _jumpTo999() async {
    final target = _call999Key.currentContext;
    if (target != null) {
      await Scrollable.ensureVisible(
        target,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AtodeMotion.fast,
      );
    }
    _call999Focus.requestFocus();
    if (mounted) {
      await SemanticsService.sendAnnouncement(
        View.of(context),
        'In danger right now: Call 9 9 9 button',
        Directionality.of(context),
      );
    }
  }

  Future<void> _contact(SupportLine line) async {
    final opened = line.isText
        ? await ContactLauncher.text(line.number, body: line.textBody)
        : await ContactLauncher.call(line.number);
    if (opened || !mounted) return;

    // No phone app (for example on a tablet): show the number to use on
    // another phone. It stays until it is closed (WCAG 2.2.1).
    final what = line.isText
        ? 'text ${line.textBody} to ${line.number}'
        : 'call ${line.number}';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('This device can’t $what. Use another phone to $what.'),
        duration: const Duration(days: 1),
        action: SnackBarAction(label: 'Close', onPressed: () {}),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AtodeScreen(
      title: 'You don’t have to carry this alone',
      showBack: true,
      onHelp: _jumpTo999,
      children: [
        Text('These are free and confidential.', style: textTheme.bodyLarge),
        const SizedBox(height: AtodeSpace.md),
        ClipRRect(
          borderRadius: BorderRadius.circular(AtodeRadius.illustration),
          child: Image.asset(
            'assets/illustrations/onb-help.png',
            height: 150,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
        for (final (i, line) in supportLines.indexed) ...[
          const SizedBox(height: AtodeSpace.lg),
          Semantics(
            header: true,
            child: Text(
              line.heading,
              style: textTheme.titleMedium?.copyWith(fontSize: 14),
            ),
          ),
          const SizedBox(height: AtodeSpace.sm),
          if (i == 0)
            UrgentButton(
              key: _call999Key,
              focusNode: _call999Focus,
              label: line.label,
              semanticsLabel: line.spoken,
              onPressed: () => _contact(line),
            )
          else
            SecondaryButton(
              label: line.label,
              semanticsLabel: line.spoken,
              onPressed: () => _contact(line),
            ),
        ],
        const SizedBox(height: AtodeSpace.xl),
        Center(
          child: LinkButton(
            label: 'I’m OK, back to Atode',
            onPressed: () =>
                context.canPop() ? context.pop() : context.go(Routes.home),
          ),
        ),
      ],
    );
  }
}
