import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import 'buttons.dart';

/// The frame every Atode screen sits in.
///
/// - The screen's title is its heading, and is the route's name, so
///   TalkBack and VoiceOver announce it when the screen opens
///   (WCAG 2.4.2, 2.4.6).
/// - The heading comes first in reading order, then the help button, then
///   the content, so focus order matches what people see (WCAG 2.4.3).
/// - "I need help now" sits in the same place on every screen
///   (WCAG 3.2.6).
/// - Content scrolls, so nothing is cut off at large text sizes or in
///   landscape (WCAG 1.3.4, 1.4.4, 1.4.10).
class AtodeScreen extends StatelessWidget {
  const AtodeScreen({
    super.key,
    required this.title,
    required this.children,
    this.showBack = false,
    this.showHelp = true,
    this.onHelp,
  });

  final String title;
  final List<Widget> children;
  final bool showBack;
  final bool showHelp;

  /// What "I need help now" does here. Opens the support screen if unset.
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: title,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showHelp)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Semantics(
                      sortKey: const OrdinalSortKey(1),
                      child: HelpButton(onPressed: onHelp),
                    ),
                  ),
                if (showBack)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Semantics(
                      sortKey: const OrdinalSortKey(2),
                      child: const BackLink(),
                    ),
                  ),
                const SizedBox(height: 8),
                Semantics(
                  sortKey: const OrdinalSortKey(0),
                  header: true,
                  child: Text(title, style: textTheme.headlineMedium),
                ),
                const SizedBox(height: 16),
                Semantics(
                  sortKey: const OrdinalSortKey(3),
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
      ),
    );
  }
}
