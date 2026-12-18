import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// A decorative illustration in a lilac box. Hidden from screen readers,
/// because the text beside it says everything (WCAG 1.1.1).
class Illustration extends StatelessWidget {
  const Illustration(this.asset, {super.key, required this.height});

  /// File name in assets/illustrations, such as 'onb-welcome.png'.
  final String asset;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AtodeColors.lilac50,
          borderRadius: BorderRadius.circular(AtodeRadius.illustration),
          border: Border.all(color: AtodeColors.lineDecorative),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          'assets/illustrations/$asset',
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}
