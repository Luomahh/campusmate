import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../models/market_listing.dart';
import '../providers/market_provider.dart';

class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listings = ref.watch(filteredMarketProvider);
    final catFilter = ref.watch(marketCatFilterProvider);
    final pad = Responsive.hPad(context);
    final cols = Responsive.gridCols(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Camp Market'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () => showSearch(context: context, delegate: _MarketSearch(ref)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddListing(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text('Sell Something', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      body: Column(children: [
        // Category filters
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: pad, vertical: 12),
          child: Row(children: [
            _CatChip(label: 'All', emoji: '🛒', selected: catFilter == null,
                onTap: () => ref.read(marketCatFilterProvider.notifier).state = null),
            const SizedBox(width: 8),
            ...MarketCategory.values.map((c) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _CatChip(
                label: c.label, emoji: c.emoji, selected: catFilter == c,
                onTap: () => ref.read(marketCatFilterProvider.notifier).state = catFilter == c ? null : c,
              ),
            )),
          ]),
        ),
        // Count
        Padding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          child: Row(children: [
            Text('${listings.length} listings', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13)),
          ]),
        ),
        const SizedBox(height: 8),
        // Grid
        Expanded(
          child: listings.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.storefront_outlined, size: 64, color: AppColors.textTertiary),
                  const SizedBox(height: 12),
                  Text('No listings yet', style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('Be the first to sell something!', style: GoogleFonts.inter(color: AppColors.textTertiary)),
                ]))
              : GridView.builder(
                  padding: EdgeInsets.symmetric(horizontal: pad, vertical: 4),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.75,
                  ),
                  itemCount: listings.length,
                  itemBuilder: (_, i) => _ListingCard(listing: listings[i], ref: ref)
                      .animate(delay: (i * 60).ms).fadeIn(duration: 350.ms).scale(begin: const Offset(0.95, 0.95)),
                ),
        ),
      ]),
    );
  }

  void _showAddListing(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddListingSheet(ref: ref),
    );
  }
}

class _CatChip extends StatelessWidget {
  const _CatChip({required this.label, required this.emoji, required this.selected, required this.onTap});
  final String label, emoji; final bool selected; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 200.ms,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.nyscGreen.withOpacity(0.18) : Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.nyscGreen : Theme.of(context).colorScheme.outline),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(label, style: GoogleFonts.inter(
            color: selected ? AppColors.nyscGreenLight : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400, fontSize: 13,
          )),
        ]),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.listing, required this.ref});
  final MarketListing listing; final WidgetRef ref;

  static const _catColors = {
    MarketCategory.food: AppColors.meal,
    MarketCategory.electronics: AppColors.info,
    MarketCategory.clothing: Color(0xFF9C27B0),
    MarketCategory.services: AppColors.warning,
    MarketCategory.books: Color(0xFF795548),
    MarketCategory.other: AppColors.textSecondary,
  };

  @override
  Widget build(BuildContext context) {
    final color = _catColors[listing.category] ?? AppColors.info;
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(color: cs.surfaceVariant, borderRadius: BorderRadius.circular(16), border: Border.all(color: cs.outline)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Category header
        Container(
          height: 90,
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [color.withOpacity(0.7), color.withOpacity(0.4)]),
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
          ),
          child: Center(child: Text(listing.category.emoji, style: const TextStyle(fontSize: 36))),
        ),
        Expanded(child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(listing.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(listing.sellerName, style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
            ]),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('₦${listing.price.toStringAsFixed(0)}', style: GoogleFonts.poppins(
                color: AppColors.nyscGreenLight, fontWeight: FontWeight.w700, fontSize: 16,
              )),
              const SizedBox(height: 6),
              SizedBox(width: double.infinity, child: ElevatedButton(
                onPressed: () => _callSeller(context, listing),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8), minimumSize: Size.zero),
                child: Text('Contact', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600)),
              )),
            ]),
          ]),
        )),
      ]),
    );
  }

  void _callSeller(BuildContext context, MarketListing l) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Contact Seller', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Seller: ${l.sellerName}', style: GoogleFonts.inter()),
          const SizedBox(height: 8),
          Row(children: [
            Text('Phone: ', style: GoogleFonts.inter()),
            GestureDetector(
              onTap: () { Clipboard.setData(ClipboardData(text: l.contact)); Navigator.pop(context); },
              child: Text(l.contact, style: GoogleFonts.inter(color: AppColors.nyscGreenLight, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.copy_rounded, size: 14, color: AppColors.textSecondary),
          ]),
        ]),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }
}

