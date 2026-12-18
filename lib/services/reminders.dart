import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/atode_store.dart';
import 'reminder_plan.dart';

/// The phone's notification system, behind an interface so tests can use a
/// fake.
abstract interface class Notifications {
  /// Gets ready. [onOpen] runs when a reminder is tapped while Atode runs.
  Future<void> init({required VoidCallback onOpen});

  /// True if Atode was started by tapping a reminder.
  Future<bool> launchedFromReminder();

  /// Asks for permission. True if notifications can be shown.
  Future<bool> requestPermission();

  /// True if notifications can be shown, without asking.
  Future<bool> allowed();

  Future<void> schedule(PlannedReminder reminder);

  Future<void> cancel();
}

/// Keeps the one worry time reminder in step with the store.
///
/// When notifications are blocked, the reminder still shows in Atode, on
/// Home's "ready to collect" card.
class Reminders extends ChangeNotifier {
  Reminders(this._store, this._notifications) {
    _store.addListener(_sync);
  }

  final AtodeStore _store;
  final Notifications _notifications;

  /// Runs when a reminder is tapped while Atode is open.
  VoidCallback? onOpen;

  bool _blocked = false;
  bool _ready = false;
  PlannedReminder? _scheduled;

  /// True when the reminder is on but notifications are blocked, so it can
  /// only be seen in Atode.
  bool get blocked => _blocked;

  /// What is scheduled now, if anything.
  PlannedReminder? get scheduled => _scheduled;

  /// Gets ready and schedules the next reminder. Never throws: without
  /// notifications, Atode still works.
  Future<void> start() async {
    try {
      await _notifications.init(onOpen: () => onOpen?.call());
      _ready = true;
      await _checkAllowed();
      await _sync();
    } on Object catch (error) {
      debugPrint('Atode: reminders unavailable ($error)');
    }
  }

  /// True if Atode was started by tapping a reminder.
  Future<bool> launchedFromReminder() async {
    if (!_ready) return false;
    try {
      return await _notifications.launchedFromReminder();
    } on Object {
      return false;
    }
  }

  /// Asks for permission, at the moment the person turns the reminder on.
  Future<void> askPermission() async {
    if (!_ready) return;
    try {
      _setBlocked(!await _notifications.requestPermission());
      await _sync();
    } on Object catch (error) {
      debugPrint('Atode: could not ask for notifications ($error)');
    }
  }

  /// Checks again, for when the person may have changed the phone's
  /// settings while away from Atode.
  Future<void> recheck() async {
    if (!_ready) return;
    await _checkAllowed();
    await _sync();
  }

  Future<void> _checkAllowed() async {
    try {
      _setBlocked(!await _notifications.allowed());
    } on Object {
      _setBlocked(true);
    }
  }

  void _setBlocked(bool blocked) {
    if (blocked == _blocked) return;
    _blocked = blocked;
    notifyListeners();
  }

  Future<void> _sync() async {
    if (!_ready) return;
    final next = _blocked ? null : nextReminder(_store);
    if (next == _scheduled) return;
    _scheduled = next;
    try {
      if (next == null) {
        await _notifications.cancel();
      } else {
        await _notifications.schedule(next);
      }
    } on Object catch (error) {
      debugPrint('Atode: could not schedule the reminder ($error)');
    }
  }

  @override
  void dispose() {
    _store.removeListener(_sync);
    super.dispose();
  }
}

/// Does nothing. For tests, and as the default in [AtodeApp].
class NoNotifications implements Notifications {
  NoNotifications({this.allow = true, this.launched = false});

  /// What the phone answers when asked.
  bool allow;
  bool launched;

  final List<PlannedReminder?> log = [];
  int asked = 0;
  VoidCallback? _onOpen;

  /// Taps the reminder.
  void tap() => _onOpen?.call();

  @override
  Future<void> init({required VoidCallback onOpen}) async => _onOpen = onOpen;

  @override
  Future<bool> launchedFromReminder() async => launched;

  @override
  Future<bool> requestPermission() async {
    asked++;
    return allow;
  }

  @override
  Future<bool> allowed() async => allow;

  @override
  Future<void> schedule(PlannedReminder reminder) async => log.add(reminder);

  @override
  Future<void> cancel() async => log.add(null);
}

/// Makes [Reminders] available to every screen.
class ReminderScope extends InheritedNotifier<Reminders> {
  const ReminderScope({
    super.key,
    required Reminders reminders,
    required super.child,
  }) : super(notifier: reminders);

  static Reminders of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReminderScope>()!.notifier!;

  static Reminders read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ReminderScope>()!.notifier!;
}
