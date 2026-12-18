import 'package:material_ui/material_ui.dart';

import '../theme/atode_theme.dart';
import '../theme/tokens.dart';
import 'buttons.dart';

/// A rounded tinted card, such as "Review note time" on Home.
class AtodeCard extends StatelessWidget {
  const AtodeCard({
    super.key,
    required this.child,
    this.color = AtodeColors.surfaceTinted,
  });

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AtodeSpace.xl),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AtodeRadius.card),
        border: Border.all(color: AtodeColors.lineDecorative),
      ),
      child: child,
    );
  }
}

/// "Step 1 of 2"
class StepLabel extends StatelessWidget {
  const StepLabel({super.key, required this.step, required this.of});

  final int step;
  final int of;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Step $step of $of',
      style: Theme.of(context).textTheme.labelMedium,
    );
  }
}

/// "Atode isn't for emergencies." with a link to the support screen.
class SafetyNote extends StatelessWidget {
  const SafetyNote({super.key, required this.onGetHelp});

  final VoidCallback onGetHelp;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AtodeSpace.md + 2),
      decoration: BoxDecoration(
        color: AtodeColors.lilac50,
        borderRadius: BorderRadius.circular(AtodeRadius.control),
        border: Border.all(color: AtodeColors.lineDecorative),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ExcludeSemantics(
                child: Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Icon(Icons.error_outline, size: 18),
                ),
              ),
              const SizedBox(width: AtodeSpace.sm),
              Expanded(
                child: Text(
                  'Atode isn’t for emergencies.',
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          LinkButton(
            label: 'If you’re not safe, get help now',
            arrow: true,
            onPressed: onGetHelp,
          ),
        ],
      ),
    );
  }
}

/// Colour of a numbered step on "How it works".
enum StepTone { yellow, violet, lilac }

/// A numbered step card on "How it works".
class StepCard extends StatelessWidget {
  const StepCard({
    super.key,
    required this.number,
    required this.title,
    required this.body,
    required this.tone,
  });

  final int number;
  final String title;
  final String body;
  final StepTone tone;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (background, foreground, badge, badgeText) = switch (tone) {
      StepTone.yellow => (
        AtodeColors.yellow,
        AtodeColors.ink,
        AtodeColors.ink,
        AtodeColors.white,
      ),
      StepTone.violet => (
        AtodeColors.violet,
        AtodeColors.white,
        AtodeColors.white,
        AtodeColors.ink,
      ),
      StepTone.lilac => (
        AtodeColors.lilac50,
        AtodeColors.ink,
        AtodeColors.lilac200,
        AtodeColors.ink,
      ),
    };
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AtodeSpace.lg),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AtodeRadius.control),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
              child: Text(
                '$number',
                semanticsLabel: 'Step $number.',
                style: textTheme.titleMedium?.copyWith(color: badgeText),
              ),
            ),
            const SizedBox(width: AtodeSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(color: foreground),
                  ),
                  const SizedBox(height: AtodeSpace.xs),
                  Text(
                    body,
                    style: textTheme.bodyMedium?.copyWith(color: foreground),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The ticket you get for a parked worry.
class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.number,
    required this.topic,
    required this.collectAt,
    this.onEdit,
    this.onUndo,
  });

  final int number;
  final String topic;

  /// For example "6pm".
  final String collectAt;
  final VoidCallback? onEdit;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = AtodeExtras.of(context).mutedOnTinted;
    return Container(
      padding: const EdgeInsets.all(AtodeSpace.xl),
      decoration: BoxDecoration(
        color: AtodeColors.lilac200,
        borderRadius: BorderRadius.circular(AtodeRadius.control),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: AtodeSpace.md,
                  children: [
                    Text(
                      'TICKET NO. $number',
                      semanticsLabel: 'Ticket number $number.',
                      style: textTheme.labelMedium?.copyWith(
                        color: muted,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      topic,
                      semanticsLabel: 'Topic: $topic.',
                      style: textTheme.labelMedium?.copyWith(color: muted),
                    ),
                  ],
                ),
                const SizedBox(height: AtodeSpace.sm),
                Text('Collect at $collectAt', style: textTheme.headlineMedium),
                const SizedBox(height: AtodeSpace.sm),
                Text(
                  'Atode is holding this one, so you don’t have to.',
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          if (onEdit != null || onUndo != null) ...[
            const SizedBox(height: AtodeSpace.sm),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AtodeSpace.md,
              children: [
                if (onEdit != null)
                  LinkButton(label: 'Edit my thought', onPressed: onEdit),
                if (onUndo != null)
                  LinkButton(label: 'Undo', onPressed: onUndo),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
