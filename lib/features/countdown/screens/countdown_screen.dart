// lib/features/countdown/screens/countdown_screen.dart
import 'dart:math' as math;
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/camp_time.dart';
import '../providers/countdown_provider.dart';
import '../../schedule/providers/schedule_provider.dart';

const _tabular = [FontFeature.tabularFigures()];

class CountdownScreen extends ConsumerWidget {
  const CountdownScreen({super.key});

  double _progress(Duration left, Duration total) => total.inSeconds <= 0
      ? 1.0
      : (1 - left.inSeconds / total.inSeconds).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(campPhaseProvider);
    final batch = ref.watch(batchProvider);
    final pop = ref.watch(popCountdownProvider);
    final inCamp = phase == CampPhase.inCamp;

    final popCard = _BigCountdown(
      emoji: '🎓',
      title: 'Passing Out Parade',
      subtitle: batch.popConfirmed
          ? CampTime.date(batch.popDate)
          : 'Estimated · ${CampTime.monthYear(batch.popDate)}',
      colors: const [Color(0xFF00A651), Color(0xFF006633), Color(0xFF002D16)],
      accent: AppColors.nyscGold,
      left: pop,
      progress: _progress(pop, batch.popDate.difference(batch.closing)),
      progressLabel: 'Service year',
      doneText: 'Certificate day!',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Countdown Hub')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (inCamp) ...[
            _BigCountdown(
              emoji: '🏠',
              title: 'Leaving Camp',
              subtitle: 'Closing parade · ${CampTime.date(batch.closing)}',
              colors: const [Color(0xFFFF8A3D), Color(0xFFE5484D), Color(0xFF6B1B3A)],
              accent: const Color(0xFFFFE08A),
              left: ref.watch(campClosingCountdownProvider),
              progress: _progress(ref.watch(campClosingCountdownProvider), batch.closing.difference(batch.start)),
              progressLabel: 'Camp progress',
              doneText: 'Freedom!',
            ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.94, 0.94)),
            const SizedBox(height: 18),
            popCard.animate().fadeIn(duration: 600.ms, delay: 150.ms).scale(begin: const Offset(0.94, 0.94)),
            const SizedBox(height: 28),
            Text('Daily Countdowns', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            _DailyCountdowns(),
          ] else ...[
            // Left camp: only the Passing Out Parade matters.
            popCard.animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.94, 0.94)),
            const SizedBox(height: 16),
            _Note(
              text: batch.popConfirmed
                  ? 'Certificates are collected at your LGA on POP day.'
                  : 'NYSC has not announced your POP date yet. This is an estimate and will update once it is confirmed.',
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('ℹ️', style: TextStyle(fontSize: 16)),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: GoogleFonts.inter(fontSize: 12.5, height: 1.4, color: AppColors.textSecondary))),
        ]),
      );
}

class _DailyCountdowns extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meal = ref.watch(nextMealInfoProvider);
    final lights = ref.watch(lightsOutProvider);
    return Column(children: [
      _SmallCountdown(label: '🍽️ ${meal.name} · ${meal.time}', duration: meal.left, color: AppColors.meal)
          .animate().fadeIn(duration: 400.ms, delay: 100.ms).slideX(begin: -0.1),
      const SizedBox(height: 10),
      _SmallCountdown(label: '💡 Lights Out · 10:00 PM', duration: lights, color: AppColors.error)
          .animate().fadeIn(duration: 400.ms, delay: 200.ms).slideX(begin: -0.1),
    ]);
  }
}

class _BigCountdown extends StatelessWidget {
  const _BigCountdown({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.accent,
    required this.left,
    required this.progress,
    required this.progressLabel,
    required this.doneText,
  });
  final String emoji, title, subtitle, progressLabel, doneText;
  final List<Color> colors;
  final Color accent;
  final Duration left;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final done = left == Duration.zero;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: colors[1].withOpacity(0.4), blurRadius: 32, offset: const Offset(0, 12))],
      ),
      child: Column(children: [
        Text('$emoji $title',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(subtitle, style: GoogleFonts.inter(color: accent, fontSize: 13)),
        const SizedBox(height: 24),
        SizedBox(
          width: 190,
          height: 190,
          child: Stack(alignment: Alignment.center, children: [
            CustomPaint(size: const Size(190, 190), painter: _RingPainter(progress: progress, color: accent)),
            done
                ? const Text('🎉', style: TextStyle(fontSize: 56))
                : Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(left.inDays.toString(),
                        style: GoogleFonts.poppins(color: Colors.white, fontSize: 52, fontWeight: FontWeight.w700, height: 1)),
                    Text('days left', style: GoogleFonts.inter(color: Colors.white.withOpacity(0.7), fontSize: 14)),
                  ]),
          ]),
        ),
        const SizedBox(height: 24),
        if (done)
          Text(doneText, style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700))
        else
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _TimeUnit(value: left.inHours.remainder(24).toString().padLeft(2, '0'), label: 'HOURS'),
            const _Colon(),
            _TimeUnit(value: left.inMinutes.remainder(60).toString().padLeft(2, '0'), label: 'MINUTES'),
            const _Colon(),
            _TimeUnit(value: left.inSeconds.remainder(60).toString().padLeft(2, '0'), label: 'SECONDS'),
          ]),
        const SizedBox(height: 22),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(progressLabel, style: GoogleFonts.inter(color: Colors.white.withOpacity(0.65), fontSize: 12)),
          Text('${(progress * 100).toStringAsFixed(0)}%',
              style: GoogleFonts.inter(color: accent, fontSize: 12, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: Colors.white.withOpacity(0.18),
            valueColor: AlwaysStoppedAnimation(accent),
          ),
        ),
      ]),
    );
  }
}

class _Colon extends StatelessWidget {
  const _Colon();
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Text(':',
            style: GoogleFonts.poppins(color: Colors.white.withOpacity(0.4), fontSize: 32, fontWeight: FontWeight.w300)),
      );
}

class _TimeUnit extends StatelessWidget {
  const _TimeUnit({required this.value, required this.label});
  final String value, label;
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700, fontFeatures: _tabular)),
        Text(label, style: GoogleFonts.inter(color: Colors.white.withOpacity(0.5), fontSize: 10, letterSpacing: 1)),
      ]);
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    const strokeWidth = 14.0;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withOpacity(0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.color != color;
}

class _SmallCountdown extends StatelessWidget {
  const _SmallCountdown({required this.label, required this.duration, required this.color});
  final String label;
  final Duration duration;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceVariant,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(children: [
        Container(width: 5, height: 44, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 14),
        Expanded(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 14)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
          child: Text(fmtDuration(duration),
              style: GoogleFonts.poppins(color: color, fontWeight: FontWeight.w700, fontSize: 17, letterSpacing: 1, fontFeatures: _tabular)),
        ),
      ]),
    );
  }
}