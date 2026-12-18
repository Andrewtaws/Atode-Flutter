import 'package:atode/app.dart';
import 'package:atode/data/atode_store.dart';
import 'package:atode/data/models.dart';
import 'package:atode/router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  late AtodeStore store;
  late DateTime now;

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      AtodeApp(store: store, initialLocation: Routes.home),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    now = DateTime(2026, 12, 22, 9, 30);
    store = AtodeStore.inMemory(clock: () => now);
  });

  testWidgets('shows the worry time and reminder state', (tester) async {
    await store.setWorryTime(WorryTime.eightPm);
    await store.setReminder(false);
    await open(tester);
    expect(find.text('Your worry time is 8pm today.'), findsOneWidget);
    expect(find.text('8pm'), findsOneWidget);
    expect(find.text('Reminder off'), findsOneWidget);
  });

  testWidgets('the worry time card reads as one item', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    expect(
      tester.getSemantics(find.text('6pm')).label,
      'Worry time\n6pm\nReminder on',
    );
    handle.dispose();
  });

  testWidgets('Add a new worry opens Quick add', (tester) async {
    await open(tester);
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Add a new worry'),
    );
    expect(find.text('What’s on your mind?'), findsWidgets);
    expect(find.text('Welcome back'), findsNothing);
  });

  testWidgets('with worries parked, offers to review early', (tester) async {
    await store.park(Topic.money);
    await store.park(Topic.work);
    await open(tester);
    await tapVisible(
      tester,
      find.text('Review worries early (2 parked)', findRichText: true),
    );
    expect(find.text('Review worries'), findsOneWidget);
  });

  testWidgets('no ready card before worry time', (tester) async {
    await store.park(Topic.money);
    await open(tester);
    expect(find.text('Your worries are ready to collect'), findsNothing);
  });

  testWidgets('after worry time, waiting worries get a ready card', (
    tester,
  ) async {
    await store.park(Topic.money);
    now = DateTime(2026, 12, 22, 18, 30);
    await open(tester);
    expect(find.text('Your worries are ready to collect'), findsOneWidget);
    expect(find.text('1 worry waiting'), findsOneWidget);

    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Look at my worries'),
    );
    expect(find.text('Review worries'), findsOneWidget);
  });

  testWidgets('"Not today" hides the ready card until tomorrow', (
    tester,
  ) async {
    await store.park(Topic.money);
    now = DateTime(2026, 12, 22, 18, 30);
    await open(tester);
    await tapVisible(tester, find.text('Not today'));
    expect(find.text('Your worries are ready to collect'), findsNothing);
    expect(store.saidNotToday, isTrue);

    now = DateTime(2026, 12, 23, 18, 30);
    expect(store.saidNotToday, isFalse);
  });

  testWidgets('meets tap target, label and contrast guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await store.park(Topic.money);
    now = DateTime(2026, 12, 22, 18, 30);
    await open(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
