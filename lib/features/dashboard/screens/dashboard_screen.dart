// lib/features/dashboard/screens/dashboard_screen.dart
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/camp_time.dart';
import '../../../core/utils/responsive.dart';
import '../../settings/providers/settings_provider.dart';
import '../../countdown/providers/countdown_provider.dart';
import '../../announcements/providers/announcements_provider.dart';
import '../../schedule/providers/schedule_provider.dart';
import '../../schedule/models/schedule_item.dart';

const _tabular = [FontFeature.tabularFigures()];

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campInfo = ref.watch(campInfoProvider);
    final todaysSchedule = ref.watch(todaysScheduleProvider);
    final announcements = ref.watch(filteredAnnouncementsProvider);
    final pad = Responsive.hPad(context);
    final isDesktop = Responsive.isDesktop(context);
    final inCamp = ref.watch(campPhaseProvider) == CampPhase.inCamp;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Header(campInfo: campInfo, pad: pad)),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(pad, 16, pad, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ONE countdown only. Everything else hides in the dropdown.
                const _HeroCountdown()
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: 0.15, curve: Curves.easeOut),
                const SizedBox(height: 12),
                const _NowStrip(),
                const _MoreCountdowns(),
                const SizedBox(height: 16),
                const _QuickChips(),
                const SizedBox(height: 28),
                if (!inCamp) ...[
                  // Left camp: the daily camp timetable no longer applies.
                  const _SectionHeader(title: 'Announcements', route: '/announcements'),
                  const SizedBox(height: 12),
                  _AnnouncementsPreview(items: announcements.take(3).toList()),
                ] else if (isDesktop)
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      flex: 3,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const _SectionHeader(title: "Today's Schedule", route: '/schedule'),
                        const SizedBox(height: 12),
                        _SchedulePreview(items: todaysSchedule),
                      ]),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 2,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const _SectionHeader(title: 'Announcements', route: '/announcements'),
                        const SizedBox(height: 12),
                        _AnnouncementsPreview(items: announcements.take(2).toList()),
                      ]),
                    ),
                  ])
                else ...[
                  const _SectionHeader(title: "Today's Schedule", route: '/schedule'),
                  const SizedBox(height: 12),
                  _SchedulePreview(items: todaysSchedule),
                  const SizedBox(height: 28),
                  const _SectionHeader(title: 'Announcements', route: '/announcements'),
                  const SizedBox(height: 12),
                  _AnnouncementsPreview(items: announcements.take(2).toList()),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Header ───────────────────────────────────────────────────────────────────
String _greeting(int h) {
  if (h < 5) return 'Still up? 🌙';
  if (h < 12) return 'Good morning ☀️';
  if (h < 17) return 'Good afternoon 🌤️';
  if (h < 21) return 'Good evening 🌆';
  return 'Night vibes 🌙';
}

class _Header extends ConsumerWidget {
  const _Header({required this.campInfo, required this.pad});
  final CampInfoState campInfo;
  final double pad;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(campClockProvider).maybeWhen(data: (d) => d, orElse: CampTime.now);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(pad, 14, pad, 0),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_greeting(now.hour),
                  style: GoogleFonts.inter(
                      fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
              const SizedBox(height: 2),
              Text(campInfo.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w700, height: 1.15)),
            ]),
          ),
          _CircleBtn(
            icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            tooltip: 'Toggle theme',
            onTap: ref.read(themeModeProvider.notifier).toggle,
          ),
          const SizedBox(width: 8),
          _CircleBtn(
            icon: Icons.settings_rounded,
            tooltip: 'Settings',
            onTap: () => context.push('/settings'),
          ),
        ]),
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.icon, required this.onTap, required this.tooltip});
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: cs.surfaceVariant,
        shape: CircleBorder(side: BorderSide(color: cs.outline.withOpacity(0.5))),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(10), child: Icon(icon, size: 20)),
        ),
      ),
    );
  }
}

// ── Hero: ONE countdown, chosen by where the corper is ───────────────────────
//   in camp   → countdown to leaving camp (closing parade)
//   left camp → countdown to the real Passing Out Parade (certificate day)
class _HeroCountdown extends ConsumerWidget {
  const _HeroCountdown();

