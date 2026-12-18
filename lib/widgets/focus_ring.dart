import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Draws a thick ink outline while anything inside has keyboard focus.
///
/// A tint alone is too faint to see on the lilac and sticky-note colours,
/// so the outline meets 3:1 against every background (WCAG 2.4.7, 1.4.11).
class FocusRing extends StatefulWidget {
  const FocusRing({super.key, required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<FocusRing> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          border: _focused
              ? Border.all(
                  color: AtodeColors.focus,
                  width: AtodeSize.focusWidth,
                  strokeAlign: BorderSide.strokeAlignOutside,
                )
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}
