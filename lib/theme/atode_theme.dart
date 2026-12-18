import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Builds Atode's theme from the tokens.
///
/// Text sizes are in logical pixels and scale with the phone's font size
/// setting. Nothing is smaller than 14 (Figma uses 12 and 13 in places).
abstract final class AtodeTheme {
  static const fontFamily = 'Inter';

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AtodeColors.primary,
      onPrimary: AtodeColors.onPrimary,
      secondary: AtodeColors.accent,
      onSecondary: AtodeColors.onAccent,
      tertiary: AtodeColors.lilac200,
      onTertiary: AtodeColors.ink,
      error: AtodeColors.error,
      onError: AtodeColors.white,
      surface: AtodeColors.surface,
      onSurface: AtodeColors.text,
      onSurfaceVariant: AtodeColors.textMuted,
      surfaceContainerLow: AtodeColors.surfaceTinted,
      surfaceContainerHighest: AtodeColors.lilac200,
      outline: AtodeColors.lineControl,
      outlineVariant: AtodeColors.lineDecorative,
    );

    final textTheme = _textTheme();

    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AtodeRadius.control),
    );
    const focusSide = BorderSide(
      color: AtodeColors.focus,
      width: AtodeSize.focusWidth,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: AtodeColors.page,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      focusColor: AtodeColors.lilac200,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ReducedMotionTransitions(
            PredictiveBackPageTransitionsBuilder(),
          ),
          TargetPlatform.iOS: ReducedMotionTransitions(
            CupertinoPageTransitionsBuilder(),
          ),
        },
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(AtodeSize.tapMin, AtodeSize.buttonHeight),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: AtodeSpace.xl),
          ),
          shape: WidgetStatePropertyAll(controlShape),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.pressed)
                ? AtodeColors.yellowPressed
                : AtodeColors.primary,
          ),
          foregroundColor: const WidgetStatePropertyAll(AtodeColors.onPrimary),
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? focusSide
                : BorderSide.none,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(AtodeSize.tapMin, AtodeSize.buttonHeight),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: AtodeSpace.xl),
          ),
          shape: WidgetStatePropertyAll(controlShape),
          textStyle: WidgetStatePropertyAll(
            textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
          backgroundColor: const WidgetStatePropertyAll(AtodeColors.secondary),
          foregroundColor: const WidgetStatePropertyAll(
            AtodeColors.onSecondary,
          ),
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? focusSide
                : const BorderSide(color: AtodeColors.lineControl),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(AtodeSize.tapMin, AtodeSize.tapMin),
          ),
          foregroundColor: const WidgetStatePropertyAll(AtodeColors.text),
          textStyle: WidgetStatePropertyAll(
            textTheme.bodyLarge?.copyWith(decoration: TextDecoration.underline),
          ),
          shape: WidgetStatePropertyAll(controlShape),
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? focusSide
                : BorderSide.none,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AtodeColors.surface,
        contentPadding: const EdgeInsets.all(AtodeSpace.lg - 2),
        hintStyle: textTheme.bodyLarge?.copyWith(color: AtodeColors.textMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AtodeRadius.control),
          borderSide: const BorderSide(color: AtodeColors.lineControl),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AtodeRadius.control),
          borderSide: focusSide,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AtodeRadius.control),
          borderSide: const BorderSide(color: AtodeColors.error, width: 2),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AtodeColors.white
              : AtodeColors.lineControl,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AtodeColors.accent
              : AtodeColors.white,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AtodeColors.accent
              : AtodeColors.lineControl,
        ),
      ),
      radioTheme: const RadioThemeData(
        fillColor: WidgetStatePropertyAll(AtodeColors.ink),
      ),
      dividerTheme: const DividerThemeData(
        color: AtodeColors.lineDecorative,
        thickness: 1,
        space: AtodeSpace.gutter,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AtodeColors.ink,
        contentTextStyle: textTheme.bodyLarge?.copyWith(
          color: AtodeColors.white,
        ),
        // Messages that need action stay until dismissed (WCAG 2.2.1).
        // That is set where each one is shown, from block 9.
        behavior: SnackBarBehavior.floating,
      ),
      extensions: const [AtodeExtras.light],
    );
  }

  static TextTheme _textTheme() {
    const ink = AtodeColors.text;
    const muted = AtodeColors.textMuted;
    return const TextTheme(
      // "18:00" style big times
      displaySmall: TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 1.15,
        color: ink,
      ),
      // Welcome, How it works
      headlineLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.15,
        color: ink,
      ),
      // Every other page title, ticket time
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: ink,
      ),
      // Card titles
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: ink,
      ),
      // Section headings
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: ink,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: ink,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: ink,
      ),
      bodyMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: ink,
      ),
      // The smallest text allowed
      bodySmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: muted,
      ),
      // Buttons
      labelLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: ink,
      ),
      // Step labels, chips
      labelMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: muted,
      ),
    );
  }
}

/// Colours the Material colour scheme has no place for.
@immutable
class AtodeExtras extends ThemeExtension<AtodeExtras> {
  const AtodeExtras({
    required this.help,
    required this.onHelp,
    required this.mutedOnTinted,
    required this.notes,
  });

  static const light = AtodeExtras(
    help: AtodeColors.help,
    onHelp: AtodeColors.onHelp,
    mutedOnTinted: AtodeColors.mutedOnLilac,
    notes: AtodeColors.notes,
  );

  /// "I need help now"
  final Color help;
  final Color onHelp;

  /// Small text on lilac surfaces
  final Color mutedOnTinted;

  /// Review list sticky notes, used in turn
  final List<Color> notes;

  static AtodeExtras of(BuildContext context) =>
      Theme.of(context).extension<AtodeExtras>() ?? light;

  @override
  AtodeExtras copyWith({
    Color? help,
    Color? onHelp,
    Color? mutedOnTinted,
    List<Color>? notes,
  }) => AtodeExtras(
    help: help ?? this.help,
    onHelp: onHelp ?? this.onHelp,
    mutedOnTinted: mutedOnTinted ?? this.mutedOnTinted,
    notes: notes ?? this.notes,
  );

  @override
  AtodeExtras lerp(AtodeExtras? other, double t) => this;
}

/// Uses [motion] for screen changes, or none at all when the phone's
/// "remove animations" setting is on.
class ReducedMotionTransitions extends PageTransitionsBuilder {
  const ReducedMotionTransitions(this.motion);

  final PageTransitionsBuilder motion;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return motion.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