  double _progress(Duration left, Duration total) => total.inSeconds <= 0
      ? 1.0
      : (1 - left.inSeconds / total.inSeconds).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(campPhaseProvider);
    final batch = ref.watch(batchProvider);
    final info = ref.watch(campInfoProvider);

    if (phase == CampPhase.inCamp) {
      final left = ref.watch(campClosingCountdownProvider);
      return _CountdownCard(
        emoji: '🏠',
        title: 'Leaving Camp',
        sub: 'Closing parade · ${CampTime.date(batch.closing)}',
        chip: info.stateCode,
        colors: const [Color(0xFFFF8A3D), Color(0xFFE5484D), Color(0xFF6B1B3A)],
        accent: const Color(0xFFFFE08A),
        left: left,
        progress: _progress(left, batch.closing.difference(batch.start)),
        progressLabel: 'Camp progress',
        doneText: 'Freedom! 🎒',
      );
    }

    final left = ref.watch(popCountdownProvider);
    return _CountdownCard(
      emoji: '🎓',
      title: 'Passing Out Parade',
      sub: batch.popConfirmed
          ? CampTime.date(batch.popDate)
          : 'Estimated · ${CampTime.monthYear(batch.popDate)}',
      chip: batch.popConfirmed ? info.stateCode : 'ESTIMATE',
      colors: const [Color(0xFF00A651), Color(0xFF006633), Color(0xFF002D16)],
      accent: AppColors.nyscGold,
      left: left,
      progress: _progress(left, batch.popDate.difference(batch.closing)),
      progressLabel: 'Service year',
      doneText: 'Certificate day! 🎉',
    );
  }
}

class _CountdownCard extends StatelessWidget {
  const _CountdownCard({
    required this.emoji,
    required this.title,
    required this.sub,
    required this.chip,
    required this.colors,
    required this.accent,
    required this.left,
    required this.progress,
    required this.progressLabel,
    required this.doneText,
  });
  final String emoji, title, sub, chip, progressLabel, doneText;
  final List<Color> colors;
  final Color accent;
  final Duration left;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final done = left == Duration.zero;
    return Container(
      height: 236,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        boxShadow: [BoxShadow(color: colors[1].withOpacity(0.4), blurRadius: 28, offset: const Offset(0, 12))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(children: [
          Positioned(
            right: -10,
            bottom: -22,
            child: Opacity(opacity: 0.12, child: Text(emoji, style: const TextStyle(fontSize: 130))),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                _Pill(text: '$emoji  $title', bg: Colors.white.withOpacity(0.18), fg: Colors.white),
                const Spacer(),
                if (chip.isNotEmpty) _Pill(text: chip, bg: accent.withOpacity(0.25), fg: accent),
              ]),
              const SizedBox(height: 8),
              Text(sub, style: GoogleFonts.inter(color: Colors.white.withOpacity(0.75), fontSize: 12)),
              const Spacer(),
              if (done)
                Center(
                  child: Text(doneText,
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                )
              else
                Row(children: [
                  Expanded(child: _TimeTile(value: left.inDays.toString(), label: 'days')),
                  const SizedBox(width: 8),
                  Expanded(child: _TimeTile(value: left.inHours.remainder(24).toString().padLeft(2, '0'), label: 'hrs')),
                  const SizedBox(width: 8),
                  Expanded(child: _TimeTile(value: left.inMinutes.remainder(60).toString().padLeft(2, '0'), label: 'min')),
                  const SizedBox(width: 8),
                  Expanded(child: _TimeTile(value: left.inSeconds.remainder(60).toString().padLeft(2, '0'), label: 'sec')),
                ]),
              const Spacer(),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(progressLabel, style: GoogleFonts.inter(color: Colors.white.withOpacity(0.65), fontSize: 11)),
                Text('${(progress * 100).toStringAsFixed(0)}%',
                    style: GoogleFonts.inter(color: accent, fontSize: 11, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 6),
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
          ),
        ]),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.bg, required this.fg});
  final String text;
  final Color bg, fg;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: GoogleFonts.inter(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
      );
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({required this.value, required this.label});
  final String value, label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.14)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: GoogleFonts.poppins(
                    color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700, height: 1.1, fontFeatures: _tabular)),
          ),
          const SizedBox(height: 2),
          Text(label.toUpperCase(),
              style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.6), fontSize: 9, letterSpacing: 1.3, fontWeight: FontWeight.w600)),
        ]),
      );
}

