import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:testcode/core/theme/app_colors.dart';
import 'package:testcode/features/settings/providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _codeCtrl;
  late TextEditingController _platoonCtrl;
  late TextEditingController _companyCtrl;
  late TextEditingController _campCtrl;

  @override
  void initState() {
    super.initState();
    final info = ref.read(campInfoProvider);
    _nameCtrl = TextEditingController(text: info.name);
    _codeCtrl = TextEditingController(text: info.stateCode);
    _platoonCtrl = TextEditingController(text: info.platoon);
    _companyCtrl = TextEditingController(text: info.company);
    _campCtrl = TextEditingController(text: info.campName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _platoonCtrl.dispose();
    _companyCtrl.dispose();
    _campCtrl.dispose();
    super.dispose();
  }

  void _save() {
    ref.read(campInfoProvider.notifier).update(
          name: _nameCtrl.text.trim(),
          stateCode: _codeCtrl.text.trim(),
          platoon: _platoonCtrl.text.trim(),
          company: _companyCtrl.text.trim(),
          campName: _campCtrl.text.trim(),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profile saved!', style: GoogleFonts.inter()),
        backgroundColor: AppColors.nyscGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final campInfo = ref.watch(campInfoProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Profile card
          _SectionCard(
            title: 'Your Profile',
            icon: Icons.person_rounded,
            children: [
              _Field(controller: _nameCtrl, label: 'Full Name', icon: Icons.badge_rounded),
              const SizedBox(height: 14),
              _Field(controller: _codeCtrl, label: 'State Code', icon: Icons.confirmation_number_rounded),
              const SizedBox(height: 14),
              _Field(controller: _platoonCtrl, label: 'Platoon', icon: Icons.groups_rounded),
              const SizedBox(height: 14),
              _Field(controller: _companyCtrl, label: 'Company', icon: Icons.flag_rounded),
              const SizedBox(height: 14),
              _Field(controller: _campCtrl, label: 'Camp Name', icon: Icons.location_city_rounded),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save Profile'),
                ),
              ),
            ],
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),

          const SizedBox(height: 16),

          // POP Date
          _SectionCard(
            title: 'POP Date',
            icon: Icons.event_rounded,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.nyscGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.calendar_month_rounded, color: AppColors.nyscGreenLight),
                ),
                title: Text('Passing Out Parade', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                subtitle: Text(
                  '${campInfo.popDate.day}/${campInfo.popDate.month}/${campInfo.popDate.year}',
                  style: GoogleFonts.inter(color: AppColors.nyscGreenLight),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: campInfo.popDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    builder: (ctx, child) => Theme(
                      data: Theme.of(ctx),
                      child: child!,
                    ),
                  );
                  if (picked != null) {
                    ref.read(campInfoProvider.notifier).update(popDate: picked);
                  }
                },
              ),
            ],
          ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.2),

          const SizedBox(height: 16),

          // Appearance
          _SectionCard(
            title: 'Appearance',
            icon: Icons.palette_rounded,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.nyscGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: AppColors.nyscGold,
                  ),
                ),
                title: Text('Dark Mode', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                subtitle: Text(isDark ? 'Currently on' : 'Currently off', style: GoogleFonts.inter()),
                value: isDark,
                activeColor: AppColors.nyscGreen,
                onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
              ),
            ],
          ).animate().fadeIn(duration: 400.ms, delay: 200.ms).slideY(begin: 0.2),

          const SizedBox(height: 16),

          // About
          _SectionCard(
            title: 'About CampMate',
            icon: Icons.info_rounded,
            children: [
              _InfoTile(label: 'Version', value: '1.0.0'),
              _InfoTile(label: 'Built for', value: 'NYSC Corps Members'),
              _InfoTile(label: 'Stack', value: 'Flutter + Riverpod'),
            ],
          ).animate().fadeIn(duration: 400.ms, delay: 300.ms).slideY(begin: 0.2),

          const SizedBox(height: 40),

          Center(
            child: Text(
              '🇳🇬  Serve Nigeria Proudly',
              style: GoogleFonts.poppins(
                color: AppColors.nyscGreenLight,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.icon, required this.children});
  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surfaceVariant,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.nyscGreenLight, size: 20),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.controller, required this.label, required this.icon});
  final TextEditingController controller;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              )),
        ],
      ),
    );
  }
}
