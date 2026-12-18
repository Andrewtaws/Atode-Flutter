import 'package:atode/app.dart';
import 'package:atode/router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const titles = {
  Routes.welcome: 'Welcome to Atode',
  Routes.howItWorks: 'How it works',
  Routes.worryTime: 'When should you collect your worries?',
  Routes.firstWorry: 'What’s on your mind right now?',
  Routes.ticket: 'That’s how Atode works',
  Routes.home: 'Welcome back',
  Routes.quickAdd: 'What’s on your mind?',
  Routes.review: 'Review worries',
  Routes.reviewStillAffects: 'Does this still affect you?',
  Routes.reviewWhatCanBeDone: 'What can be done about this worry?',
  Routes.reviewDone: 'This has been updated',
  Routes.help: 'You don’t have to carry this alone',
};

void main() {
  testWidgets('opens on Welcome', (tester) async {
    await tester.pumpWidget(AtodeApp());
    expect(find.text('Welcome to Atode'), findsOneWidget);
  });

  for (final MapEntry(key: route, value: title) in titles.entries) {
    group(title, () {
      testWidgets('heading is a heading and names the screen', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(AtodeApp(initialLocation: route));
        await tester.pumpAndSettle();

        expect(
          tester.getSemantics(find.text(title)),
          matchesSemantics(label: title, isHeader: true),
        );
        expect(
          find.semantics.byPredicate(
            (node) =>
                node.getSemanticsData().flagsCollection.namesRoute &&
                node.label == title,
          ),
          findsOne,
        );
        handle.dispose();
      });

      testWidgets('shows "I need help now"', (tester) async {
        await tester.pumpWidget(AtodeApp(initialLocation: route));
        await tester.pumpAndSettle();
        expect(find.text('I need help now'), findsOneWidget);
      });

      testWidgets('meets tap target, label and contrast guidelines', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(AtodeApp(initialLocation: route));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });

      testWidgets('fits in landscape at 200% text with nothing cut off', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(800, 360);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpWidget(AtodeApp(initialLocation: route));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('onboarding leads through to Home', (tester) async {
    await tester.pumpWidget(AtodeApp());
    for (final step in [
      'Get started',
      'Get started',
      'Use 6pm',
      'My work',
      'Park it till 6pm',
      'Done',
    ]) {
      final button = step == 'My work'
          ? find.text(step)
          : find.widgetWithText(FilledButton, step);
      await scrollTo(tester, button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('"I need help now" opens help, and Back returns', (tester) async {
    await tester.pumpWidget(AtodeApp(initialLocation: Routes.home));
    await tester.tap(find.text('I need help now'));
    await tester.pumpAndSettle();
    expect(find.text('You don’t have to carry this alone'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('a review answered "No" reaches the updated screen', (
    tester,
  ) async {
    await tester.pumpWidget(AtodeApp(initialLocation: Routes.home));
    await tester.tap(find.text('Review worries early'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open a worry'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(find.text('This has been updated'), findsOneWidget);
  });
}