// ── "Right now" strip, from the official camp timetable (in camp only) ──────
class _NowStrip extends ConsumerWidget {
  const _NowStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(campPhaseProvider) != CampPhase.inCamp) return const SizedBox.shrink();
    final cur = ref.watch(currentItemProvider);
    final item = cur.current ?? cur.next;
    if (item == null) return const SizedBox.shrink();
    final live = cur.current != null;
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: cs.surfaceVariant,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cs.outline.withOpacity(0.5)),
        ),
        child: Row(children: [
          Text(item.category.emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(live ? 'RIGHT NOW' : 'UP NEXT',
                  style: GoogleFonts.inter(
                      fontSize: 9, letterSpacing: 1.3, fontWeight: FontWeight.w700, color: AppColors.nyscGreenLight)),
              Text(item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            ]),
          ),
          Text(live ? fmtLeft(cur.left) : 'at ${item.startFmt}',
              style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
        ]),
      ),
    );
  }
}

// ── Dropdown with every other countdown ──────────────────────────────────────
class _MoreCountdowns extends ConsumerStatefulWidget {
  const _MoreCountdowns();
  @override
  ConsumerState<_MoreCountdowns> createState() => _MoreCountdownsState();
}

class _MoreCountdownsState extends ConsumerState<_MoreCountdowns> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final phase = ref.watch(campPhaseProvider);
    final rows = <Widget>[];

    if (phase == CampPhase.inCamp) {
      final meal = ref.watch(nextMealInfoProvider);
      final lights = ref.watch(lightsOutProvider);
      final pop = ref.watch(popCountdownProvider);
      final day = ref.watch(campDayProvider);
      rows.addAll([
        _MiniRow(emoji: '📅', label: 'Camp day', value: 'Day $day of $campLengthDays', color: AppColors.info),
        _MiniRow(emoji: '🍽️', label: '${meal.name} · ${meal.time}', value: fmtDuration(meal.left), color: AppColors.warning),
        _MiniRow(emoji: '💡', label: 'Lights out · 10:00 PM', value: fmtDuration(lights), color: AppColors.error),
        _MiniRow(emoji: '🎓', label: 'Passing Out Parade', value: '${pop.inDays} days', color: AppColors.nyscGreen),
      ]);
    } else {
      final batch = ref.watch(batchProvider);
      final now = ref.watch(campClockProvider).maybeWhen(data: (d) => d, orElse: CampTime.now);
      final total = batch.popDate.difference(batch.closing).inSeconds;
      final served = now.difference(batch.closing).inSeconds.clamp(0, total);
      final pct = total == 0 ? 100 : (served * 100 / total).round();
      final pop = ref.watch(popCountdownProvider);
      rows.addAll([
        _MiniRow(emoji: '🗓️', label: 'Days since camp', value: '${now.difference(batch.closing).inDays.clamp(0, 9999)}', color: AppColors.info),
        _MiniRow(emoji: '📈', label: 'Service year done', value: '$pct%', color: AppColors.warning),
        _MiniRow(emoji: '⏳', label: 'Months to POP', value: '${(pop.inDays / 30).ceil()}', color: AppColors.nyscGreen),
      ]);
    }

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceVariant,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outline.withOpacity(0.5)),
      ),
      child: Column(children: [
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              const Text('⏱️', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Expanded(
                child: Text('More countdowns',
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
              AnimatedRotation(
                turns: _open ? 0.5 : 0,
                duration: 250.ms,
                child: const Icon(Icons.keyboard_arrow_down_rounded),
              ),
            ]),
          ),
        ),
        AnimatedSize(
          duration: 250.ms,
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: _open
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                  child: Column(children: rows),
                )
              : const SizedBox(width: double.infinity),
        ),
      ]),
    );
  }
}

class _MiniRow extends StatelessWidget {
  const _MiniRow({required this.emoji, required this.label, required this.value, required this.color});
  final String emoji, label, value;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
            child: Text(emoji, style: const TextStyle(fontSize: 15)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary)),
          ),
          Text(value,
              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, fontFeatures: _tabular)),
        ]),
      );
}

// ── Quick access: one scrolling row instead of a big grid ────────────────────
class _QuickChips extends StatelessWidget {
  const _QuickChips();

