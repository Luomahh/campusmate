import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../providers/announcements_provider.dart';
import '../models/announcement.dart';

class AnnouncementsScreen extends ConsumerWidget {
  const AnnouncementsScreen({super.key});

  static const _platoons = ['all', '1', '2', '3', '4', '5'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(filteredAnnouncementsProvider);
    final filter = ref.watch(platoonFilterProvider);
    final pad = Responsive.hPad(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
      body: Column(children: [
        // Filter
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: pad, vertical: 10),
          child: Row(children: _platoons.map((p) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(p == 'all' ? 'All' : 'Platoon $p'),
              selected: filter == p,
              onSelected: (_) => ref.read(platoonFilterProvider.notifier).state = p,
              selectedColor: AppColors.nyscGreen.withOpacity(0.2),
              checkmarkColor: AppColors.nyscGreenLight,
            ),
          )).toList()),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.campaign_outlined, size: 64, color: AppColors.textTertiary),
                  const SizedBox(height: 12),
                  Text('No announcements yet', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
                ]))
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: pad, vertical: 8),
                  itemCount: items.length,
                  itemBuilder: (_, i) => _AnnouncementCard(item: items[i], ref: ref)
                      .animate(delay: (i * 60).ms).fadeIn(duration: 350.ms).slideY(begin: 0.15),
                ),
        ),
      ]),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({required this.item, required this.ref});
  final Announcement item; final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accentColor = item.isUrgent ? AppColors.error : (item.isPinned ? AppColors.nyscGold : AppColors.nyscGreenLight);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cs.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: item.isUrgent ? AppColors.error.withOpacity(0.4) : cs.outline),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.08),
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
          ),
          child: Row(children: [
            if (item.isUrgent) const Icon(Icons.warning_rounded, color: AppColors.error, size: 16),
            if (item.isPinned && !item.isUrgent) const Icon(Icons.push_pin_rounded, color: AppColors.nyscGold, size: 16),
            const SizedBox(width: 8),
            Expanded(child: Text(item.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14))),
            GestureDetector(
              onTap: () => ref.read(announcementsProvider.notifier).togglePin(item.id),
              child: Icon(item.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                  size: 18, color: item.isPinned ? AppColors.nyscGold : AppColors.textTertiary),
            ),
          ]),
        ),
        // Body
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.content, style: GoogleFonts.inter(fontSize: 13, height: 1.5)),
            const SizedBox(height: 10),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.nyscGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.platoon == 'all' ? '📢 All Corps Members' : '👥 Platoon ${item.platoon}',
                  style: GoogleFonts.inter(fontSize: 11, color: AppColors.nyscGreenLight, fontWeight: FontWeight.w500),
                ),
              ),
              const Spacer(),
              Text(
                _timeAgo(item.timestamp),
                style: GoogleFonts.inter(fontSize: 11, color: AppColors.textTertiary),
              ),
            ]),
            const SizedBox(height: 4),
            Text('Posted by: ${item.postedBy}',
                style: GoogleFonts.inter(fontSize: 11, color: AppColors.textTertiary)),
          ]),
        ),
      ]),
    );
  }

  String _timeAgo(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
