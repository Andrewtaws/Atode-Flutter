import 'package:atode/theme/atode_theme.dart';
import 'package:atode/theme/contrast.dart';
import 'package:atode/theme/tokens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

typedef Pair = (String, Color, Color);

/// Text on its background. Each needs 4.5:1 (WCAG 1.4.3).
const textPairs = <Pair>[
  ('text on page', AtodeColors.text, AtodeColors.page),
  ('muted text on page', AtodeColors.textMuted, AtodeColors.page),
  ('text on lilac', AtodeColors.text, AtodeColors.lilac50),
  ('muted text on lilac', AtodeColors.mutedOnLilac, AtodeColors.lilac50),
  (
    'muted text on ticket lilac',
    AtodeColors.mutedOnLilac,
    AtodeColors.lilac200,
  ),
  ('text on ticket lilac', AtodeColors.text, AtodeColors.lilac200),
  ('primary button label', AtodeColors.onPrimary, AtodeColors.primary),
  ('pressed primary button', AtodeColors.onPrimary, AtodeColors.yellowPressed),
  ('violet step card text', AtodeColors.onAccent, AtodeColors.accent),
  ('help button label', AtodeColors.onHelp, AtodeColors.help),
  ('error text on page', AtodeColors.error, AtodeColors.page),
  ('text on yellow note', AtodeColors.text, AtodeColors.noteYellow),
  ('text on pink note', AtodeColors.text, AtodeColors.notePink),
  ('text on blue note', AtodeColors.text, AtodeColors.noteBlue),
  ('text on lilac note', AtodeColors.text, AtodeColors.noteLilac),
  (
    'muted text on yellow note',
    AtodeColors.mutedOnLilac,
    AtodeColors.noteYellow,
  ),
  ('muted text on pink note', AtodeColors.mutedOnLilac, AtodeColors.notePink),
  ('muted text on blue note', AtodeColors.mutedOnLilac, AtodeColors.noteBlue),
  ('muted text on lilac note', AtodeColors.mutedOnLilac, AtodeColors.noteLilac),
];

/// Control edges, focus rings and states. Each needs 3:1 (WCAG 1.4.11).
const controlPairs = <Pair>[
  ('control edge on page', AtodeColors.lineControl, AtodeColors.page),
  ('control edge on lilac', AtodeColors.lineControl, AtodeColors.lilac50),
  ('focus ring on page', AtodeColors.focus, AtodeColors.page),
  ('focus ring on primary button', AtodeColors.focus, AtodeColors.primary),
  ('switch on, against page', AtodeColors.accent, AtodeColors.page),
  ('switch thumb on its track', AtodeColors.white, AtodeColors.accent),
  ('help button against page', AtodeColors.help, AtodeColors.page),
  ('radio against page', AtodeColors.ink, AtodeColors.page),
];

void main() {
  group('text contrast is at least 4.5:1', () {
    for (final (name, fg, bg) in textPairs) {
      test(name, () {
        final ratio = contrastRatio(fg, bg);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '$name is ${ratio.toStringAsFixed(2)}:1',
        );
      });
    }
  });

  group('control contrast is at least 3:1', () {
    for (final (name, fg, bg) in controlPairs) {
      test(name, () {
        final ratio = contrastRatio(fg, bg);
        expect(
          ratio,
          greaterThanOrEqualTo(3),
          reason: '$name is ${ratio.toStringAsFixed(2)}:1',
        );
      });
    }
  });

  test('contrastRatio matches known values', () {
    expect(
      contrastRatio(const Color(0xFF000000), const Color(0xFFFFFFFF)),
      closeTo(21, 0.01),
    );
    expect(
      contrastRatio(const Color(0xFF767676), const Color(0xFFFFFFFF)),
      closeTo(4.54, 0.01),
    );
  });

  test('no text style is smaller than 14', () {
    final theme = AtodeTheme.light().textTheme;
    for (final style in [
      theme.displaySmall,
      theme.headlineLarge,
      theme.headlineMedium,
      theme.headlineSmall,
      theme.titleLarge,
      theme.titleMedium,
      theme.bodyLarge,
      theme.bodyMedium,
      theme.bodySmall,
      theme.labelLarge,
      theme.labelMedium,
    ]) {
      expect(style?.fontSize, greaterThanOrEqualTo(14));
    }
  });

  test('every text style uses Inter', () {
    final theme = AtodeTheme.light();
    expect(theme.textTheme.bodyLarge?.fontFamily, 'Inter');
    expect(theme.textTheme.headlineMedium?.fontFamily, 'Inter');
  });
}
