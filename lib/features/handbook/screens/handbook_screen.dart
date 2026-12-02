import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';

class HandbookScreen extends StatefulWidget {
  const HandbookScreen({super.key});
  @override
  State<HandbookScreen> createState() => _HandbookScreenState();
}

class _HandbookScreenState extends State<HandbookScreen> {
  String _search = '';

  static const _sections = [
    _Section(title: '📋 Corps Member Rights', icon: Icons.verified_user_rounded, color: AppColors.info, items: [
      _Item('Monthly Allowance', 'Corps members are entitled to a monthly allowance from the federal government (currently ₦33,000). This is non-negotiable.'),
      _Item('Free Healthcare', 'You are entitled to free medical care at any government hospital with your NYSC ID card during your service year.'),
      _Item('Housing Allowance', 'If your place of primary assignment does not provide accommodation, you are entitled to a housing allowance.'),
      _Item('Transport Allowance', 'You are entitled to free or subsidized transportation to your PPA.'),
      _Item('Safe Environment', 'The NYSC has a duty to ensure your safety and welfare throughout your service year.'),
      _Item('Right to Complain', 'You have the right to report any mistreatment or violation of your rights to the NYSC directorate.'),
    ]),
    _Section(title: '⚠️ Rules & Regulations', icon: Icons.gavel_rounded, color: AppColors.warning, items: [
      _Item('Uniform Code', 'The white NYSC vest must be worn for morning parade. Khaki uniform is worn for special occasions. Flip flops are strictly prohibited at the parade ground.'),
      _Item('Camp Boundaries', 'Corps members must not leave the camp without written permission from the camp commandant. Absconding is a serious offense.'),
      _Item('Lights Out', 'Lights out is at 10:30 PM. All corps members must be in their hostels by this time. Failure to comply attracts penalties.'),
      _Item('Mobile Devices', 'Phones must be on silent mode during parade and lectures. Using phones during parade attracts confiscation.'),
      _Item('Alcohol & Substances', 'Alcohol and illegal substances are strictly prohibited in the camp. Offenders face immediate dismissal from camp.'),
      _Item('Fighting', 'Fighting or violent conduct is a serious offense punishable by suspension or dismissal from the program.'),
    ]),
    _Section(title: '💰 Allowances', icon: Icons.payments_rounded, color: AppColors.nyscGreen, items: [
      _Item('Monthly Allowance', '₦33,000 per month (federal government stipend). Paid directly to your registered bank account.'),
      _Item('State Allowance', 'Some states offer additional allowances ranging from ₦5,000 to ₦30,000 depending on the state.'),
      _Item('PPA Allowance', 'Some PPAs offer corps members additional pay. This varies by organization and is not mandated by NYSC.'),
      _Item('Skills Training', 'Free skills acquisition training is available during and after orientation camp.'),
    ]),
    _Section(title: '📞 Important Contacts', icon: Icons.contact_phone_rounded, color: AppColors.error, items: [
      _Item('NYSC Headquarters', '09-4618439 | info@nysc.gov.ng'),
      _Item('Camp Director', 'Report to the Admin Block. Available 8 AM – 4 PM weekdays.'),
      _Item('Camp Clinic', 'Open 24 hours. Located at the northern end of the camp.'),
      _Item('Security Post', 'Main gate security. Available 24/7 for emergencies.'),
      _Item('Emergency', '112 (national emergency) | 199 (police)'),
    ]),
    _Section(title: '🗓️ Camp Activities Guide', icon: Icons.event_rounded, color: AppColors.parade, items: [
      _Item('Morning Parade', 'Daily from 5:30 AM. Wear your white vest. The platoon with the best drill may earn exemptions.'),
      _Item('Lectures', 'Various topics: civic education, entrepreneurship, legal rights, drug awareness. Attendance is mandatory.'),
      _Item('Skills Acquisition', 'Register for practical skills training: tailoring, bead-making, photography, ICT, etc.'),
      _Item('Sports', 'Inter-platoon competitions are held. Represent your platoon and win prizes.'),
      _Item('Cultural Night', 'Each platoon performs a cultural presentation. This is one of the most memorable events.'),
      _Item('Bonfire Night', 'Evening social event with music, performances, and competitions.'),
    ]),
    _Section(title: '❓ FAQs', icon: Icons.help_rounded, color: Color(0xFF9C27B0), items: [
      _Item('Can I use my phone in camp?', 'Yes, but keep it on silent during parade and lectures. Using it during parade attracts penalties.'),
      _Item('What if I get sick?', 'Report to the camp clinic immediately. You are entitled to free medical care.'),
      _Item('Can I leave camp on weekends?', 'Only with a valid exceat signed by the camp commandant. Leaving without permission is a serious offense.'),
      _Item('What happens if I miss parade?', 'Absconding from parade attracts punishments like extra laps, push-ups, or report to the commandant.'),
      _Item('How do I register for skills training?', 'Visit the Skills Acquisition Center and register for the available programs at the beginning of camp.'),
      _Item('What are exceat rules?', 'An exceat allows you to leave camp temporarily. You must return before 10 PM the same day unless stated otherwise.'),
    ]),
  ];

