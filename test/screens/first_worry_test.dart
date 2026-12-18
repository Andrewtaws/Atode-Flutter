import 'package:atode/app.dart';
import 'package:atode/data/atode_store.dart';
import 'package:atode/data/models.dart';
import 'package:atode/router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

Finder button(String label) => find.widgetWithText(FilledButton, label);

void main() {
  late AtodeStore store;
  late DateTime now;

  Future<void> open(WidgetTester tester, [String? at]) async {
    await tester.pumpWidget(
      AtodeApp(store: store, initialLocation: at ?? Routes.firstWorry),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    now = DateTime(2026, 12, 22, 9, 30);
    store = AtodeStore.inMemory(clock: () => now);
  });

  group('What’s on your mind right now?', () {
    testWidgets('shows step 2, five topics and the park button', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Step 2 of 2'), findsOneWidget);
      for (final topic in Topic.values) {
        expect(find.text(topic.label), findsOneWidget);
      }
      expect(find.text('A few words (optional)'), findsOneWidget);
      await scrollTo(tester, button('Park it till 6pm'));
    });

    testWidgets('the button follows the chosen worry time', (tester) async {
      await store.setWorryTime(WorryTime.eightPm);
      await open(tester);
      await scrollTo(tester, button('Park it till 8pm'));
      expect(button('Park it till 8pm'), findsOneWidget);
    });

    testWidgets('with nothing picked, it says what to do in words', (
      tester,
    ) async {
      await open(tester);
      await tapVisible(tester, button('Park it till 6pm'));
      expect(find.text('Pick a topic or add a few words'), findsOneWidget);
      expect(store.worries, isEmpty);

      await tapVisible(tester, find.text('Money'));
      expect(find.text('Pick a topic or add a few words'), findsNothing);
    });

    testWidgets('words alone are parked as "Something else"', (tester) async {
      await open(tester);
      await tester.enterText(find.byType(TextField), 'The boiler noise');
      await tapVisible(tester, button('Park it till 6pm'));
      expect(store.worries.single.topic, Topic.other);
      expect(store.worries.single.words, 'The boiler noise');
    });

    testWidgets('parking saves, finishes onboarding and shows the ticket', (
      tester,
    ) async {
      await open(tester);
      await tapVisible(tester, find.text('My work'));
      await tester.enterText(find.byType(TextField), 'Meeting tomorrow');
      await tapVisible(tester, button('Park it till 6pm'));

      expect(store.onboarded, isTrue);
      expect(store.worries.single.topic, Topic.work);
      expect(find.text('That’s how Atode works'), findsOneWidget);
      expect(find.text('TICKET NO. 1'), findsOneWidget);
      expect(find.text('My work'), findsOneWidget);
    });

    testWidgets('skip finishes onboarding with nothing parked', (tester) async {
      await open(tester);
      await tapVisible(
        tester,
        find.text('Nothing right now, skip', findRichText: true),
      );
      expect(store.onboarded, isTrue);
      expect(store.worries, isEmpty);
      expect(find.text('Welcome back'), findsOneWidget);
    });
  });

  group('Ticket', () {
    Future<void> parkWork(WidgetTester tester) async {
      await open(tester);
      await tapVisible(tester, find.text('My work'));
      await tapVisible(tester, button('Park it till 6pm'));
    }

    testWidgets('Undo removes the worry and goes back to the form', (
      tester,
    ) async {
      await parkWork(tester);
      await tapVisible(tester, find.widgetWithText(TextButton, 'Undo'));
      expect(store.worries, isEmpty);
      expect(find.text('What’s on your mind right now?'), findsOneWidget);
    });

    testWidgets('Edit my thought changes the same ticket', (tester) async {
      await parkWork(tester);
      await tapVisible(
        tester,
        find.widgetWithText(TextButton, 'Edit my thought'),
      );
      expect(find.text('Step 2 of 2'), findsNothing);
      await tapVisible(tester, find.text('Someone in my life'));
      await tapVisible(tester, button('Save changes'));

      expect(store.worries.single.ticket, 1);
      expect(store.worries.single.topic, Topic.someone);
      expect(find.text('That’s how Atode works'), findsOneWidget);
      expect(find.text('Someone in my life'), findsOneWidget);
    });

    testWidgets('a "back to your day" choice or Done goes Home', (
      tester,
    ) async {
      await parkWork(tester);
      await tapVisible(tester, find.text('A short walk'));
      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('after worry time, the ticket says tomorrow', (tester) async {
      now = DateTime(2026, 12, 22, 21);
      await parkWork(tester);
      expect(find.text('Collect at 6pm tomorrow'), findsOneWidget);
    });

    testWidgets('parking is announced to screen readers', (tester) async {
      await parkWork(tester);
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        contains('Parked till 6pm.'),
      );
    });
  });
}
