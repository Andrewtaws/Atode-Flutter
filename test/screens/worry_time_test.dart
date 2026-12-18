import 'package:atode/app.dart';
import 'package:atode/data/atode_store.dart';
import 'package:atode/data/models.dart';
import 'package:atode/router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 200);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Scrolls to the main button and checks its label.
Future<void> expectButton(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.scrollUntilVisible(button, 200);
  expect(button, findsOneWidget);
}

void main() {
  late AtodeStore store;

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      AtodeApp(store: store, initialLocation: Routes.worryTime),
    );
    await tester.pumpAndSettle();
  }

  setUp(() => store = AtodeStore.inMemory());

  testWidgets('starts on 6pm with the reminder on', (tester) async {
    await open(tester);
    expect(find.text('Step 1 of 2'), findsOneWidget);
    expect(find.text('Remind me at 6pm'), findsOneWidget);
    await expectButton(tester, 'Use 6pm');
    expect(find.text('Change time'), findsNothing);
  });

  testWidgets('8pm updates the button and the reminder line', (tester) async {
    await open(tester);
    await tapVisible(tester, find.text('After dinner · 8pm'));
    expect(find.text('Remind me at 8pm'), findsOneWidget);
    await expectButton(tester, 'Use 8pm');
  });

  testWidgets('choosing "Pick another time" does not open a dialog by '
      'itself', (tester) async {
    await open(tester);
    await tapVisible(tester, find.text('Pick another time'));
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Change time'), findsOneWidget);
    await expectButton(tester, 'Use 7pm');
  });

  testWidgets('another time can be typed in the time picker', (tester) async {
    await open(tester);
    await tapVisible(tester, find.text('Pick another time'));
    await tapVisible(tester, find.text('Change time'));

    expect(find.text('Your worry time'), findsOneWidget);
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2), reason: 'opens in typing mode');
    await tester.enterText(fields.at(0), '5');
    await tester.enterText(fields.at(1), '30');
    await tester.tap(find.text('PM'));
    await tester.tap(find.text('Use this time'));
    await tester.pumpAndSettle();

    await expectButton(tester, 'Use 5:30pm');
  });

  testWidgets('Use saves the time and reminder, then asks for a worry', (
    tester,
  ) async {
    await open(tester);
    await tapVisible(tester, find.text('After dinner · 8pm'));
    await tapVisible(tester, find.text('Remind me at 8pm'));
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Use 8pm'));

    expect(store.worryTime, WorryTime.eightPm);
    expect(store.reminderOn, isFalse);
    expect(find.text('What’s on your mind right now?'), findsOneWidget);
  });

  testWidgets('coming back shows the saved choice', (tester) async {
    await store.setWorryTime(const WorryTime(21, 15));
    await store.setReminder(false);
    await open(tester);
    expect(find.text('Your time: 9:15pm', findRichText: true), findsOneWidget);
    await expectButton(tester, 'Use 9:15pm');
    final toggle = tester.widget<Switch>(find.byType(Switch));
    expect(toggle.value, isFalse);
  });

  testWidgets('"Change time" says the current time to screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    await tapVisible(tester, find.text('Pick another time'));
    expect(
      find.semantics.byPredicate(
        (node) => node.label == 'Change time, now 7pm',
      ),
      findsOne,
    );
    handle.dispose();
  });
}
