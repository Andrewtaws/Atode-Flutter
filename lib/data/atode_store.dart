import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'key_value_store.dart';
import 'models.dart';

/// Everything Atode remembers, kept on the phone and saved on each change.
///
/// There are no accounts, and nothing is sent anywhere.
class AtodeStore extends ChangeNotifier {
  AtodeStore._(this._storage, this._now);

  static const _key = 'atode.v1';
  static const keys = {_key};

  final KeyValueStore _storage;
  final DateTime Function() _now;

  bool _onboarded = false;
  WorryTime _worryTime = WorryTime.sixPm;
  bool _reminderOn = true;
  int _lastTicket = 0;
  List<Worry> _worries = [];
  String? _notTodayOn;

  /// Opens the phone's storage and loads what is there.
  static Future<AtodeStore> open({DateTime Function()? clock}) async {
    final storage = await DeviceStore.open(keys);
    return AtodeStore._(storage, clock ?? DateTime.now).._load();
  }

  /// A store over [storage], already loaded. For tests.
  @visibleForTesting
  factory AtodeStore.withStorage(
    KeyValueStore storage, {
    DateTime Function()? clock,
  }) => AtodeStore._(storage, clock ?? DateTime.now).._load();

  /// An empty store in memory.
  factory AtodeStore.inMemory({DateTime Function()? clock}) =>
      AtodeStore.withStorage(MemoryStore(), clock: clock);

  /// The current time, from the store's clock (fixed in tests).
  DateTime now() => _now();

  bool get onboarded => _onboarded;
  WorryTime get worryTime => _worryTime;
  bool get reminderOn => _reminderOn;

  /// Every worry, oldest first.
  List<Worry> get worries => List.unmodifiable(_worries);

  /// True after "Not today" on Home's worry time card, until tomorrow.
  bool get saidNotToday => _notTodayOn == _dayKey(_now());

  /// "Not today": hides the worry time card until tomorrow.
  Future<void> notToday() => _update(() => _notTodayOn = _dayKey(_now()));

  static String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// Worries not yet reviewed, oldest first.
  List<Worry> get parked => _worries.where((w) => w.isParked).toList();

  /// Reviewed worries, newest review first.
  List<Worry> get reviewed =>
      _worries.where((w) => !w.isParked).toList()
        ..sort((a, b) => b.reviewedAt!.compareTo(a.reviewedAt!));

  Worry? byTicket(int ticket) =>
      _worries.where((w) => w.ticket == ticket).firstOrNull;

  /// Worries ready to collect at [now]: parked before the latest worry time
  /// that has passed, and not parked again to a later time. One parked at
  /// 9pm waits for tomorrow.
  List<Worry> waiting([DateTime? now]) {
    final at = now ?? _now();
    final today = _worryTime.on(at);
    final cut = at.isBefore(today)
        ? _worryTime.on(DateTime(at.year, at.month, at.day - 1))
        : today;
    return parked
        .where(
          (w) =>
              w.parkedAt.isBefore(cut) &&
              (w.waitUntil == null || !w.waitUntil!.isAfter(at)),
        )
        .toList();
  }

  /// When a worry parked now would be collected.
  DateTime nextCollection([DateTime? now]) =>
      _worryTime.nextAfter(now ?? _now());

  Future<void> completeOnboarding() => _update(() => _onboarded = true);

  Future<void> setWorryTime(WorryTime time) => _update(() => _worryTime = time);

  Future<void> setReminder(bool on) => _update(() => _reminderOn = on);

  /// Parks a worry and returns its ticket.
  Future<Worry> park(Topic topic, {String words = ''}) async {
    final worry = Worry(
      ticket: _lastTicket + 1,
      topic: topic,
      words: words.trim(),
      parkedAt: _now(),
    );
    await _update(() {
      _lastTicket = worry.ticket;
      _worries = [..._worries, worry];
    });
    return worry;
  }

  /// "Edit my thought" on the ticket.
  Future<void> edit(int ticket, {required Topic topic, String words = ''}) =>
      _replace(ticket, (w) => w.copyWith(topic: topic, words: words.trim()));

  /// "Undo" on the ticket: as if it was never parked.
  Future<void> remove(int ticket) => _update(
    () => _worries = _worries.where((w) => w.ticket != ticket).toList(),
  );

  /// Ends a review with [outcome].
  Future<void> review(int ticket, Outcome outcome, {String note = ''}) =>
      _replace(
        ticket,
        (w) =>
            w.copyWith(outcome: outcome, note: note.trim(), reviewedAt: _now()),
      );

  /// "Not now, park it again": waits till the next worry time after today's.
  Future<void> parkAgain(int ticket, {String note = ''}) {
    final now = _now();
    final tomorrow = _worryTime.on(DateTime(now.year, now.month, now.day + 1));
    return _replace(
      ticket,
      (w) => w.copyWith(waitUntil: tomorrow, note: note.trim()),
    );
  }

  /// Deletes everything on this phone.
  Future<void> clearAll() async {
    _onboarded = false;
    _worryTime = WorryTime.sixPm;
    _reminderOn = true;
    _lastTicket = 0;
    _worries = [];
    _notTodayOn = null;
    notifyListeners();
    await _storage.remove(_key);
  }

  Future<void> _replace(int ticket, Worry Function(Worry) change) => _update(
    () => _worries = [
      for (final w in _worries) w.ticket == ticket ? change(w) : w,
    ],
  );

  Future<void> _update(VoidCallback change) async {
    change();
    notifyListeners();
    await _storage.write(_key, jsonEncode(_toJson()));
  }

  Map<String, Object?> _toJson() => {
    'version': 1,
    'onboarded': _onboarded,
    'worryTime': _worryTime.toJson(),
    'reminderOn': _reminderOn,
    'lastTicket': _lastTicket,
    'worries': [for (final w in _worries) w.toJson()],
    'notTodayOn': ?_notTodayOn,
  };

  /// Loads saved data. Damaged data is skipped rather than crashing the
  /// app, so the help screen is always reachable.
  void _load() {
    final raw = _storage.read(_key);
    if (raw == null) return;
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return;
      _onboarded = json['onboarded'] == true;
      _worryTime = WorryTime.fromJson(json['worryTime'] as String?);
      _reminderOn = json['reminderOn'] != false;
      _notTodayOn = json['notTodayOn'] is String
          ? json['notTodayOn'] as String
          : null;
      _worries = [
        for (final item in (json['worries'] as List?) ?? const [])
          ?Worry.fromJson(item),
      ];
      final highest = _worries.fold(0, (m, w) => w.ticket > m ? w.ticket : m);
      final saved = json['lastTicket'];
      _lastTicket = saved is int && saved > highest ? saved : highest;
    } on Object catch (error) {
      debugPrint('Atode: saved data could not be read ($error)');
    }
  }
}

/// Makes the store available to every screen.
class AtodeScope extends InheritedNotifier<AtodeStore> {
  const AtodeScope({super.key, required AtodeStore store, required super.child})
    : super(notifier: store);

  static AtodeStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AtodeScope>()!.notifier!;

  static AtodeStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AtodeScope>()!.notifier!;
}