  List<_Section> get _filtered {
    if (_search.isEmpty) return _sections;
    final q = _search.toLowerCase();
    return _sections.map((s) {
      final filteredItems = s.items.where((i) =>
          i.title.toLowerCase().contains(q) || i.content.toLowerCase().contains(q)).toList();
      if (filteredItems.isEmpty && !s.title.toLowerCase().contains(q)) return null;
      return _Section(title: s.title, icon: s.icon, color: s.color, items: filteredItems.isEmpty ? s.items : filteredItems);
    }).whereType<_Section>().toList();
  }

  @override
  Widget build(BuildContext context) {
    final pad = Responsive.hPad(context);
    final sections = _filtered;

    return Scaffold(
      appBar: AppBar(title: const Text('NYSC Handbook')),
      body: Column(children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: pad, vertical: 12),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              hintText: 'Search rules, rights, contacts...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
        ),
        Expanded(child: sections.isEmpty
            ? Center(child: Text('Nothing found for "$_search"', style: GoogleFonts.inter(color: AppColors.textSecondary)))
            : ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: pad, vertical: 4),
                itemCount: sections.length,
                itemBuilder: (_, i) => _SectionExpansion(section: sections[i])
                    .animate(delay: (i * 60).ms).fadeIn(duration: 350.ms).slideY(begin: 0.1),
              )),
      ]),
    );
  }
}

class _SectionExpansion extends StatefulWidget {
  const _SectionExpansion({required this.section});
  final _Section section;
  @override
  State<_SectionExpansion> createState() => _SectionExpansionState();
}

class _SectionExpansionState extends State<_SectionExpansion> {
  bool _expanded = false;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = widget.section;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: cs.surfaceVariant, borderRadius: BorderRadius.circular(16), border: Border.all(color: cs.outline)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          onExpansionChanged: (v) => setState(() => _expanded = v),
          leading: Container(padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: s.color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
              child: Icon(s.icon, color: s.color, size: 20)),
          title: Text(s.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
          trailing: AnimatedRotation(
            turns: _expanded ? 0.5 : 0, duration: 200.ms,
            child: Icon(Icons.keyboard_arrow_down_rounded, color: s.color),
          ),
          children: s.items.map((item) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: s.color.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: s.color.withOpacity(0.15)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: s.color)),
                const SizedBox(height: 6),
                Text(item.content, style: GoogleFonts.inter(fontSize: 13, height: 1.5)),
              ]),
            ),
          )).toList(),
        ),
      ),
    );
  }
}

class _Section {
  final String title;
  final IconData icon;
  final Color color;
  final List<_Item> items;
  const _Section({required this.title, required this.icon, required this.color, required this.items});
}

class _Item {
  final String title, content;
  const _Item(this.title, this.content);
}
