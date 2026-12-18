import 'package:atode/app.dart';
import 'package:atode/data/atode_store.dart';
import 'package:atode/data/models.dart';
import 'package:atode/data/when.dart';
import 'package:atode/router.dart';

import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  late AtodeStore store;
  late DateTime now;

  Future<void> open(WidgetTester tester, {String at = Routes.review}) async {
    await tester.pumpWidget(AtodeApp(store: store, initialLocation: at));
    await tester.pumpAndSettle();
  }

  setUp(() async {
    now = DateTime(2026, 12, 22, 9, 30);
    store = AtodeStore.inMemory(clock: () => now);
    await store.completeOnboarding();
  });

  test('times read naturally', () {
    final n = DateTime(2026, 12, 22, 18);
    expect(whenText(DateTime(2026, 12, 22, 9, 5), n), '9:05am today');
    expect(whenText(DateTime(2026, 12, 21, 14, 54), n), '2:54pm yesterday');
    expect(whenText(DateTime(2026, 11, 1, 0, 30), n), '12:30am, 1 Nov');
  });

  testWidgets('with nothing parked, says so', (tester) async {
    await open(tester);
    expect(find.text('Nothing to review right now.'), findsOneWidget);
    expect(find.text('Worries you park will show here.'), findsOneWidget);
    expect(find.text('I’ll look at these tomorrow'), findsNothing);
  });

  testWidgets('shows each parked worry as a note, oldest first', (
    tester,
  ) async {
    await store.park(Topic.money, words: 'The car repair');
    now = DateTime(2026, 12, 22, 11, 15);
    await store.park(Topic.work);
    await open(tester);
    expect(find.textContaining('You’ve parked 2 worries'), findsOneWidget);
    expect(find.text('Worry 1 · Added 9:30am today'), findsOneWidget);
    expect(find.text('Money worries'), findsOneWidget);
    expect(find.text('The car repair'), findsOneWidget);
    expect(find.text('Worry 2 · Added 11:15am today'), findsOneWidget);
    expect(find.text('Work related'), findsOneWidget);
  });

  testWidgets('a note reads as one button and opens the review', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await store.park(Topic.money, words: 'The car repair');
    await open(tester);
    final node = tester.getSemantics(find.text('Money worries'));
    expect(node.label, contains('Worry 1'));
    expect(node.label, contains('The car repair'));
    expect(node.flagsCollection.isButton, isTrue);
    await tapVisible(tester, find.text('Money worries'));
    expect(find.text('Does this still affect you?'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the tabs say which is selected', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    bool selected(String label) =>
        tester.getSemantics(find.text(label)).flagsCollection.isSelected ==
        Tristate.isTrue;
    expect(selected('Today’s worries'), isTrue);
    expect(selected('Past worries'), isFalse);
    await tapVisible(tester, find.text('Past worries'));
    expect(selected('Past worries'), isTrue);
    expect(find.text('Nothing here yet.'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('past worries show the outcome, newest first', (tester) async {
    final a = await store.park(Topic.money);
    final b = await store.park(Topic.health, words: 'Test results');
    now = DateTime(2026, 12, 22, 18, 5);
    await store.review(a.ticket, Outcome.faded);
    now = DateTime(2026, 12, 22, 18, 10);
    await store.review(b.ticket, Outcome.canAct, note: 'Call the GP');
    await open(tester, at: '${Routes.review}?tab=past');
    expect(find.text('Worry 1 · Reviewed 6:10pm today'), findsOneWidget);
    expect(find.text('I can do something · Note added'), findsOneWidget);
    expect(find.text('Doesn’t affect me now'), findsOneWidget);
    final y1 = tester.getTopLeft(find.text('Health related')).dy;
    final y2 = tester.getTopLeft(find.text('Money worries')).dy;
    expect(y1, lessThan(y2));
  });

  testWidgets('"I’ll look at these tomorrow" goes Home for today', (
    tester,
  ) async {
    now = DateTime(2026, 12, 21, 12);
    await store.park(Topic.work);
    now = DateTime(2026, 12, 22, 18, 30);
    await open(tester, at: Routes.home);
    expect(find.text('Your worries are ready to collect'), findsOneWidget);
    await tapVisible(tester, find.text('Look at my worries'));
    await tapVisible(tester, find.text('I’ll look at these tomorrow'));
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Your worries are ready to collect'), findsNothing);
    expect(store.parked, hasLength(1));
  });

  testWidgets('reads heading, then help, back and the list', (tester) async {
    final handle = tester.ensureSemantics();
    await store.park(Topic.money);
    await open(tester);
    final order = tester.semantics
        .simulatedAccessibilityTraversal()
        .map((n) => n.label)
        .where((l) => l.isNotEmpty)
        .toList();
    expect(order.first, 'Review worries');
    expect(
      order.indexOf('Back'),
      lessThan(order.indexWhere((l) => l.contains('Money worries'))),
    );
    handle.dispose();
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('meets tap target, label and contrast guidelines at '
        '${scale}x text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final handle = tester.ensureSemantics();
      for (final t in Topic.values) {
        await store.park(t, words: 'Some words about it');
      }
      await open(tester);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }
}
