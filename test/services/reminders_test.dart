import 'package:atode/app.dart';
import 'package:atode/data/atode_store.dart';
import 'package:atode/data/models.dart';
import 'package:atode/router.dart';
import 'package:atode/services/reminder_plan.dart';
import 'package:atode/services/reminders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  late DateTime now;
  late AtodeStore store;

  setUp(() async {
    now = DateTime(2026, 12, 22, 9, 30);
    store = AtodeStore.inMemory(clock: () => now);
    await store.completeOnboarding();
  });

  group('wording', () {
    final all = [...ReminderCopy.daily, ReminderCopy.carried];

    test('never mentions worries, and has no exclamation marks', () {
      for (final (title, body) in all) {
        final text = '$title $body'.toLowerCase();
        expect(text, isNot(contains('worr')));
        expect(text, isNot(contains('!')));
        expect(text, isNot(contains('missed')));
      }
    });

    test('titles fit on a lock screen, even at 12:30pm', () {
      const longest = WorryTime(12, 30);
      for (var d = 0; d < 7; d++) {
        final w = reminderWording(DateTime(2026, 12, 22 + d), longest);
        expect(
          w.title.length,
          lessThanOrEqualTo(ReminderCopy.maxTitleLength),
          reason: w.title,
        );
        expect(w.title, isNot(contains('{time}')));
      }
    });

    test('changes each day, and is the same all day', () {
      final a = reminderWording(DateTime(2026, 12, 22, 9), WorryTime.sixPm);
      final b = reminderWording(DateTime(2026, 12, 22, 23), WorryTime.sixPm);
      final c = reminderWording(DateTime(2026, 12, 23), WorryTime.sixPm);
      expect(a, b);
      expect(a, isNot(c));
    });
  });

  group('next reminder', () {
    test('none before onboarding is done', () async {
      final fresh = AtodeStore.inMemory(clock: () => now);
      await fresh.park(Topic.work);
      expect(nextReminder(fresh), isNull);
    });

    test('none with nothing parked', () {
      expect(nextReminder(store), isNull);
    });

    test('none with the reminder off', () async {
      await store.park(Topic.work);
      await store.setReminder(false);
      expect(nextReminder(store), isNull);
    });

    test('today at worry time for a worry parked this morning', () async {
      await store.park(Topic.work, words: 'The deadline');
      final next = nextReminder(store)!;
      expect(next.at, DateTime(2026, 12, 22, 18));
      expect(next.title, isNot(contains('deadline')));
      expect(next.body, isNot(contains('deadline')));
    });

    test('tomorrow for a worry parked after worry time', () async {
      now = DateTime(2026, 12, 22, 21);
      await store.park(Topic.money);
      expect(nextReminder(store)!.at, DateTime(2026, 12, 23, 18));
    });

    test('follows a changed worry time', () async {
      await store.park(Topic.money);
      await store.setWorryTime(const WorryTime(20, 30));
      final next = nextReminder(store)!;
      expect(next.at, DateTime(2026, 12, 22, 20, 30));
    });

    test('"Not today" moves it to tomorrow', () async {
      now = DateTime(2026, 12, 21, 12);
      await store.park(Topic.work);
      now = DateTime(2026, 12, 22, 19);
      await store.notToday();
      expect(nextReminder(store)!.at, DateTime(2026, 12, 23, 18));
    });

    test('"park it again" waits till tomorrow', () async {
      now = DateTime(2026, 12, 21, 12);
      final w = await store.park(Topic.work);
      now = DateTime(2026, 12, 22, 18, 5);
      await store.parkAgain(w.ticket);
      expect(nextReminder(store)!.at, DateTime(2026, 12, 23, 18));
    });

    test('a worry waiting since before yesterday gets gentler words', () async {
      now = DateTime(2026, 12, 20, 12);
      await store.park(Topic.work);
      now = DateTime(2026, 12, 22, 9);
      final next = nextReminder(store)!;
      expect(next.title, ReminderCopy.carried.$1);
    });

    test('none once everything is reviewed', () async {
      final w = await store.park(Topic.work);
      await store.review(w.ticket, Outcome.faded);
      expect(nextReminder(store), isNull);
    });
  });

  group('scheduling', () {
    late NoNotifications phone;
    late Reminders reminders;

    setUp(() async {
      phone = NoNotifications();
      reminders = Reminders(store, phone);
      await reminders.start();
    });

    test('schedules on park, and cancels once reviewed', () async {
      final w = await store.park(Topic.work);
      await pumpEventQueue();
      expect(phone.log.last?.at, DateTime(2026, 12, 22, 18));
      await store.review(w.ticket, Outcome.canAct);
      await pumpEventQueue();
      expect(phone.log.last, isNull);
    });

    test('does not reschedule when nothing changed', () async {
      await store.park(Topic.work);
      await pumpEventQueue();
      final count = phone.log.length;
      await store.park(Topic.money);
      await pumpEventQueue();
      expect(phone.log.length, count);
    });

    test('blocked notifications schedule nothing', () async {
      phone.allow = false;
      await reminders.askPermission();
      await store.park(Topic.work);
      await pumpEventQueue();
      expect(reminders.blocked, isTrue);
      expect(reminders.scheduled, isNull);
    });
  });

  group('in the app', () {
    late NoNotifications phone;
    late Reminders reminders;

    Future<void> open(WidgetTester tester, String at) async {
      await reminders.start();
      await tester.pumpWidget(
        AtodeApp(store: store, reminders: reminders, initialLocation: at),
      );
      await tester.pumpAndSettle();
    }

    setUp(() {
      phone = NoNotifications();
      reminders = Reminders(store, phone);
    });

    testWidgets('onboarding asks for notifications when Use is tapped', (
      tester,
    ) async {
      await open(tester, Routes.worryTime);
      expect(phone.asked, 0);
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Use 6pm'));
      expect(phone.asked, 1);
    });

    testWidgets('onboarding does not ask with the reminder off', (
      tester,
    ) async {
      await open(tester, Routes.worryTime);
      await tapVisible(tester, find.text('Remind me at 6pm'));
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Use 6pm'));
      expect(phone.asked, 0);
    });

    testWidgets('Home says when the reminder can only show in Atode', (
      tester,
    ) async {
      phone.allow = false;
      await open(tester, Routes.home);
      expect(find.text('Reminder on, in Atode only'), findsOneWidget);
      expect(
        find.textContaining('Notifications are off for Atode'),
        findsOneWidget,
      );
    });

    testWidgets('tapping the reminder opens the review, Home behind it', (
      tester,
    ) async {
      await open(tester, Routes.home);
      phone.tap();
      await tester.pumpAndSettle();
      expect(find.text('Review worries'), findsOneWidget);
      await tapVisible(tester, find.text('Back'));
      expect(find.text('Add a new worry'), findsOneWidget);
    });
  });
}