  @override
  Widget build(BuildContext context) {
    final actions = [
      ('Camp Market', Icons.storefront_rounded, AppColors.nyscGreen, '/market'),
      ('Rant Board 🔥', Icons.forum_rounded, AppColors.error, '/rant'),
      ('Countdown', Icons.timer_rounded, AppColors.info, '/countdown'),
      ('Handbook', Icons.menu_book_rounded, AppColors.warning, '/handbook'),
      ('Camp Map', Icons.map_rounded, AppColors.parade, '/map'),
      ('Announcements', Icons.campaign_rounded, AppColors.nyscGold, '/announcements'),
    ];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final a = actions[i];
          return Material(
            color: a.$3.withOpacity(0.14),
            shape: StadiumBorder(side: BorderSide(color: a.$3.withOpacity(0.35))),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => context.go(a.$4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(children: [
                  Icon(a.$2, size: 18, color: a.$3),
                  const SizedBox(width: 8),
                  Text(a.$1, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Section header ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.route});
  final String title, route;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.go(route),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.nyscGreen.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text('See all',
                    style: GoogleFonts.inter(color: AppColors.nyscGreenLight, fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(width: 2),
                const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.nyscGreenLight),
              ]),
            ),
          ),
        ],
      );
}

// ── Schedule preview (3 items max) ───────────────────────────────────────────
class _SchedulePreview extends ConsumerWidget {
  const _SchedulePreview({required this.items});
  final List<ScheduleItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campMinuteProvider); // refresh NOW / past once a minute
    if (items.isEmpty) return const _Empty(emoji: '🏕️', msg: 'No activities today');
    // Only what's live or still to come, so the preview isn't stuck on 5:20 AM reveille.
    final upcoming = items.where((i) => !i.isPast).take(3).toList();
    if (upcoming.isEmpty) return const _Empty(emoji: '🌙', msg: "That's a wrap for today");
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: upcoming.map((item) {
        final color = AppColors.categoryColor(item.category.key);
        final isNow = item.isNow;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            SizedBox(
              width: 62,
              child: Text(item.startFmt,
                  style: GoogleFonts.inter(
                      fontSize: 12, fontWeight: FontWeight.w600, color: isNow ? color : AppColors.textSecondary)),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isNow ? color.withOpacity(0.14) : cs.surfaceVariant,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: isNow ? color.withOpacity(0.6) : cs.outline.withOpacity(0.6)),
                ),
                child: Row(children: [
                  Container(
                    width: 4,
                    height: 36,
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
                      const SizedBox(height: 2),
                      Row(children: [
                        Icon(Icons.place_rounded, size: 12, color: AppColors.textSecondary),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(item.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
                        ),
                      ]),
                    ]),
                  ),
                  if (isNow)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
                      child: Text('● NOW',
                          style: GoogleFonts.inter(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                    ).animate(onPlay: (c) => c.repeat(reverse: true)).fade(begin: 0.55, end: 1, duration: 800.ms),
                ]),
              ),
            ),
          ]),
        );
      }).toList(),
    );
  }
}

// ── Announcements preview ────────────────────────────────────────────────────
class _AnnouncementsPreview extends StatelessWidget {
  const _AnnouncementsPreview({required this.items});
  final List<dynamic> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const _Empty(emoji: '📭', msg: 'No announcements yet');
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: items.map((a) {
        final urgent = a.isUrgent as bool;
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: cs.surfaceVariant,
            border: Border.all(color: urgent ? AppColors.error.withOpacity(0.45) : cs.outline.withOpacity(0.6)),
            gradient: urgent
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.error.withOpacity(0.16), AppColors.error.withOpacity(0.03)],
                  )
                : null,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (urgent) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(8)),
                  child: Text('URGENT',
                      style: GoogleFonts.inter(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 8),
              ],
              if (a.isPinned) ...[
                const Icon(Icons.push_pin_rounded, size: 14, color: AppColors.nyscGold),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(a.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
              ),
            ]),
            const SizedBox(height: 6),
            Text(a.content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(fontSize: 12.5, height: 1.4, color: AppColors.textSecondary)),
          ]),
        );
      }).toList(),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.emoji, required this.msg});
  final String emoji, msg;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 6),
          Text(msg, style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13)),
        ]),
      );
}