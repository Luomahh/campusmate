import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/announcement.dart';
import '../../settings/providers/settings_provider.dart';

final platoonFilterProvider = StateProvider<String>((ref) => 'all');

final announcementsProvider =
    StateNotifierProvider<AnnouncementsNotifier, List<Announcement>>((ref) {
  return AnnouncementsNotifier(ref.watch(sharedPreferencesProvider));
});

final filteredAnnouncementsProvider = Provider<List<Announcement>>((ref) {
  final all = ref.watch(announcementsProvider);
  final filter = ref.watch(platoonFilterProvider);
  final filtered = filter == 'all'
      ? all
      : all.where((a) => a.platoon == 'all' || a.platoon == filter).toList();
  return filtered
    ..sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.timestamp.compareTo(a.timestamp);
    });
});

class AnnouncementsNotifier extends StateNotifier<List<Announcement>> {
  AnnouncementsNotifier(this._prefs) : super([]) {
    _load();
  }

  final SharedPreferences _prefs;

  void _load() {
    final raw = _prefs.getString('announcements');
    if (raw != null) {
      try {
        state = (jsonDecode(raw) as List).map((j) => Announcement.fromJson(j)).toList();
        return;
      } catch (_) {}
    }
    state = _samples();
  }

  void _save() =>
      _prefs.setString('announcements', jsonEncode(state.map((a) => a.toJson()).toList()));

  void togglePin(String id) {
    state = [for (final a in state) if (a.id == id) a.copyWith(isPinned: !a.isPinned) else a];
    _save();
  }

  void add(Announcement a) {
    state = [a, ...state];
    _save();
  }

  void remove(String id) {
    state = state.where((a) => a.id != id).toList();
    _save();
  }

  static List<Announcement> _samples() => [
        Announcement(
          id: 'a1', isPinned: true, isUrgent: true,
          title: '🚨 Clearance Form Submission — TODAY',
          content: 'All corps members must submit clearance forms at the admin block by 4 PM today. Failure to submit will affect your passing out status.',
          platoon: 'all', postedBy: 'Camp Director',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        Announcement(
          id: 'a2', isPinned: true,
          title: 'Cultural Night — Costumes Ready',
          content: 'Each platoon must prepare cultural costumes. The event is in 3 days. Represent at least one state culture.',
          platoon: 'all', postedBy: 'Activity Coordinator',
          timestamp: DateTime.now().subtract(const Duration(hours: 8)),
        ),
        Announcement(
          id: 'a3',
          title: 'Medical Screening — Platoon 3',
          content: 'Platoon 3 members should report to the camp clinic tomorrow at 8 AM. Bring your medical card.',
          platoon: '3', postedBy: 'Medical Officer',
          timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        ),
        Announcement(
          id: 'a4',
          title: 'Missing Khaki — OG/24B/5523',
          content: 'If you accidentally picked up a khaki uniform with state code OG/24B/5523, please return to the camp office.',
          platoon: 'all', postedBy: 'Anonymous',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
        ),
        Announcement(
          id: 'a5',
          title: 'Platoon 1 Football Match',
          content: 'Platoon 1 vs Platoon 2 at the sports complex tomorrow 3 PM. Come support!',
          platoon: '1', postedBy: 'Platoon 1 Captain',
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        ),
        Announcement(
          id: 'a6',
          title: 'Network Update',
          content: 'MTN and Airtel coverage improved in the northern hostel block. Try moving there for better signal.',
          platoon: 'all', postedBy: 'Camp ICT Officer',
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ];
}
