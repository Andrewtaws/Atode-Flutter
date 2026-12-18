import 'package:material_ui/material_ui.dart';

/// Atode's design tokens: one shared style for the whole app.
///
/// Taken from the web prototype's `hifi/tokens.css`, which follows Figma
/// "Onboarding and first worry" (160:1956) and "Home Page and review notes"
/// (169:867). The onboarding colours (white, lilac, violet) are used
/// everywhere, as Andrew decided on 18 December 2026.
///
/// Where Figma fails WCAG 2.2 AA, the value is changed and the comment
/// says so. The contrast of every pairing is checked in
/// `test/theme/contrast_test.dart`.
abstract final class AtodeColors {
  // Palette
  static const ink = Color(0xFF101010);
  static const muted = Color(0xFF686270); // 5.9:1 on white
  /// Not in Figma: #686270 is only 4.3:1 on lilac, so lilac surfaces use this.
  static const mutedOnLilac = Color(0xFF5E5866);
  static const white = Color(0xFFFFFFFF);
  static const yellow = Color(0xFFFFBE00);
  static const yellowPressed = Color(0xFFF0B400);
  static const violet = Color(0xFF7854E8); // white text on it is 5.0:1
  static const lilac50 = Color(0xFFF5F2FA);
  static const lilac200 = Color(0xFFE2D6FF);

  /// Card edges. Decorative only, so it does not need 3:1.
  static const lineDecorative = Color(0xFFE6E0EF);

  /// Not in Figma: tiles, options and inputs need 3:1 against the page
  /// (WCAG 1.4.11). Figma's #e6e0ef is 1.3:1.
  static const lineControl = Color(0xFF8A8396);
  static const helpRed = Color(0xFFC1121F); // white text on it is 6.2:1
  static const error = Color(0xFFB00020);

  // Sticky-note colours, used in turn on the review list.
  static const noteYellow = Color(0xFFFFF1B0);
  static const notePink = Color(0xFFFADDE4);
  static const noteBlue = Color(0xFFDFEFFB);
  static const noteLilac = Color(0xFFEDE2FD);
  static const notes = [noteYellow, notePink, noteBlue, noteLilac];

  // Roles
  static const page = white;
  static const surface = white;
  static const surfaceTinted = lilac50;
  static const text = ink;
  static const textMuted = muted;
  static const primary = yellow;
  static const onPrimary = ink;
  static const accent = violet;
  static const onAccent = white;
  static const selected = yellow;
  static const onSelected = ink;
  static const secondary = lilac50;
  static const onSecondary = ink;
  static const help = helpRed;
  static const onHelp = white;
  static const focus = ink;
}

abstract final class AtodeSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const gutter = 24.0;
  static const xxl = 32.0;
  static const xxxl = 40.0;
}

abstract final class AtodeRadius {
  static const control = 12.0; // buttons, inputs, tiles
  static const illustration = 20.0;
  static const card = 24.0;
  static const note = 28.0;
  static const pill = 999.0;
}

abstract final class AtodeSize {
  /// Every tap target is at least this big in both directions
  /// (WCAG 2.5.8 asks for 24; Android and iOS guidance asks for 48 and 44).
  static const tapMin = 48.0;
  static const buttonHeight = 53.0;
  static const focusWidth = 3.0;
}

abstract final class AtodeMotion {
  static const fast = Duration(milliseconds: 150);
  static const page = Duration(milliseconds: 480);
  static const slow = Duration(milliseconds: 420);
}
