import 'dart:convert';

import 'package:atode/app.dart';
import 'package:atode/data/atode_store.dart';
import 'package:atode/data/key_value_store.dart';
import 'package:atode/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MemoryStore disk;
  late DateTime now;
  AtodeStore open() => AtodeStore.withStorage(disk, clock: () => now);

  setUp(() {
    disk = MemoryStore();
    now = DateTime(2026, 12, 22, 9, 30);
  });

  group('WorryTime', () {
    test('labels match the designs', () {
      expect(WorryTime.sixPm.label, '6pm');
      expect(const WorryTime(20, 30).label, '8:30pm');
      expect(const WorryTime(12, 0).label, '12pm');
      expect(const WorryTime(0, 15).label, '12:15am');
      expect(const WorryTime(9, 5).label, '9:05am');
    });

    test('next worry time is today before it, tomorrow after it', () {
      expect(
        WorryTime.sixPm.nextAfter(DateTime(2026, 12, 22, 9)),
        DateTime(2026, 12, 22, 18),
      );
      expect(
        WorryTime.sixPm.nextAfter(DateTime(2026, 12, 22, 18)),
        DateTime(2026, 12, 23, 18),
      );
      expect(
        WorryTime.sixPm.nextAfter(DateTime(2026, 12, 31, 21)),
        DateTime(2027, 1, 1, 18),
      );
    });

    test('bad saved values fall back to 6pm', () {
      expect(WorryTime.fromJson('25:00'), WorryTime.sixPm);
      expect(WorryTime.fromJson('soon'), WorryTime.sixPm);
      expect(WorryTime.fromJson(null), WorryTime.sixPm);
      expect(WorryTime.fromJson('07:45'), const WorryTime(7, 45));
    });
  });

  test('starts empty: not onboarded, 6pm, reminder on', () {
    final store = open();
    expect(store.onboarded, isFalse);
    expect(store.worryTime, WorryTime.sixPm);
    expect(store.reminderOn, isTrue);
    expect(store.worries, isEmpty);
  });

  test('everything survives a restart', () async {
    final store = open();
    await store.setWorryTime(WorryTime.eightPm);
    await store.setReminder(false);
    await store.completeOnboarding();
    await store.park(Topic.money, words: '  Paying the bills  ');

    final reopened = open();
    expect(reopened.onboarded, isTrue);
    expect(reopened.worryTime, WorryTime.eightPm);
    expect(reopened.reminderOn, isFalse);
    expect(reopened.worries.single.topic, Topic.money);
    expect(reopened.worries.single.words, 'Paying the bills');
    expect(reopened.worries.single.parkedAt, now);
  });

  test('tickets count up and are never reused after Undo', () async {
    final store = open();
    final first = await store.park(Topic.work);
    final second = await store.park(Topic.health);
    await store.remove(second.ticket);
    final third = await store.park(Topic.other);
    expect([first.ticket, third.ticket], [1, 3]);
    expect(open().worries.map((w) => w.ticket), [1, 3]);
  });

  test('Edit changes the topic and words', () async {
    final store = open();
    final w = await store.park(Topic.work, words: 'Meeting');
    await store.edit(w.ticket, topic: Topic.someone, words: 'Talk with Sam');
    final edited = open().byTicket(w.ticket)!;
    expect(edited.topic, Topic.someone);
    expect(edited.words, 'Talk with Sam');
  });

  group('waiting worries', () {
    test('a worry parked in the morning waits for 6pm', () async {
      final store = open();
      await store.park(Topic.work);
      expect(store.waiting(DateTime(2026, 12, 22, 17, 59)), isEmpty);
      expect(store.waiting(DateTime(2026, 12, 22, 18)), hasLength(1));
      expect(store.waiting(DateTime(2026, 12, 23, 8)), hasLength(1));
    });

    test('a worry parked after 6pm waits for tomorrow', () async {
      now = DateTime(2026, 12, 22, 21);
      final store = open();
      await store.park(Topic.work);
      expect(store.waiting(DateTime(2026, 12, 22, 22)), isEmpty);
      expect(store.waiting(DateTime(2026, 12, 23, 17)), isEmpty);
      expect(store.waiting(DateTime(2026, 12, 23, 18)), hasLength(1));
    });

    test('a reviewed worry is no longer waiting', () async {
      final store = open();
      final w = await store.park(Topic.money);
      now = DateTime(2026, 12, 22, 18, 5);
      await store.review(w.ticket, Outcome.canAct, note: ' Call the bank ');
      expect(store.waiting(now), isEmpty);
      final done = open().reviewed.single;
      expect(done.outcome, Outcome.canAct);
      expect(done.note, 'Call the bank');
      expect(done.reviewedAt, now);
    });

    test('"park it again" waits till tomorrow’s worry time', () async {
      final store = open();
      final w = await store.park(Topic.health);
      now = DateTime(2026, 12, 22, 18, 10);
      await store.parkAgain(w.ticket);
      expect(store.waiting(DateTime(2026, 12, 22, 19)), isEmpty);
      expect(store.waiting(DateTime(2026, 12, 23, 17)), isEmpty);
      expect(store.waiting(DateTime(2026, 12, 23, 18)), hasLength(1));
      expect(open().byTicket(w.ticket)!.isParked, isTrue);
    });
  });

  test('nextCollection is the time shown on the ticket', () async {
    final store = open();
    expect(store.nextCollection(), DateTime(2026, 12, 22, 18));
    now = DateTime(2026, 12, 22, 19);
    expect(store.nextCollection(), DateTime(2026, 12, 23, 18));
  });

  test('clearAll deletes everything from the phone', () async {
    final store = open();
    await store.completeOnboarding();
    await store.park(Topic.work);
    await store.clearAll();
    expect(disk.values, isEmpty);
    expect(open().onboarded, isFalse);
    expect(open().worries, isEmpty);
  });

  test('damaged data does not stop the app opening', () {
    disk.values['atode.v1'] = '{not json';
    expect(open().worries, isEmpty);

    disk.values['atode.v1'] = jsonEncode({
      'onboarded': true,
      'worries': [
        {'ticket': 4, 'topic': 'money', 'parkedAt': '2026-12-20T10:00:00'},
        {'ticket': 'x'},
        'rubbish',
        {'ticket': 5, 'topic': 'unknown', 'parkedAt': '2026-12-21T10:00:00'},
      ],
    });
    final store = open();
    expect(store.onboarded, isTrue);
    expect(store.worries.map((w) => w.ticket), [4, 5]);
    expect(store.worries.last.topic, Topic.other);
  });

  test('the next ticket follows the highest saved one', () async {
    disk.values['atode.v1'] = jsonEncode({
      'lastTicket': 2,
      'worries': [
        {'ticket': 7, 'topic': 'work', 'parkedAt': '2026-12-20T10:00:00'},
      ],
    });
    final w = await open().park(Topic.work);
    expect(w.ticket, 8);
  });

  testWidgets('the app opens on Welcome, then on Home once onboarded', (
    tester,
  ) async {
    await tester.pumpWidget(AtodeApp(store: open()));
    expect(find.text('Welcome to Atode'), findsOneWidget);

    await open().completeOnboarding();
    await tester.pumpWidget(AtodeApp(store: open()));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
