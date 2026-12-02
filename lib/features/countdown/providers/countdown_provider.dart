// lib/features/countdown/providers/countdown_provider.dart
//
// Clock, camp phase and the two big countdowns.
// Meal / lights-out / "right now" now live in schedule_provider.dart because
// they are read straight from the camp timetable. DELETE routine.dart.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:testcode/core/utils/batch_config.dart';

import '../../../core/utils/camp_time.dart';

const campLengthDays = 21;

/// Where the user is in their NYSC journey.
enum CampPhase { inCamp, postCamp }

// ── One shared clock (Nigerian time), ticks every second ────────────────────
final campClockProvider = StreamProvider<DateTime>((ref) async* {
  yield CampTime.now();
  yield* Stream.periodic(const Duration(seconds: 1), (_) => CampTime.now());
});

DateTime _now(Ref ref) =>
    ref.watch(campClockProvider).maybeWhen(data: (d) => d, orElse: CampTime.now);

/// Same clock but only changes once a minute: use it for "is this activity
/// live" UI so screens don't rebuild every second.
final campMinuteProvider = Provider<DateTime>((ref) {
  final n = _now(ref);
  return DateTime.utc(n.year, n.month, n.day, n.hour, n.minute);
});

Duration _clamp(Duration d) => d.isNegative ? Duration.zero : d;

final batchProvider = Provider<BatchConfig>((_) => BatchConfig.current);

/// In camp until the closing ceremony, then "post camp" (service year).
final campPhaseProvider = Provider<CampPhase>((ref) {
  final now = _now(ref);
  return now.isBefore(ref.watch(batchProvider).closing) ? CampPhase.inCamp : CampPhase.postCamp;
});

// ── Big countdowns ──────────────────────────────────────────────────────────
/// Time until leaving camp (closing ceremony).
final campClosingCountdownProvider = Provider<Duration>(
    (ref) => _clamp(ref.watch(batchProvider).closing.difference(_now(ref))));

/// Time until the real Passing Out Parade (end of service year, certificates).
final popCountdownProvider = Provider<Duration>(
    (ref) => _clamp(ref.watch(batchProvider).popDate.difference(_now(ref))));

/// Camp day number, 1..21.
final campDayProvider = Provider<int>((ref) {
  final start = ref.watch(batchProvider).start;
  return (_now(ref).difference(start).inDays + 1).clamp(1, campLengthDays);
});

String fmtDuration(Duration d) {
  final h = d.inHours.remainder(24).toString().padLeft(2, '0');
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$h:$m:$s';
}

/// "1h 12m left" / "45m left"
String fmtLeft(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  return h > 0 ? '${h}h ${m}m left' : '${m}m left';
}