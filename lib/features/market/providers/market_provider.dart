import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/market_listing.dart';
import '../../settings/providers/settings_provider.dart';

final marketCatFilterProvider = StateProvider<MarketCategory?>((ref) => null);
final marketSearchProvider = StateProvider<String>((ref) => '');

final marketProvider =
    StateNotifierProvider<MarketNotifier, List<MarketListing>>((ref) {
  return MarketNotifier(ref.watch(sharedPreferencesProvider));
});

final filteredMarketProvider = Provider<List<MarketListing>>((ref) {
  final all = ref.watch(marketProvider);
  final cat = ref.watch(marketCatFilterProvider);
  final search = ref.watch(marketSearchProvider).toLowerCase();
  return all
      .where((l) => l.isAvailable)
      .where((l) => cat == null || l.category == cat)
      .where((l) =>
          search.isEmpty ||
          l.title.toLowerCase().contains(search) ||
          l.sellerName.toLowerCase().contains(search))
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
});

class MarketNotifier extends StateNotifier<List<MarketListing>> {
  MarketNotifier(this._prefs) : super([]) { _load(); }

  final SharedPreferences _prefs;

  void _load() {
    final raw = _prefs.getString('market');
    if (raw != null) {
      try {
        state = (jsonDecode(raw) as List).map((j) => MarketListing.fromJson(j)).toList();
        return;
      } catch (_) {}
    }
    state = _samples();
  }

  void _save() => _prefs.setString('market', jsonEncode(state.map((l) => l.toJson()).toList()));

  void add(MarketListing l) { state = [l, ...state]; _save(); }
  void remove(String id) { state = state.where((l) => l.id != id).toList(); _save(); }
  void markSold(String id) {
    state = [for (final l in state) if (l.id == id) l.copyWith(isAvailable: false) else l];
    _save();
  }

  static List<MarketListing> _samples() => [
        MarketListing(id: 'm1', title: 'Power Bank 20000mAh', description: 'Barely used. Essential for camp life when NEPA strikes.', price: 5500, category: MarketCategory.electronics, contact: '08012345678', sellerName: 'Chidi O.', createdAt: DateTime.now().subtract(const Duration(hours: 2))),
        MarketListing(id: 'm2', title: 'Jollof Rice + Protein (Plate)', description: 'Hot jollof rice with chicken or beef. Available 1 PM – 6 PM, Block C.', price: 1500, category: MarketCategory.food, contact: '08098765432', sellerName: 'Amaka Vendor', createdAt: DateTime.now().subtract(const Duration(hours: 4))),
        MarketListing(id: 'm3', title: 'Khaki Ironing Service', description: 'Get your khaki ironed before morning parade. 10 PM – 11 PM daily.', price: 300, category: MarketCategory.services, contact: '07011223344', sellerName: 'Victor Press', createdAt: DateTime.now().subtract(const Duration(hours: 6))),
        MarketListing(id: 'm4', title: 'Civil Engineering Textbooks (x4)', description: 'Selling cheap before POP.', price: 8000, category: MarketCategory.books, contact: '09055443322', sellerName: 'Emeka A.', createdAt: DateTime.now().subtract(const Duration(days: 1))),
        MarketListing(id: 'm5', title: 'White Camp Uniform (Medium)', description: 'Only worn twice. Very clean.', price: 2000, category: MarketCategory.clothing, contact: '08033445566', sellerName: 'Fatima B.', createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 3))),
        MarketListing(id: 'm6', title: 'Phone Charging Service', description: '₦100 per charge overnight. Room 12, Block A hostel.', price: 100, category: MarketCategory.services, contact: '07012345698', sellerName: 'John Electricity', createdAt: DateTime.now().subtract(const Duration(days: 2))),
        MarketListing(id: 'm7', title: 'Indomie + Egg (Hot)', description: 'Ready in 5 mins. Available 6 AM – 11 PM.', price: 500, category: MarketCategory.food, contact: '08055667788', sellerName: 'Mama Noodles', createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 4))),
      ];
}
