import 'package:atode/app.dart';
import 'package:atode/data/atode_store.dart';
import 'package:atode/data/models.dart';
import 'package:atode/router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  late AtodeStore store;
  late DateTime now;
  late Worry worry;

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      AtodeApp(store: store, initialLocation: Routes.review),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Money worries'));
  }

  setUp(() async {
    now = DateTime(2026, 12, 22, 9, 30);
    store = AtodeStore.inMemory(clock: () => now);
    await store.completeOnboarding();
    worry = await store.park(Topic.money, words: 'The car repair');
    now = DateTime(2026, 12, 22, 18, 5);
  });

  testWidgets('step 1 shows the worry and asks if it still affects you', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Step 1 of 2'), findsOneWidget);
    expect(find.text('Money'), findsOneWidget);
    expect(find.text('The car repair'), findsOneWidget);
    expect(find.text('Does this still affect you?'), findsOneWidget);
  });

  testWidgets('a worry with no words says so', (tester) async {
    await store.edit(worry.ticket, topic: Topic.money);
    await open(tester);
    expect(find.text('No words added.'), findsOneWidget);
  });

  testWidgets('"No" saves it as faded and Back can’t reopen it', (
    tester,
  ) async {
    await open(tester);
    await tapVisible(tester, find.text('No'));
    expect(find.text('This has been updated'), findsOneWidget);
    expect(store.byTicket(worry.ticket)!.outcome, Outcome.faded);
    expect(store.parked, isEmpty);
  });

  testWidgets('"See all" goes back to the list', (tester) async {
    await open(tester);
    await tapVisible(tester, find.text('See all'));
    expect(find.text('Review worries'), findsOneWidget);
  });

  testWidgets('"Yes" asks what can be done', (tester) async {
    await open(tester);
    await tapVisible(tester, find.text('Yes'));
    expect(find.text('Step 2 of 2'), findsOneWidget);
    expect(find.text('What can be done about this worry?'), findsOneWidget);
  });

  testWidgets('saving with no choice says what to do, in words', (
    tester,
  ) async {
    await open(tester);
    await tapVisible(tester, find.text('Yes'));
    await tapVisible(tester, find.text('Update my thought'));
    expect(find.text('Pick the one that fits best'), findsOneWidget);
    expect(store.parked, hasLength(1));
    await tapVisible(tester, find.text('I can do something'));
    expect(find.text('Pick the one that fits best'), findsNothing);
  });

  testWidgets('"I can do something" keeps the note', (tester) async {
    await open(tester);
    await tapVisible(tester, find.text('Yes'));
    await tapVisible(tester, find.text('I can do something'));
    await scrollTo(tester, find.byType(TextField));
    await tester.enterText(find.byType(TextField), ' Ask for a quote ');
    await tapVisible(tester, find.text('Update my thought'));
    expect(find.text('This has been updated'), findsOneWidget);
    final saved = store.byTicket(worry.ticket)!;
    expect(saved.outcome, Outcome.canAct);
    expect(saved.note, 'Ask for a quote');
  });

  testWidgets('"Not now, review tomorrow" parks it till tomorrow', (
    tester,
  ) async {
    await open(tester);
    await tapVisible(tester, find.text('Yes'));
    await tapVisible(tester, find.text('Not now, review tomorrow'));
    await tapVisible(tester, find.text('Update my thought'));
    final saved = store.byTicket(worry.ticket)!;
    expect(saved.isParked, isTrue);
    expect(saved.waitUntil, DateTime(2026, 12, 23, 18));
  });

  testWidgets('after saving, Back goes to the list, not the review', (
    tester,
  ) async {
    await open(tester);
    await tapVisible(tester, find.text('Yes'));
    await tapVisible(tester, find.text('I can’t control this'));
    await tapVisible(tester, find.text('Update my thought'));
    final router = GoRouter.of(
      tester.element(find.text('This has been updated')),
    );
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('Review worries'), findsOneWidget);
  });

  testWidgets('a reviewed worry can’t be reviewed again', (tester) async {
    await store.review(worry.ticket, Outcome.faded);
    await tester.pumpWidget(
      AtodeApp(store: store, initialLocation: Routes.reviewWorry(worry.ticket)),
    );
    await tester.pumpAndSettle();
    expect(find.text('This worry has already been reviewed.'), findsOneWidget);
  });

  testWidgets('"I’ll look at these tomorrow" goes Home', (tester) async {
    await open(tester);
    await tapVisible(tester, find.text('I’ll look at these tomorrow'));
    expect(find.text('Welcome back'), findsOneWidget);
    expect(store.saidNotToday, isTrue);
  });

  for (final scale in [1.0, 2.0]) {
    for (final step in [1, 2]) {
      testWidgets('step $step meets tap target, label and contrast '
          'guidelines at ${scale}x text', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final handle = tester.ensureSemantics();
        await open(tester);
        if (step == 2) await tapVisible(tester, find.text('Yes'));
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  }
}
