import 'package:atode/app.dart';
import 'package:atode/data/atode_store.dart';
import 'package:atode/data/models.dart';
import 'package:atode/router.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  late AtodeStore store;
  late DateTime now;

  Future<void> open(WidgetTester tester, String at) async {
    await tester.pumpWidget(AtodeApp(store: store, initialLocation: at));
    await tester.pumpAndSettle();
  }

  setUp(() async {
    now = DateTime(2026, 12, 22, 9, 30);
    store = AtodeStore.inMemory(clock: () => now);
    await store.completeOnboarding();
  });

  final copy = {
    'faded': 'Many worries fade',
    'canAct': 'You’ve spotted something you can do.',
    'cantControl': 'You can let this one go for now.',
    'again': 'It’s parked again. Atode will hold it till 6pm tomorrow.',
  };
  for (final MapEntry(key: outcome, value: text) in copy.entries) {
    testWidgets('"$outcome" gets its own words and ideas to refocus', (
      tester,
    ) async {
      await open(tester, Routes.reviewDoneWith(outcome));
      expect(find.text('Saved.'), findsOneWidget);
      expect(find.textContaining(text), findsOneWidget);
      expect(find.text('Want something else to focus on?'), findsOneWidget);
      expect(find.textContaining('Take 5 slow breaths'), findsOneWidget);
    });
  }

  testWidgets('Done goes Home when nothing else is waiting', (tester) async {
    await open(tester, Routes.reviewDoneWith('faded'));
    await tapVisible(tester, find.text('Done'));
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('a whole review, two worries, ends at Home', (tester) async {
    await store.park(Topic.money);
    await store.park(Topic.work, words: 'Big meeting');
    now = DateTime(2026, 12, 22, 18, 5);
    await open(tester, Routes.home);
    await tapVisible(tester, find.text('Look at my worries'));
    await tapVisible(tester, find.text('Money worries'));
    await tapVisible(tester, find.text('No'));
    await tapVisible(tester, find.text('See my other worries'));
    expect(find.text('Review worries'), findsOneWidget);
    expect(find.text('Money worries'), findsNothing);
    await tapVisible(tester, find.text('Work related'));
    await tapVisible(tester, find.text('Yes'));
    await tapVisible(tester, find.text('Not now, review tomorrow'));
    await tapVisible(tester, find.text('Update my thought'));
    await tapVisible(tester, find.text('Done'));
    expect(find.text('Welcome back'), findsOneWidget);
    expect(store.parked, hasLength(1));
  });

  testWidgets('a past worry shows what was decided and the note', (
    tester,
  ) async {
    final w = await store.park(Topic.health, words: 'Test results');
    now = DateTime(2026, 12, 22, 18, 10);
    await store.review(w.ticket, Outcome.canAct, note: 'Call the GP');
    await open(tester, '${Routes.review}?tab=past');
    await tapVisible(tester, find.text('Health related'));
    expect(find.text('Past worry'), findsOneWidget);
    expect(find.text('Test results'), findsOneWidget);
    expect(
      find.text('Added 9:30am today · Reviewed 6:10pm today'),
      findsOneWidget,
    );
    expect(find.text('I can do something'), findsOneWidget);
    expect(find.text('Call the GP'), findsOneWidget);
  });

  testWidgets('a past worry with no note says so', (tester) async {
    final w = await store.park(Topic.work);
    await store.review(w.ticket, Outcome.faded);
    await open(tester, Routes.pastWorry(w.ticket));
    expect(find.text('You didn’t add a note to this one.'), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    for (final screen in ['done', 'past']) {
      testWidgets('$screen meets tap target, label and contrast guidelines '
          'at ${scale}x text', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final handle = tester.ensureSemantics();
        final w = await store.park(Topic.health, words: 'Test results');
        await store.review(w.ticket, Outcome.canAct, note: 'Call the GP');
        await open(
          tester,
          screen == 'done'
              ? Routes.reviewDoneWith('canAct')
              : Routes.pastWorry(w.ticket),
        );
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  }
}
