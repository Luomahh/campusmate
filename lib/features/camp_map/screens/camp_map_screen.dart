import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class CampMapScreen extends StatefulWidget {
  const CampMapScreen({super.key});
  @override
  State<CampMapScreen> createState() => _CampMapScreenState();
}

class _CampMapScreenState extends State<CampMapScreen> {
  _POI? _selected;

  static const _pois = [
    _POI('Parade Ground', Icons.flag_rounded, AppColors.parade, 0.5, 0.35,
        'Main assembly area. Morning parade 5:30 AM daily. Capacity: 3,000 corps members.'),
    _POI('Admin Block', Icons.business_rounded, AppColors.info, 0.75, 0.3,
        'Camp administrative offices. Camp Director office here. Open 8 AM – 4 PM weekdays.'),
    _POI('Male Hostels', Icons.hotel_rounded, Color(0xFF5C6BC0), 0.2, 0.25,
        'Blocks A–F for male corps members. Each room holds 20 people.'),
    _POI('Female Hostels', Icons.hotel_rounded, Color(0xFFE91E63), 0.8, 0.5,
        'Blocks G–M for female corps members. Each room holds 20 people.'),
    _POI('Camp Clinic', Icons.local_hospital_rounded, AppColors.error, 0.65, 0.65,
        'Open 24 hours. Handles all medical emergencies. Bring your NYSC ID.'),
    _POI('Mammy Market', Icons.storefront_rounded, AppColors.nyscGold, 0.3, 0.7,
        'Main market area. Food stalls, phone charging, barbershops, tailors. Open 6 AM – 10 PM.'),
    _POI('Canteen', Icons.restaurant_rounded, AppColors.meal, 0.5, 0.6,
        'Official camp canteen. Breakfast 7:30 AM, Lunch 1 PM, Dinner 6:30 PM.'),
    _POI('Sports Complex', Icons.sports_soccer_rounded, AppColors.sports, 0.2, 0.55,
        'Football pitch, volleyball court, athletics track. Inter-platoon competitions held here.'),
    _POI('Skills Center', Icons.build_rounded, AppColors.warning, 0.75, 0.7,
        'Skills acquisition training center. Register at the beginning of camp.'),
    _POI('Chapel / Mosque', Icons.church_rounded, Color(0xFF795548), 0.5, 0.15,
        'Sunday service 8 AM. Jumat prayers 1 PM Friday. Open for personal devotion.'),
    _POI('Main Gate', Icons.sensor_door_rounded, AppColors.textSecondary, 0.5, 0.9,
        'Main camp entrance. Security 24/7. All exceat must be stamped here.'),
    _POI('ICT Center', Icons.computer_rounded, Color(0xFF26A69A), 0.35, 0.4,
        'Computer training facility. Free access for corps members during free periods.'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Camp Map')),
      body: Column(children: [
        // Info banner
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.nyscGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.nyscGreen.withOpacity(0.3)),
          ),
          child: Row(children: [
            const Icon(Icons.info_rounded, color: AppColors.nyscGreenLight, size: 16),
            const SizedBox(width: 8),
            Expanded(child: Text('Tap any marker to see details', style: GoogleFonts.inter(color: AppColors.nyscGreenLight, fontSize: 13))),
          ]),
        ),
        // Map
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    onTapDown: (d) {
                      final rel = Offset(d.localPosition.dx / constraints.maxWidth, d.localPosition.dy / constraints.maxHeight);
                      _POI? hit;
                      for (final poi in _pois) {
                        final dx = (poi.relX - rel.dx).abs();
                        final dy = (poi.relY - rel.dy).abs();
                        if (dx < 0.06 && dy < 0.06) { hit = poi; break; }
                      }
                      setState(() => _selected = hit);
                    },
                    child: CustomPaint(
                      painter: _MapPainter(pois: _pois, selected: _selected, isDark: isDark),
                      child: const SizedBox.expand(),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        // POI detail card
        AnimatedSize(
          duration: 300.ms,
          curve: Curves.easeOut,
          child: _selected == null ? const SizedBox.shrink()
              : _POIDetail(poi: _selected!, onClose: () => setState(() => _selected = null))
                  .animate().fadeIn(duration: 300.ms).slideY(begin: 0.3),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({required this.pois, required this.selected, required this.isDark});
  final List<_POI> pois;
  final _POI? selected;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = isDark ? const Color(0xFF162040) : const Color(0xFFE8F5E9);
    final ground = isDark ? const Color(0xFF1A2B1A) : const Color(0xFFC8E6C9);
    final road = isDark ? const Color(0xFF2A3454) : const Color(0xFFBBDEFB);

    // Background
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = bg);

    // Grass areas
    canvas.drawRect(Rect.fromLTWH(size.width * 0.3, size.height * 0.15, size.width * 0.4, size.height * 0.35),
        Paint()..color = ground);
    canvas.drawRect(Rect.fromLTWH(size.width * 0.1, size.height * 0.5, size.width * 0.2, size.height * 0.25),
        Paint()..color = ground);

    // Roads
    final roadPaint = Paint()..color = road..strokeWidth = size.width * 0.04..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width * 0.5, 0), Offset(size.width * 0.5, size.height), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.5), Offset(size.width, size.height * 0.5), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.3), Offset(size.width, size.height * 0.3), roadPaint..strokeWidth = size.width * 0.02);

    // Camp boundary
    canvas.drawRect(Rect.fromLTWH(2, 2, size.width - 4, size.height - 4),
        Paint()..color = AppColors.nyscGreen..style = PaintingStyle.stroke..strokeWidth = 4);

    // POI markers
    for (final poi in pois) {
      final pos = Offset(size.width * poi.relX, size.height * poi.relY);
      final isSelected = poi == selected;
      final radius = isSelected ? 24.0 : 18.0;

      // Shadow
      canvas.drawCircle(pos + const Offset(2, 2), radius, Paint()..color = Colors.black.withOpacity(0.2)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));

      // Circle
      canvas.drawCircle(pos, radius, Paint()..color = poi.color);
      if (isSelected) {
        canvas.drawCircle(pos, radius + 4, Paint()..color = poi.color.withOpacity(0.3)..style = PaintingStyle.stroke..strokeWidth = 2);
      }

      // Icon (draw as text for simplicity, real app would use IconData paths)
      final tp = TextPainter(
        text: TextSpan(text: _iconToEmoji(poi.icon), style: const TextStyle(fontSize: 14)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));

      // Label
      if (isSelected) {
        final labelTp = TextPainter(
          text: TextSpan(text: poi.name, style: TextStyle(
            fontSize: 11, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black,
            shadows: [Shadow(blurRadius: 4, color: isDark ? Colors.black : Colors.white)],
          )),
          textDirection: TextDirection.ltr,
        )..layout();
        labelTp.paint(canvas, Offset(pos.dx - labelTp.width / 2, pos.dy + radius + 4));
      }
    }
  }

  String _iconToEmoji(IconData icon) {
    if (icon == Icons.flag_rounded) return '🚩';
    if (icon == Icons.business_rounded) return '🏢';
    if (icon == Icons.hotel_rounded) return '🏨';
    if (icon == Icons.local_hospital_rounded) return '🏥';
    if (icon == Icons.storefront_rounded) return '🏪';
    if (icon == Icons.restaurant_rounded) return '🍽️';
    if (icon == Icons.sports_soccer_rounded) return '⚽';
    if (icon == Icons.build_rounded) return '🔧';
    if (icon == Icons.church_rounded) return '⛪';
    if (icon == Icons.sensor_door_rounded) return '🚪';
    if (icon == Icons.computer_rounded) return '💻';
    return '📍';
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.selected != selected || old.isDark != isDark;
}

class _POIDetail extends StatelessWidget {
  const _POIDetail({required this.poi, required this.onClose});
  final _POI poi;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceVariant, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: poi.color.withOpacity(0.4)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: poi.color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(poi.icon, color: poi.color, size: 22)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(poi.name, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 4),
          Text(poi.description, style: GoogleFonts.inter(fontSize: 13, height: 1.4)),
        ])),
        IconButton(onPressed: onClose, icon: const Icon(Icons.close_rounded), iconSize: 20),
      ]),
    );
  }
}

class _POI {
  final String name, description;
  final IconData icon;
  final Color color;
  final double relX, relY;
  const _POI(this.name, this.icon, this.color, this.relX, this.relY, this.description);
}
