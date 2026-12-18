import 'package:flutter/foundation.dart';

/// What a worry is about (Figma 160:2077).
enum Topic {
  work('My work'),
  money('Money'),
  someone('Someone in my life'),
  health('My health'),
  other('Something else');

  const Topic(this.label);

  final String label;

  static Topic fromName(String? name) =>
      Topic.values.where((t) => t.name == name).firstOrNull ?? Topic.other;
}

/// How a review ended.
enum Outcome {
  /// "No", it doesn't affect me now.
  faded('Doesn’t affect me now'),

  /// "I can do something"
  canAct('I can do something'),

  /// "I can't control this"
  cantControl('I can’t control this');

  const Outcome(this.label);

  final String label;

  static Outcome? fromName(String? name) =>
      Outcome.values.where((o) => o.name == name).firstOrNull;
}

/// The daily worry time, such as 6pm.
@immutable
class WorryTime {
  const WorryTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  static const sixPm = WorryTime(18, 0);
  static const eightPm = WorryTime(20, 0);

  final int hour;
  final int minute;

  /// "6pm", "8:30pm", "12pm", "12am", as in the designs.
  String get label {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final suffix = hour < 12 ? 'am' : 'pm';
    return minute == 0
        ? '$h$suffix'
        : '$h:${minute.toString().padLeft(2, '0')}$suffix';
  }

  /// This time on the same day as [day].
  DateTime on(DateTime day) =>
      DateTime(day.year, day.month, day.day, hour, minute);

  /// The first worry time strictly after [moment].
  DateTime nextAfter(DateTime moment) {
    final today = on(moment);
    return today.isAfter(moment)
        ? today
        : on(DateTime(moment.year, moment.month, moment.day + 1));
  }

  String toJson() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  static WorryTime fromJson(String? value) {
    final parts = value?.split(':');
    final hour = int.tryParse(parts?.elementAtOrNull(0) ?? '');
    final minute = int.tryParse(parts?.elementAtOrNull(1) ?? '');
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return sixPm;
    }
    return WorryTime(hour, minute);
  }

  @override
  bool operator ==(Object other) =>
      other is WorryTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => label;
}

/// A parked worry and, once collected, what was decided.
@immutable
class Worry {
  const Worry({
    required this.ticket,
    required this.topic,
    this.words = '',
    required this.parkedAt,
    this.waitUntil,
    this.outcome,
    this.note = '',
    this.reviewedAt,
  });

  /// "Ticket No. 1". Unique, and never reused.
  final int ticket;
  final Topic topic;

  /// The optional few words.
  final String words;
  final DateTime parkedAt;

  /// Set by "Not now, park it again": not waiting until this time.
  final DateTime? waitUntil;

  /// Null while it is still parked.
  final Outcome? outcome;

  /// The note added at review.
  final String note;
  final DateTime? reviewedAt;

  bool get isParked => outcome == null;

  Worry copyWith({
    Topic? topic,
    String? words,
    DateTime? waitUntil,
    Outcome? outcome,
    String? note,
    DateTime? reviewedAt,
  }) => Worry(
    ticket: ticket,
    topic: topic ?? this.topic,
    words: words ?? this.words,
    parkedAt: parkedAt,
    waitUntil: waitUntil ?? this.waitUntil,
    outcome: outcome ?? this.outcome,
    note: note ?? this.note,
    reviewedAt: reviewedAt ?? this.reviewedAt,
  );

  Map<String, Object?> toJson() => {
    'ticket': ticket,
    'topic': topic.name,
    'words': words,
    'parkedAt': parkedAt.toIso8601String(),
    if (waitUntil != null) 'waitUntil': waitUntil!.toIso8601String(),
    if (outcome != null) 'outcome': outcome!.name,
    'note': note,
    if (reviewedAt != null) 'reviewedAt': reviewedAt!.toIso8601String(),
  };

  /// Returns null for a record too damaged to use.
  static Worry? fromJson(Object? json) {
    if (json is! Map) return null;
    final ticket = json['ticket'];
    final parkedAt = DateTime.tryParse('${json['parkedAt']}');
    if (ticket is! int || parkedAt == null) return null;
    return Worry(
      ticket: ticket,
      topic: Topic.fromName(json['topic'] as String?),
      words: json['words'] is String ? json['words'] as String : '',
      parkedAt: parkedAt,
      waitUntil: DateTime.tryParse('${json['waitUntil']}'),
      outcome: Outcome.fromName(json['outcome'] as String?),
      note: json['note'] is String ? json['note'] as String : '',
      reviewedAt: DateTime.tryParse('${json['reviewedAt']}'),
    );
  }
}
