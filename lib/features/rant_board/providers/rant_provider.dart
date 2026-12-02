import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/rant.dart';
import '../../settings/providers/settings_provider.dart';

final rantCatFilterProvider = StateProvider<RantCategory?>((ref) => null);

final rantsProvider =
    StateNotifierProvider<RantNotifier, List<Rant>>((ref) {
  return RantNotifier(ref.watch(sharedPreferencesProvider));
});

final filteredRantsProvider = Provider<List<Rant>>((ref) {
  final all = ref.watch(rantsProvider);
  final cat = ref.watch(rantCatFilterProvider);
  final filtered = cat == null ? all : all.where((r) => r.category == cat).toList();
  return filtered..sort((a, b) {
    if (b.upvotes != a.upvotes) return b.upvotes.compareTo(a.upvotes);
    return b.createdAt.compareTo(a.createdAt);
  });
});

class RantNotifier extends StateNotifier<List<Rant>> {
  RantNotifier(this._prefs) : super([]) { _load(); }

  final SharedPreferences _prefs;
  final Set<String> _upvoted = {};

  void _load() {
    _upvoted.addAll(_prefs.getStringList('upvoted') ?? []);
    final raw = _prefs.getString('rants');
    if (raw != null) {
      try { state = (jsonDecode(raw) as List).map((j) => Rant.fromJson(j)).toList(); return; }
      catch (_) {}
    }
    state = _samples();
  }

  void _save() {
    _prefs.setString('rants', jsonEncode(state.map((r) => r.toJson()).toList()));
    _prefs.setStringList('upvoted', _upvoted.toList());
  }

  bool hasUpvoted(String id) => _upvoted.contains(id);

  void toggleUpvote(String id) {
    if (_upvoted.contains(id)) {
      _upvoted.remove(id);
      state = [for (final r in state) if (r.id == id) r.copyWith(upvotes: r.upvotes - 1) else r];
    } else {
      _upvoted.add(id);
      state = [for (final r in state) if (r.id == id) r.copyWith(upvotes: r.upvotes + 1) else r];
    }
    _save();
  }

  void add(Rant r) { state = [r, ...state]; _save(); }

  static List<Rant> _samples() => [
        Rant(id: 'r1', content: 'WHY IS THE CAMP FOOD ALWAYS THE SAME?? Beans every single morning like we are prisoners 😤 Even jail food has variety!', category: RantCategory.food, upvotes: 143, createdAt: DateTime.now().subtract(const Duration(hours: 3))),
        Rant(id: 'r2', content: 'Parade at 5:30 AM everyday but officials come to camp at 10 AM in AC cars. The irony! 🤣', category: RantCategory.parade, upvotes: 234, createdAt: DateTime.now().subtract(const Duration(hours: 5))),
        Rant(id: 'r3', content: 'Three weeks without stable electricity and we\'re paying camp fees. NEPA please remember us 🙏', category: RantCategory.accommodation, upvotes: 89, createdAt: DateTime.now().subtract(const Duration(hours: 8))),
        Rant(id: 'r4', content: 'MTN data in this camp is USELESS. I bought 10GB last week and I\'m still on 8GB because nothing loads 😂', category: RantCategory.network, upvotes: 312, createdAt: DateTime.now().subtract(const Duration(days: 1))),
        Rant(id: 'r5', content: 'I didn\'t spend 4 years in university to wake up at 5 AM to march. But honestly, the friendships here are worth it 🫂', category: RantCategory.parade, upvotes: 67, createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2))),
        Rant(id: 'r6', content: 'The mammy market suya is the ONLY thing keeping me sane in this camp. God bless mama suya 🙏❤️', category: RantCategory.food, upvotes: 456, createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 5))),
        Rant(id: 'r7', content: 'If you\'re bored, start a business! I\'ve made 15k in 2 weeks selling indomie and eggs. Camp is a goldmine 💰', category: RantCategory.boredom, upvotes: 178, createdAt: DateTime.now().subtract(const Duration(days: 2))),
        Rant(id: 'r8', content: 'The hostel bathrooms... I cannot even describe the experience. Someone please send help 😭', category: RantCategory.accommodation, upvotes: 203, createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 4))),
        Rant(id: 'r9', content: 'Camp officials confiscated my phone during parade because it was ringing. It was MY alarm telling me to go to the parade 💀', category: RantCategory.officials, upvotes: 389, createdAt: DateTime.now().subtract(const Duration(days: 3))),
      ];
}
