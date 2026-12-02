// lib/features/schedule/providers/schedule_provider.dart
//
// Built from the official NYSC orientation timetable (2026 Batch C Stream II,
// 4 – 24 Nov 2026). Weeks 2 and 3 (11 – 24 Nov) are copied day by day from the
// notice. Week 1 (4 – 10 Nov) wasn't on the sheet, so it uses the standard
// daily routine. Always proof-read against the printed timetable.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/camp_time.dart';
import '../../countdown/providers/countdown_provider.dart';
import '../models/schedule_item.dart';

// ── UI state ─────────────────────────────────────────────────────────────────
DateTime _dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Day selected in the schedule screen. Starts on today (Nigerian date),
/// clamped to the camp period.
final selectedDateProvider = StateProvider<DateTime>((ref) {
  final b = ref.read(batchProvider);
  final t = _dateOnly(CampTime.now());
  final first = _dateOnly(b.start);
  final last = _dateOnly(b.closing);
  if (t.isBefore(first)) return first;
  if (t.isAfter(last)) return last;
  return t;
});

final scheduleFilterProvider = StateProvider<ScheduleCategory?>((ref) => null);

// ── Data ─────────────────────────────────────────────────────────────────────
final allScheduleProvider = Provider<List<ScheduleItem>>((ref) {
  final b = ref.watch(batchProvider);
  return _buildSchedule(_dateOnly(b.start), _dateOnly(b.closing));
});

final dayScheduleProvider = Provider.family<List<ScheduleItem>, DateTime>((ref, date) {
  final all = ref.watch(allScheduleProvider);
  final filter = ref.watch(scheduleFilterProvider);
  return all.where((i) => i.date == date && (filter == null || i.category == filter)).toList();
});

/// Today's date in Nigeria. Only changes at midnight, so listeners don't rebuild each second.
final todayDateProvider = Provider<DateTime>((ref) => _dateOnly(ref.watch(campMinuteProvider)));

/// Today's activities (ignores the category filter used on the schedule screen).
final todaysScheduleProvider = Provider<List<ScheduleItem>>((ref) {
  final t = ref.watch(todayDateProvider);
  return ref.watch(allScheduleProvider).where((i) => i.date == t).toList();
});

// ── Live info for dashboard / countdown hub ─────────────────────────────────
DateTime _now(Ref ref) =>
    ref.watch(campClockProvider).maybeWhen(data: (d) => d, orElse: CampTime.now);

/// What's happening right now (or what's next), plus time left.
final currentItemProvider =
    Provider<({ScheduleItem? current, ScheduleItem? next, Duration left})>((ref) {
  final now = ref.watch(campMinuteProvider);
  final all = ref.watch(allScheduleProvider); // sorted by start time
  ScheduleItem? cur;
  ScheduleItem? nxt;
  for (final i in all) {
    if (!now.isBefore(i.startAt) && now.isBefore(i.endAt)) cur = i;
    if (nxt == null && i.startAt.isAfter(now)) nxt = i;
  }
  final left = cur != null
      ? cur.endAt.difference(now)
      : (nxt != null ? nxt.startAt.difference(now) : Duration.zero);
  return (current: cur, next: nxt, left: left);
});

typedef MealInfo = ({String name, String time, Duration left});

String _mealName(String title) {
  final t = title.toLowerCase();
  if (t.contains('breakfast')) return 'Breakfast';
  if (t.contains('lunch')) return 'Lunch';
  if (t.contains('dinner')) return 'Dinner';
  return title;
}

/// Next meal, read from the timetable (breakfast 7:30, lunch 2:00, dinner 6:30).
final nextMealInfoProvider = Provider<MealInfo>((ref) {
  final now = _now(ref);
  final all = ref.watch(allScheduleProvider);
  for (final i in all) {
    if (i.category == ScheduleCategory.meal && i.startAt.isAfter(now)) {
      return (name: _mealName(i.title), time: i.startFmt, left: i.startAt.difference(now));
    }
  }
  return (name: '—', time: '', left: Duration.zero);
});

final nextMealProvider = Provider<Duration>((ref) => ref.watch(nextMealInfoProvider).left);

/// Next "Lights out" (10:00 PM).
final lightsOutProvider = Provider<Duration>((ref) {
  final now = _now(ref);
  for (final i in ref.watch(allScheduleProvider)) {
    if (i.title == 'Lights out' && i.startAt.isAfter(now)) return i.startAt.difference(now);
  }
  return Duration.zero;
});

// ── Timetable ────────────────────────────────────────────────────────────────
typedef _S = (int, int, int, int, String, ScheduleCategory, String);

const _parade = ScheduleCategory.parade;
const _meal = ScheduleCategory.meal;
const _lecture = ScheduleCategory.lecture;
const _sports = ScheduleCategory.sports;
const _free = ScheduleCategory.free;
const _assembly = ScheduleCategory.assembly;

