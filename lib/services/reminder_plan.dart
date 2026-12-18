import 'package:flutter/foundation.dart';

import '../data/atode_store.dart';
import '../data/models.dart';

/// One worry time reminder, ready to schedule.
@immutable
class PlannedReminder {
  const PlannedReminder({
    required this.at,
    required this.title,
    required this.body,
  });

  final DateTime at;
  final String title;
  final String body;

  @override
  bool operator ==(Object other) =>
      other is PlannedReminder &&
      other.at == at &&
      other.title == title &&
      other.body == body;

  @override
  int get hashCode => Object.hash(at, title, body);

  @override
  String toString() => 'PlannedReminder($at, "$title", "$body")';
}

/// The reminder wording, from the prototype's reminders.js.
///
/// Rules: an invitation, never an instruction, and always a way out. It
/// never shows a worry, a topic or a count, and says "notes", not
/// "worries", so a lock screen gives nothing away. No streaks, no "you
/// missed", no exclamation marks, no emoji. Titles stay at 34 characters
/// or fewer, as lock screens cut the body to one line.
abstract final class ReminderCopy {
  /// One a day, in turn. `{time}` becomes "6pm", "8:30pm"...
  static const daily = [
    (
      'It’s {time}. Your notes are ready',
      'Pick them up if you still want them. If not, that’s fine too.',
    ),
    (
      'We’ve kept your notes safe',
      'Collect them when you’re ready. A few minutes is plenty.',
    ),
    (
      'Time to collect your notes',
      'Some may not matter now. That’s normal, and it’s the point.',
    ),
    (
      'Your notes are where you left them',
      'Have a look now, or leave them for tomorrow.',
    ),
    (
      'Still hanging on to your notes',
      'Pick them up now, or we’ll keep them till tomorrow.',
    ),
    (
      'Your {time} pick-up',
      'See which notes still matter. You can let go of the rest.',
    ),
    ('A few minutes for your notes?', 'Only if it suits you. They’ll keep.'),
  ];

  /// When notes have waited more than a day. Never says "missed".
  static const carried = (
    'Your notes are still here',
    'No catching up needed. Look at one, if that’s all you have time for.',
  );

  static const maxTitleLength = 34;
}

/// The reminder for [day]: the same day always gets the same wording.
({String title, String body}) reminderWording(
  DateTime day,
  WorryTime time, {
  bool carried = false,
}) {
  final (title, body) = carried
      ? ReminderCopy.carried
      : ReminderCopy.daily[_dayNumber(day) % ReminderCopy.daily.length];
  String fill(String s) => s.replaceAll('{time}', time.label);
  return (title: fill(title), body: fill(body));
}

int _dayNumber(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// How many days ahead to look for a worry time with something to collect.
/// Worries parked again wait one day, so a few days is plenty.
const _lookAhead = 7;

/// The next reminder to show, or null when there is nothing to collect.
///
/// There is at most one: at the first worry time after now when at least
/// one worry is ready. None while the reminder is off, before onboarding is
/// done, or today after "Not today".
PlannedReminder? nextReminder(AtodeStore store) {
  if (!store.onboarded || !store.reminderOn) return null;
  final now = store.now();
  final time = store.worryTime;
  final first = time.nextAfter(now);
  for (var i = 0; i < _lookAhead; i++) {
    final at = time.on(DateTime(first.year, first.month, first.day + i));
    if (store.saidNotToday && _sameDay(at, now)) continue;
    final ready = store.waiting(at);
    if (ready.isEmpty) continue;
    final yesterday = time.on(DateTime(at.year, at.month, at.day - 1));
    final carried = ready.any((w) => w.parkedAt.isBefore(yesterday));
    final words = reminderWording(at, time, carried: carried);
    return PlannedReminder(at: at, title: words.title, body: words.body);
  }
  return null;
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
