import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../router.dart';
import '../theme/atode_theme.dart';
import '../theme/tokens.dart';

/// The main action on a screen: full width, yellow. One per screen.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// A full-width lilac button for other actions, such as the support lines.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.semanticsLabel,
  });

  final String label;
  final VoidCallback? onPressed;

  /// What a screen reader says instead of [label], for example a phone
  /// number read digit by digit.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        child: Text(
          label,
          textAlign: TextAlign.center,
          semanticsLabel: semanticsLabel,
        ),
      ),
    );
  }
}

/// The black full-width button used once, for "Call 999".
class UrgentButton extends StatelessWidget {
  const UrgentButton({
    super.key,
    required this.label,
    this.onPressed,
    this.semanticsLabel,
    this.focusNode,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? semanticsLabel;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AtodeColors.ink,
          foregroundColor: AtodeColors.white,
        ),
        focusNode: focusNode,
        onPressed: onPressed,
        child: Text(
          label,
          textAlign: TextAlign.center,
          semanticsLabel: semanticsLabel,
        ),
      ),
    );
  }
}

/// An underlined text link, with an optional arrow after it.
class LinkButton extends StatelessWidget {
  const LinkButton({
    super.key,
    required this.label,
    this.onPressed,
    this.arrow = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool arrow;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: Text.rich(
        TextSpan(
          text: label,
          children: [
            if (arrow)
              const TextSpan(
                text: ' →',
                semanticsLabel: '',
                style: TextStyle(decoration: TextDecoration.none),
              ),
          ],
        ),
      ),
    );
  }
}

/// "← Back". Goes back, or to Home when there is nothing to go back to.
class BackLink extends StatelessWidget {
  const BackLink({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: AtodeSpace.sm),
        textStyle: Theme.of(context).textTheme.bodyLarge,
      ),
      onPressed: () =>
          context.canPop() ? context.pop() : context.go(Routes.home),
      icon: const Icon(Icons.arrow_back, size: 20),
      label: const Text('Back'),
    );
  }
}

/// "I need help now". Red, on every screen, opens the support screen.
class HelpButton extends StatelessWidget {
  const HelpButton({super.key, this.onPressed});

  /// Replaces opening the support screen, for use on that screen.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final extras = AtodeExtras.of(context);
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: extras.help,
        foregroundColor: extras.onHelp,
        minimumSize: const Size(AtodeSize.tapMin, AtodeSize.tapMin),
        padding: const EdgeInsets.symmetric(horizontal: AtodeSpace.lg),
        shape: const StadiumBorder(),
        textStyle: Theme.of(context).textTheme.labelLarge
            ?.copyWith(fontWeight: FontWeight.w500),
      ),
      onPressed: onPressed ?? () => context.push(Routes.help),
      icon: const _HelpCross(),
      label: const Text('I need help now'),
    );
  }
}

/// A white rounded square with a red cross, as in Figma.
class _HelpCross extends StatelessWidget {
  const _HelpCross();

  @override
  Widget build(BuildContext context) {
    final extras = AtodeExtras.of(context);
    return ExcludeSemantics(
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: extras.onHelp,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(Icons.add, size: 14, color: extras.help),
      ),
    );
  }
}

/// A rounded outlined pill, such as "Back to work" or the review answers.
/// [selected] fills it black.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    this.onPressed,
    this.selected = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool selected;

  /// Full width, as in the review steps.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size(AtodeSize.tapMin, AtodeSize.tapMin),
        padding: const EdgeInsets.symmetric(
          horizontal: AtodeSpace.lg,
          vertical: AtodeSpace.sm,
        ),
        backgroundColor: selected ? AtodeColors.ink : AtodeColors.surface,
        foregroundColor: selected ? AtodeColors.white : AtodeColors.ink,
        side: BorderSide(
          color: selected ? AtodeColors.ink : AtodeColors.lineControl,
        ),
      ),
      onPressed: onPressed,
      child: Text(label, textAlign: TextAlign.center),
    );
    final withState = MergeSemantics(
      child: Semantics(selected: selected, child: button),
    );
    return expand
        ? SizedBox(width: double.infinity, child: withState)
        : withState;
  }
}
