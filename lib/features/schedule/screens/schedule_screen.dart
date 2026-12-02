// lib/features/schedule/screens/schedule_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/camp_time.dart';
import '../../../core/utils/responsive.dart';
import '../../countdown/providers/countdown_provider.dart';
import '../providers/schedule_provider.dart';
import '../models/schedule_item.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});
  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _chipW = 66.0;
  final _scroll = ScrollController();

  DateTime _d(DateTime x) => DateTime.utc(x.year, x.month, x.day);

  @override
  void initState() {
    super.initState();
    // Open with today's chip in view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final first = _d(ref.read(batchProvider).start);
      final idx = ref.read(selectedDateProvider).difference(first).inDays;
      _scroll.jumpTo((idx * _chipW - 120).clamp(0.0, _scroll.position.maxScrollExtent).toDouble());
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(campMinuteProvider); // re-check LIVE / past once a minute
    final batch = ref.watch(batchProvider);
    final selected = ref.watch(selectedDateProvider);
    final today = ref.watch(todayDateProvider);
    final filter = ref.watch(scheduleFilterProvider);
    final items = ref.watch(dayScheduleProvider(selected));
    final pad = Responsive.hPad(context);

    final first = _d(batch.start);
    final last = _d(batch.closing);
    final campDays = last.difference(first).inDays + 1;
    final dayNo = selected.difference(first).inDays + 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Camp Schedule')),
      body: Column(children: [
        // Day selector: every camp day, 4 Nov → 24 Nov
        Container(
          color: Theme.of(context).colorScheme.surface,
          child: SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: pad, vertical: 12),
            child: Row(
              children: List.generate(campDays, (i) {
                final date = first.add(Duration(days: i));
                final isSelected = date == selected;
                final isToday = date == today;
                final cs = Theme.of(context).colorScheme;
                return GestureDetector(
                  onTap: () => ref.read(selectedDateProvider.notifier).state = date,
                  child: AnimatedContainer(
                    duration: 220.ms,
                    width: _chipW - 8,
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.nyscGreen : cs.surfaceVariant,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: isSelected
                              ? AppColors.nyscGreen
                              : (isToday ? AppColors.nyscGreenLight : cs.outline)),
                    ),
                    child: Column(children: [
                      Text(_days[date.weekday - 1],
                          style: GoogleFonts.inter(
                            color: isSelected ? Colors.white : (isToday ? AppColors.nyscGreenLight : AppColors.textSecondary),
                            fontWeight: isSelected || isToday ? FontWeight.w700 : FontWeight.w400,
                            fontSize: 12,
                          )),
                      const SizedBox(height: 2),
                      Text('${date.day}',
                          style: GoogleFonts.poppins(
                            color: isSelected ? Colors.white : null,
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                          )),
                      if (isToday)
                        Container(
                          margin: const EdgeInsets.only(top: 3),
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                              color: isSelected ? Colors.white : AppColors.nyscGreenLight, shape: BoxShape.circle),
                        )
                      else
                        const SizedBox(height: 7),
                    ]),
                  ),
                );
              }),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(pad, 4, pad, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Day $dayNo of $campDays · ${CampTime.date(selected)}',
                style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          ),
        ),
        // Category filter
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: pad, vertical: 10),
          child: Row(children: [
            _FilterChip(
                label: 'All', selected: filter == null, onTap: () => ref.read(scheduleFilterProvider.notifier).state = null),
            const SizedBox(width: 8),
            ...ScheduleCategory.values.map((c) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _FilterChip(
                    label: c.label,
                    color: AppColors.categoryColor(c.key),
                    selected: filter == c,
                    onTap: () => ref.read(scheduleFilterProvider.notifier).state = filter == c ? null : c,
                  ),
                )),
          ]),
        ),
        // Timeline
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.event_busy_rounded, size: 64, color: AppColors.textTertiary),
                  const SizedBox(height: 12),
                  Text('No activities', style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 16)),
                ]))
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: pad, vertical: 8),
                  itemCount: items.length,
                  itemBuilder: (_, i) => _ScheduleCard(item: items[i], index: i)
                      .animate(delay: (i * 40).ms)
                      .fadeIn(duration: 300.ms)
                      .slideX(begin: -0.08),
                ),
        ),
      ]),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap, this.color});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.nyscGreen;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 200.ms,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c.withOpacity(0.18) : Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? c : Theme.of(context).colorScheme.outline),
        ),
        child: Text(label,
            style: GoogleFonts.inter(
              color: selected ? c : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              fontSize: 13,
            )),
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.item, required this.index});
  final ScheduleItem item;
  final int index;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.categoryColor(item.category.key);
    final isNow = item.isNow;
    final isPast = item.isPast;
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isNow ? color.withOpacity(0.1) : cs.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isNow ? color.withOpacity(0.5) : cs.outline),
      ),
      child: IntrinsicHeight(
        child: Row(children: [
          // Color bar (stretches to card height, so long titles don't break it)
          Container(
            width: 5,
            decoration: BoxDecoration(
              color: isPast ? color.withOpacity(0.3) : color,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
            ),
          ),
          // Time column
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.startFmt,
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700, fontSize: 13, color: isPast ? AppColors.textTertiary : color)),
              const SizedBox(height: 2),
              Text(item.endFmt, style: GoogleFonts.inter(fontSize: 11, color: AppColors.textTertiary)),
            ]),
          ),
          VerticalDivider(width: 1, thickness: 1, color: cs.outline),
          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text(item.title,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: isPast ? AppColors.textSecondary : null,
                        )),
                  ),
                  if (isNow)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
                      child: Text('LIVE',
                          style: GoogleFonts.inter(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                    ),
                ]),
                const SizedBox(height: 4),
                Wrap(spacing: 10, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.location_on_outlined, size: 12, color: AppColors.textTertiary),
                    const SizedBox(width: 3),
                    Text(item.location, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
                  ]),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 4, height: 4, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 6),
                    Text(item.category.label,
                        style: GoogleFonts.inter(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
                  ]),
                ]),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(item.description,
                      style: GoogleFonts.inter(fontSize: 11, color: AppColors.textTertiary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}