const _interlude = (11, 30, 12, 0, 'Interlude', _free, 'Camp');

/// Reveille → breakfast.
List<_S> _early({bool sunday = false, bool valueReorient = false}) => [
      if (sunday) ...[
        (5, 20, 7, 25, 'Personal administration', _free, 'Camp'),
      ] else ...[
        (5, 20, 5, 30, 'Reveille', _parade, 'Parade Ground'),
        (5, 30, 5, 40, 'National & NYSC anthems, meditation', _assembly, 'Parade Ground'),
        (5, 40, 6, 0, 'Attendance by platoon officers', _assembly, 'Parade Ground'),
        if (valueReorient) ...[
          (6, 0, 6, 30, 'PT / drills / language study', _parade, 'Parade Ground'),
          (6, 30, 7, 25, 'Value reorientation lectures (NDLEA & NOA)', _lecture, 'Lecture Hall'),
        ] else ...[
          (6, 0, 7, 25, 'PT / drills / language study', _parade, 'Parade Ground'),
        ],
      ],
      (7, 30, 8, 55, 'Bath & breakfast', _meal, 'Canteen'),
    ];

/// Lunch & siesta → lights out.
List<_S> _evening({
  String? block, // one activity covering 4:00 – 6:30 PM
  bool intraPlatoon = false,
  String drills = 'Drills / martial arts / Man-O-War',
}) =>
    [
      (14, 0, 15, 50, 'Lunch & siesta', _meal, 'Canteen'),
      if (block != null) ...[
        (16, 0, 18, 30, block, _parade, 'Parade Ground'),
      ] else if (intraPlatoon) ...[
        (16, 0, 16, 45, 'Intra-platoon activities', _free, 'Camp'),
        (16, 50, 17, 30, 'Drills', _parade, 'Parade Ground'),
        (17, 30, 18, 30, 'Games & sports', _sports, 'Sports Complex'),
      ] else ...[
        (16, 0, 17, 30, drills, _parade, 'Parade Ground'),
        (17, 30, 18, 30, 'Games & sports', _sports, 'Sports Complex'),
      ],
      (18, 30, 20, 20, 'Dinner', _meal, 'Canteen'),
      (20, 30, 22, 0, 'Social activities', _free, 'Open Field'),
      (22, 0, 22, 30, 'Lights out', _free, 'Camp'),
    ];

List<_S> _standardDay(DateTime d) {
  final sunday = d.weekday == DateTime.sunday;
  final friday = d.weekday == DateTime.friday;
  return [
    ..._early(sunday: sunday),
    if (sunday) ...[
      (9, 0, 14, 0, 'Religious activities / personal administration', _free, 'Chapel / Mosque'),
    ] else ...[
      (9, 0, 11, 30, 'Lectures', _lecture, 'Lecture Hall'),
      _interlude,
      if (friday) ...[
        (12, 0, 14, 0, "Jumu'at prayer", _free, 'Mosque / Chapel'),
      ] else ...[
        (12, 0, 14, 0, 'Skills acquisition training', _lecture, 'Skills Centre'),
      ],
    ],
    ..._evening(),
  ];
}

const _hall = 'Lecture Hall';
const _skills = 'Skills Centre';

