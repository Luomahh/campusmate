// lib/features/schedule/models/schedule_item.dart
import 'package:flutter/material.dart';
import '../../../core/utils/camp_time.dart';

enum ScheduleCategory {
  parade('Parade', 'parade', '🪖'),
  meal('Meals', 'meal', '🍽️'),
  lecture('Lecture', 'lecture', '🎤'),
  sports('Sports', 'sports', '⚽'),
  free('Free Time', 'free', '✨'),
  medical('Medical', 'medical', '🩺'),
  assembly('Assembly', 'assembly', '📣');

  final String label;
  final String key;
  final String emoji;
  const ScheduleCategory(this.label, this.key, this.emoji);
}

class ScheduleItem {
  final String id;
  final String title;
  final String location;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final ScheduleCategory category;
  final String description;

  /// Calendar date of this activity (UTC-flagged, Nigerian calendar date).
  /// The real camp timetable differs from week to week, so items belong to a
  /// DATE, not just a weekday.
  final DateTime date;

  const ScheduleItem({
    required this.id,
    required this.title,
    required this.location,
    required this.startTime,
    required this.endTime,
    required this.category,
    required this.description,
    required this.date,
  });

  int get dayOfWeek => date.weekday; // 1=Mon … 7=Sun

  String _fmt(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.period == DayPeriod.am ? 'AM' : 'PM'}';
  }

  String get startFmt => _fmt(startTime);
  String get endFmt => _fmt(endTime);

  DateTime get startAt =>
      DateTime.utc(date.year, date.month, date.day, startTime.hour, startTime.minute);
  DateTime get endAt =>
      DateTime.utc(date.year, date.month, date.day, endTime.hour, endTime.minute);

  // Uses Nigerian time (CampTime), NOT the phone's clock/timezone.
  bool get isNow {
    final n = CampTime.now();
    return !n.isBefore(startAt) && n.isBefore(endAt);
  }

  bool get isPast => !CampTime.now().isBefore(endAt);
}