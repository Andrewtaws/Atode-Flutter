import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'focus_ring.dart';

/// One option in a [ChoiceGroup] or [TopicGrid].
class Choice<T> {
  const Choice(this.value, this.label);

  final T value;
  final String label;
}

/// A list of options where only one can be picked, like the worry time.
///
/// Read by screen readers as a group of radio buttons with its [label],
/// each saying whether it is selected (WCAG 1.3.1, 4.1.2).
class ChoiceGroup<T> extends StatelessWidget {
  const ChoiceGroup({
    super.key,
    required this.label,
    required this.choices,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final List<Choice<T>> choices;
  final T? value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final choice in choices) ...[
            _ChoiceRow(
              label: choice.label,
              selected: choice.value == value,
              onTap: () => onChanged(choice.value),
            ),
            if (choice != choices.last) const SizedBox(height: AtodeSpace.sm),
          ],
        ],
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _SelectableSurface(
      label: label,
      selected: selected,
      onTap: onTap,
      child: Row(
        children: [
          _RadioDot(selected: selected),
          const SizedBox(width: AtodeSpace.md),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The topic tiles on "What's on your mind?": two to a row, one to a row
/// when text is large so nothing is cut off (WCAG 1.4.4, 1.4.10).
class TopicGrid<T> extends StatelessWidget {
  const TopicGrid({
    super.key,
    required this.label,
    required this.choices,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final List<Choice<T>> choices;
  final T? value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final largeText = MediaQuery.textScalerOf(context).scale(16) > 24;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = largeText || constraints.maxWidth < 300 ? 1 : 2;
          const gap = AtodeSpace.md;
          final tileWidth =
              (constraints.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final (i, choice) in choices.indexed)
                SizedBox(
                  // An odd last tile takes the whole row, as in Figma.
                  width: columns == 2 && i == choices.length - 1 && i.isEven
                      ? constraints.maxWidth
                      : tileWidth,
                  child: _SelectableSurface(
                    label: choice.label,
                    selected: choice.value == value,
                    onTap: () => onChanged(choice.value),
                    minHeight: 64,
                    child: Text(
                      choice.label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: choice.value == value
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// A tappable surface that is selected with a yellow fill and a thicker
/// edge, so selection never relies on colour alone (WCAG 1.4.1).
class _SelectableSurface extends StatelessWidget {
  const _SelectableSurface({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
    this.minHeight = 54,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AtodeRadius.control);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: FocusRing(
        radius: AtodeRadius.control,
        child: Material(
          color: selected ? AtodeColors.selected : AtodeColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? AtodeColors.ink : AtodeColors.lineControl,
              width: selected ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            focusColor: AtodeColors.lilac200,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AtodeSpace.lg,
                  vertical: AtodeSpace.md,
                ),
                child: Center(widthFactor: 1, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AtodeColors.ink : AtodeColors.surface,
        border: Border.all(
          color: selected ? AtodeColors.ink : AtodeColors.lineControl,
          width: 1.5,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AtodeColors.white,
                ),
              ),
            )
          : null,
    );
  }
}