/// Day-by-day timetable for weeks 2 & 3 (from the printed notice).
Map<DateTime, List<_S>> _detailed() {
  DateTime d(int day) => DateTime.utc(2026, 11, day);
  return {
    // ── Week 2: Wed 11 – Tue 17 Nov ──
    d(11): [
      ..._early(valueReorient: true),
      (9, 0, 10, 40, 'Entrepreneurship Development Programme (EDP)', _lecture, _hall),
      (10, 45, 11, 30, 'Financial inclusion sensitization', _lecture, _hall),
      _interlude,
      (12, 0, 13, 0, 'CITN sensitization / Access Bank lecture', _lecture, _hall),
      (13, 10, 14, 0, 'YouWIN lectures / KDI sensitization', _lecture, _hall),
      ..._evening(),
    ],
    d(12): [
      ..._early(valueReorient: true),
      (9, 0, 9, 45, 'PICA lecture / CIPM lecture', _lecture, _hall),
      (9, 50, 10, 40, 'Mental health sensitization lecture', _lecture, _hall),
      (10, 45, 11, 30, 'EFCC lecture / NICO lecture', _lecture, _hall),
      _interlude,
      (12, 0, 14, 0, 'Skills acquisition training', _lecture, _skills),
      ..._evening(),
    ],
    d(13): [
      ..._early(valueReorient: true),
      (9, 0, 9, 45, 'NYSC active laws lecture', _lecture, _hall),
      (9, 50, 11, 30, 'Skills acquisition training', _lecture, _skills),
      _interlude,
      (12, 0, 14, 0, "Jumu'at prayer", _free, 'Mosque / Chapel'),
      ..._evening(),
    ],
    d(14): [
      ..._early(valueReorient: true),
      (9, 0, 9, 45, 'Environmental / mental sanitation & inspection', _assembly, 'Camp'),
      (9, 50, 11, 30, 'NITDA sensitization / Mind the Gap digital skills & leadership programme', _lecture, _hall),
      _interlude,
      (12, 0, 13, 0, 'Fire safety lecture', _lecture, _hall),
      (13, 10, 14, 0, 'Personal administration', _free, 'Camp'),
      ..._evening(),
    ],
    d(15): [
      ..._early(sunday: true),
      (9, 0, 14, 0, 'Religious activities / personal administration', _free, 'Chapel / Mosque'),
      ..._evening(),
    ],
    d(16): [
      ..._early(),
      (9, 0, 9, 45, 'NYSC lecture / Service innovation sensitization campaign', _lecture, _hall),
      (9, 50, 10, 40, 'NIM lecture / NPC lecture', _lecture, _hall),
      (10, 45, 11, 30, 'Skills acquisition training', _lecture, _skills),
      _interlude,
      (12, 0, 14, 0, 'Skills acquisition training', _lecture, _skills),
      ..._evening(intraPlatoon: true),
    ],
    d(17): [
      ..._early(),
      (9, 0, 9, 45, 'Professional orientation on teaching', _lecture, _hall),
      (9, 50, 10, 40, 'CDS lecture / security awareness lecture', _lecture, _hall),
      (10, 45, 11, 30, 'Skills acquisition training', _lecture, _skills),
      _interlude,
      (12, 0, 14, 0, 'Skills acquisition training', _lecture, _skills),
      ..._evening(intraPlatoon: true),
    ],
    // ── Week 3: Wed 18 – Tue 24 Nov ──
    d(18): [
      ..._early(),
      (9, 0, 9, 45, 'Professional orientation (engineering, law, medicine)', _lecture, _hall),
      (9, 50, 10, 40, 'NHIA lecture', _lecture, _hall),
      (10, 45, 11, 30, 'NCC / NYSC / NERC lectures', _lecture, _hall),
      _interlude,
      (12, 0, 14, 0, 'Skills acquisition training', _lecture, _skills),
      ..._evening(),
    ],
    d(19): [
      ..._early(),
      (9, 0, 9, 45, 'Financial institutions: investment lecture', _lecture, _hall),
      (9, 50, 10, 40, 'ICPC lecture / NIS lecture', _lecture, _hall),
      (10, 45, 11, 30, 'Funding options by financial institutions (SAED)', _lecture, _hall),
      _interlude,
      (12, 0, 14, 0, 'Skills acquisition training', _lecture, _skills),
      ..._evening(block: 'Inter-platoon drills competition'),
    ],
    d(20): [
      ..._early(),
      (9, 0, 11, 30, 'Inter-platoon skills acquisition competition / exhibition', _lecture, _skills),
      _interlude,
      (12, 0, 14, 0, "Jumu'at prayer", _free, 'Mosque / Chapel'),
      ..._evening(block: 'Finals of sports competitions'),
    ],
    d(21): [
      (5, 20, 8, 55, 'Bath & breakfast', _meal, 'Canteen'),
      (9, 0, 14, 0, 'CARNIVAL 🎉', _free, 'Parade Ground'),
      ..._evening(block: 'Parade rehearsals'),
    ],
    d(22): [
      ..._early(sunday: true),
      (9, 0, 14, 0, 'Religious activities / personal administration', _free, 'Chapel / Mosque'),
      ..._evening(block: 'Parade rehearsals'),
    ],
    d(23): [
      ..._early(),
      (9, 0, 9, 45, 'NYSC lecture (RECAF)', _lecture, _hall),
      (9, 50, 13, 0, "State Coordinator's debriefing & introduction of field officers", _assembly, 'Parade Ground'),
      (13, 10, 14, 0, 'Personal administration', _free, 'Camp'),
      ..._evening(block: 'Final parade rehearsals'),
    ],
    d(24): [
      (5, 20, 8, 55, 'Bath & breakfast', _meal, 'Canteen'),
      (9, 0, 18, 0, 'Closing / collection of corps members', _assembly, 'Parade Ground'),
    ],
  };
}

List<ScheduleItem> _buildSchedule(DateTime first, DateTime last) {
  final detailed = _detailed();
  final items = <ScheduleItem>[];
  for (var day = first; !day.isAfter(last); day = day.add(const Duration(days: 1))) {
    final slots = detailed[day] ?? _standardDay(day);
    var n = 0;
    for (final s in slots) {
      items.add(ScheduleItem(
        id: '${day.month}-${day.day}-${n++}',
        title: s.$5,
        location: s.$7,
        startTime: TimeOfDay(hour: s.$1, minute: s.$2),
        endTime: TimeOfDay(hour: s.$3, minute: s.$4),
        category: s.$6,
        description: '',
        date: day,
      ));
    }
  }
  items.sort((a, b) => a.startAt.compareTo(b.startAt));
  return items;
}