class _AddListingSheet extends ConsumerStatefulWidget {
  const _AddListingSheet({required this.ref});
  final WidgetRef ref;
  @override
  ConsumerState<_AddListingSheet> createState() => _AddListingSheetState();
}

class _AddListingSheetState extends ConsumerState<_AddListingSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  MarketCategory _cat = MarketCategory.other;
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _titleCtrl.dispose(); _descCtrl.dispose(); _priceCtrl.dispose();
    _contactCtrl.dispose(); _nameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    ref.read(marketProvider.notifier).add(MarketListing(
      id: const Uuid().v4(),
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      price: double.parse(_priceCtrl.text.trim()),
      category: _cat,
      contact: _contactCtrl.text.trim(),
      sellerName: _nameCtrl.text.trim(),
      createdAt: DateTime.now(),
    ));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Listing added!', style: GoogleFonts.inter()),
      backgroundColor: AppColors.nyscGreen,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      decoration: BoxDecoration(color: cs.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
      child: Form(key: _form, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: cs.outline, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 20),
        Text('New Listing', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 20),
        TextFormField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Title', prefixIcon: Icon(Icons.title_rounded)),
            validator: (v) => v == null || v.isEmpty ? 'Required' : null),
        const SizedBox(height: 12),
        TextFormField(controller: _descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description', prefixIcon: Icon(Icons.description_rounded))),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: TextFormField(controller: _priceCtrl, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price (₦)', prefixIcon: Icon(Icons.money_rounded)),
              validator: (v) => v == null || double.tryParse(v) == null ? 'Invalid price' : null)),
          const SizedBox(width: 12),
          Expanded(child: TextFormField(controller: _contactCtrl, keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone', prefixIcon: Icon(Icons.phone_rounded)),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null)),
        ]),
        const SizedBox(height: 12),
        TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Your Name', prefixIcon: Icon(Icons.person_rounded)),
            validator: (v) => v == null || v.isEmpty ? 'Required' : null),
        const SizedBox(height: 12),
        DropdownButtonFormField<MarketCategory>(
          value: _cat,
          decoration: const InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.category_rounded)),
          items: MarketCategory.values.map((c) => DropdownMenuItem(value: c, child: Text('${c.emoji} ${c.label}', style: GoogleFonts.inter()))).toList(),
          onChanged: (v) => setState(() => _cat = v!),
        ),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _submit, child: const Text('Post Listing'))),
      ])),
    );
  }
}

class _MarketSearch extends SearchDelegate<String> {
  _MarketSearch(this.ref);
  final WidgetRef ref;

  @override
  List<Widget> buildActions(BuildContext context) => [
    IconButton(icon: const Icon(Icons.clear), onPressed: () { query = ''; ref.read(marketSearchProvider.notifier).state = ''; })
  ];

  @override
  Widget buildLeading(BuildContext context) =>
      IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, ''));

  @override
  Widget buildResults(BuildContext context) {
    ref.read(marketSearchProvider.notifier).state = query;
    return _buildList(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    ref.read(marketSearchProvider.notifier).state = query;
    return _buildList(context);
  }

  Widget _buildList(BuildContext context) {
    final listings = ref.watch(filteredMarketProvider);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: listings.length,
      itemBuilder: (_, i) => ListTile(
        leading: Text(listings[i].category.emoji, style: const TextStyle(fontSize: 24)),
        title: Text(listings[i].title, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
        subtitle: Text('₦${listings[i].price.toStringAsFixed(0)} · ${listings[i].sellerName}', style: GoogleFonts.inter()),
      ),
    );
  }
}
