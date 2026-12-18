import 'package:atode/app.dart';
import 'package:atode/data/atode_store.dart';
import 'package:atode/data/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  late AtodeStore store;

  setUp(() async {
    store = AtodeStore.inMemory(clock: () => DateTime(2026, 12, 22, 11));
    await store.completeOnboarding();
  });

  Future<void> openHome(WidgetTester tester) async {
    await tester.pumpWidget(AtodeApp(store: store));
    await tester.pumpAndSettle();
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Add a new worry'),
    );
  }

  testWidgets('a second worry takes three taps from Home', (tester) async {
    await store.park(Topic.work);
    await openHome(tester);
    await tapVisible(tester, find.text('My health'));
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Park it till 6pm'),
    );

    expect(store.parked.map((w) => w.topic), [Topic.work, Topic.health]);
    expect(find.text('It’s parked'), findsOneWidget);
    expect(find.text('TICKET NO. 2'), findsOneWidget);
    expect(
      find.text('Next time a worry pops up, open Atode and tap. That’s all.'),
      findsNothing,
    );
  });

  testWidgets('Done returns Home, with the new count', (tester) async {
    await openHome(tester);
    await tapVisible(tester, find.text('Money'));
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Park it till 6pm'),
    );
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Done'));
    expect(find.text('Welcome back'), findsOneWidget);
    await scrollTo(
      tester,
      find.text('Review worries early (1 parked)', findRichText: true),
    );
  });

  testWidgets('Undo after Quick add goes back to Quick add', (tester) async {
    await openHome(tester);
    await tapVisible(tester, find.text('Money'));
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Park it till 6pm'),
    );
    await tapVisible(tester, find.widgetWithText(TextButton, 'Undo'));
    expect(store.worries, isEmpty);
    expect(find.text('What’s on your mind?'), findsOneWidget);
  });

  testWidgets('Back from Quick add returns Home', (tester) async {
    await openHome(tester);
    await tapVisible(tester, find.text('Back'));
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
