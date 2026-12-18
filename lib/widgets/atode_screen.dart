import 'package:flutter/semantics.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'buttons.dart';

/// The frame every Atode screen sits in.
///
/// - The screen's title is its heading, and is the route's name, so
///   TalkBack and VoiceOver announce it when the screen opens
///   (WCAG 2.4.2, 2.4.6).
/// - Reading order is: heading, help button, back link, content, then the
///   main button (WCAG 2.4.3). The wordmark is decorative.
/// - "I need help now" sits in the same place on every screen
///   (WCAG 3.2.6).
/// - Content scrolls, so nothing is cut off at large text sizes or in
///   landscape (WCAG 1.3.4, 1.4.4, 1.4.10). The main button sits at the
///   bottom when there is room, and after the content when there isn't.
class AtodeScreen extends StatelessWidget {
  const AtodeScreen({
    super.key,
    required this.title,
    required this.children,
    this.aboveTitle = const [],
    this.bottom = const [],
    this.showBack = false,
    this.showHelp = true,
    this.largeTitle = false,
    this.onHelp,
  });

  final String title;

  /// Shown above the title, such as an illustration or "Step 1 of 2".
  /// Read after the title.
  final List<Widget> aboveTitle;
  final List<Widget> children;

  /// The main button and anything under it, kept at the bottom.
  final List<Widget> bottom;
  final bool showBack;
  final bool showHelp;

  /// The bigger title used on Welcome and How it works.
  final bool largeTitle;

  /// What "I need help now" does here. Opens the support screen if unset.
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const side = AtodeSpace.gutter;
    return Scaffold(
      body: SafeArea(
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: title,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(side, 16, side, 0),
                // One box, not a lazy list, so every part of the screen is
                // always there for screen readers.
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runSpacing: AtodeSpace.sm,
                        children: [
                          const Wordmark(),
                          if (showHelp)
                            Semantics(
                              sortKey: const OrdinalSortKey(1),
                              child: HelpButton(onPressed: onHelp),
                            ),
                        ],
                      ),
                      const SizedBox(height: AtodeSpace.md),
                      if (showBack)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Semantics(
                            sortKey: const OrdinalSortKey(2),
                            child: const BackLink(),
                          ),
                        ),
                      if (aboveTitle.isNotEmpty)
                        Semantics(
                          sortKey: const OrdinalSortKey(3),
                          explicitChildNodes: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: aboveTitle,
                          ),
                        ),
                      Semantics(
                        sortKey: const OrdinalSortKey(0),
                        header: true,
                        child: Text(
                          title,
                          style: largeTitle
                              ? textTheme.headlineLarge
                              : textTheme.headlineMedium,
                        ),
                      ),
                      const SizedBox(height: AtodeSpace.md),
                      Semantics(
                        sortKey: const OrdinalSortKey(4),
                        explicitChildNodes: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: children,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    side,
                    AtodeSpace.lg,
                    side,
                    AtodeSpace.gutter,
                  ),
                  child: Semantics(
                    sortKey: const OrdinalSortKey(5),
                    explicitChildNodes: true,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: bottom,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The Atode wordmark. Decorative: every screen has its own heading.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.asset(
        'assets/brand/atode-wordmark.svg',
        width: 67,
        height: 18,
        colorFilter: const ColorFilter.mode(AtodeColors.ink, BlendMode.srcIn),
      ),
    );
  }
}
