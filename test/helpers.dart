import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The screen's own scroll view (text fields have scroll views inside).
final pageScroll = find.byType(Scrollable).first;

/// Scrolls [finder] into view on the current screen.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 200, scrollable: pageScroll);
  await tester.pumpAndSettle();
}

/// Scrolls [finder] into view, then taps it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await scrollTo(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
