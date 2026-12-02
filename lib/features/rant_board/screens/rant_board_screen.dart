import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../models/rant.dart';
import '../providers/rant_provider.dart';

class RantBoardScreen extends ConsumerWidget {
  const RantBoardScreen({super.key});

  static const _catColors = <RantCategory, Color>{
    RantCategory.food: AppColors.meal,
    RantCategory.parade: AppColors.parade,
    RantCategory.officials: AppColors.warning,
    RantCategory.accommodation: Color(0xFF8D6E63),
    RantCategory.boredom: Color(0xFF26A69A),
    RantCategory.network: AppColors.info,
    RantCategory.other: AppColors.textSecondary,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rants = ref.watch(filteredRantsProvider);
    final catFilter = ref.watch(rantCatFilterProvider);
    final pad = Responsive.hPad(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rant Board 😤'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.error.withOpacity(0.3)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.lock_rounded, size: 12, color: AppColors.error),
                const SizedBox(width: 4),
                Text('Anonymous', style: GoogleFonts.inter(color: AppColors.error, fontSize: 11, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddRant(context, ref),
        backgroundColor: AppColors.error,
        icon: const Icon(Icons.edit_rounded),
        label: Text('Rant!', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      body: Column(children: [
        // Category filter
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: pad, vertical: 12),
          child: Row(children: [
            _RantChip(label: 'All 🔥', selected: catFilter == null,
                color: AppColors.error, onTap: () => ref.read(rantCatFilterProvider.notifier).state = null),
            const SizedBox(width: 8),
            ...RantCategory.values.map((c) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _RantChip(
                label: '${c.emoji} ${c.label}',
                color: _catColors[c] ?? AppColors.textSecondary,
                selected: catFilter == c,
                onTap: () => ref.read(rantCatFilterProvider.notifier).state = catFilter == c ? null : c,
              ),
            )),
          ]),
        ),
        // Top rant banner
        if (rants.isNotEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: pad),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.07),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.error.withOpacity(0.2)),
              ),
              child: Row(children: [
                const Icon(Icons.trending_up_rounded, color: AppColors.error, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(
                  'Top rant: "${rants.first.content.substring(0, rants.first.content.length.clamp(0, 60))}..."',
                  style: GoogleFonts.inter(fontSize: 12, color: AppColors.error),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                )),
              ]),
            ),
          ),
        const SizedBox(height: 8),
        // Rant list
        Expanded(
          child: rants.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('😴', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 12),
                  Text('Nothing to rant about?', style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 16)),
                  Text('Impressive! Camp must be perfect 😄', style: GoogleFonts.inter(color: AppColors.textTertiary)),
                ]))
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: pad, vertical: 4),
                  itemCount: rants.length,
                  itemBuilder: (_, i) => _RantCard(rant: rants[i], ref: ref, catColors: _catColors)
                      .animate(delay: (i * 60).ms).fadeIn(duration: 350.ms).slideY(begin: 0.1),
                ),
        ),
      ]),
    );
  }

  void _showAddRant(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => _AddRantSheet(ref: ref),
    );
  }
}

class _RantChip extends StatelessWidget {
  const _RantChip({required this.label, required this.selected, required this.color, required this.onTap});
  final String label; final bool selected; final Color color; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 200.ms,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.18) : Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : Theme.of(context).colorScheme.outline),
        ),
        child: Text(label, style: GoogleFonts.inter(
          color: selected ? color : AppColors.textSecondary,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400, fontSize: 13,
        )),
      ),
    );
  }
}

class _RantCard extends StatelessWidget {
  const _RantCard({required this.rant, required this.ref, required this.catColors});
  final Rant rant; final WidgetRef ref;
  final Map<RantCategory, Color> catColors;

  @override
  Widget build(BuildContext context) {
    final color = catColors[rant.category] ?? AppColors.textSecondary;
    final hasUpvoted = ref.watch(rantsProvider.notifier).hasUpvoted(rant.id);
    final cs = Theme.of(context).colorScheme;
    final diff = DateTime.now().difference(rant.createdAt);
    final timeAgo = diff.inMinutes < 60 ? '${diff.inMinutes}m ago'
        : diff.inHours < 24 ? '${diff.inHours}h ago' : '${diff.inDays}d ago';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cs.surfaceVariant, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Left accent
        Container(width: 5, decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
        )),
        Expanded(child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Category tag
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                child: Text('${rant.category.emoji} ${rant.category.label}',
                    style: GoogleFonts.inter(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
              const Spacer(),
              Text(timeAgo, style: GoogleFonts.inter(fontSize: 11, color: AppColors.textTertiary)),
            ]),
            const SizedBox(height: 10),
            Text(rant.content, style: GoogleFonts.inter(fontSize: 14, height: 1.5)),
            const SizedBox(height: 12),
            Row(children: [
              const Icon(Icons.person_outline_rounded, size: 13, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text('Anonymous Corps Member', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textTertiary)),
              const Spacer(),
              GestureDetector(
                onTap: () => ref.read(rantsProvider.notifier).toggleUpvote(rant.id),
                child: AnimatedContainer(
                  duration: 200.ms,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: hasUpvoted ? AppColors.error.withOpacity(0.12) : cs.surfaceVariant,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: hasUpvoted ? AppColors.error.withOpacity(0.4) : cs.outline),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(hasUpvoted ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                        size: 14, color: hasUpvoted ? AppColors.error : AppColors.textSecondary),
                    const SizedBox(width: 5),
                    Text(rant.upvotes.toString(), style: GoogleFonts.inter(
                      color: hasUpvoted ? AppColors.error : AppColors.textSecondary,
                      fontWeight: hasUpvoted ? FontWeight.w700 : FontWeight.w400, fontSize: 13,
                    )),
                  ]),
                ),
              ),
            ]),
          ]),
        )),
      ]),
    );
  }
}

class _AddRantSheet extends ConsumerStatefulWidget {
  const _AddRantSheet({required this.ref});
  final WidgetRef ref;
  @override
  ConsumerState<_AddRantSheet> createState() => _AddRantSheetState();
}

class _AddRantSheetState extends ConsumerState<_AddRantSheet> {
  final _ctrl = TextEditingController();
  RantCategory _cat = RantCategory.other;

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  void _submit() {
    if (_ctrl.text.trim().isEmpty) return;
    ref.read(rantsProvider.notifier).add(Rant(
      id: const Uuid().v4(),
      content: _ctrl.text.trim(),
      category: _cat,
      upvotes: 0,
      createdAt: DateTime.now(),
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      decoration: BoxDecoration(color: cs.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: cs.outline, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 20),
        Row(children: [
          Text('Drop Your Rant 😤', style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Text('100% Anonymous', style: GoogleFonts.inter(color: AppColors.error, fontSize: 11, fontWeight: FontWeight.w600))),
        ]),
        const SizedBox(height: 16),
        TextField(
          controller: _ctrl, maxLines: 4, maxLength: 300,
          decoration: const InputDecoration(hintText: 'What\'s bothering you? Let it out...', alignLabelWithHint: true),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<RantCategory>(
          value: _cat,
          decoration: const InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.category_rounded)),
          items: RantCategory.values.map((c) => DropdownMenuItem(value: c,
              child: Text('${c.emoji} ${c.label}', style: GoogleFonts.inter()))).toList(),
          onChanged: (v) => setState(() => _cat = v!),
        ),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
          child: Text('Post Rant 🔥', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        )),
      ]),
    );
  }
}
