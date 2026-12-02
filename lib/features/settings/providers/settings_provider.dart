import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── Shared Preferences ──────────────────────────────────────────────────────
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError(),
);

// ── Theme Mode ───────────────────────────────────────────────────────────────
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ThemeModeNotifier(prefs);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._prefs)
      : super((_prefs.getBool('dark_mode') ?? true)
            ? ThemeMode.dark
            : ThemeMode.light);

  final SharedPreferences _prefs;

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _prefs.setBool('dark_mode', state == ThemeMode.dark);
  }
}

// ── Camp Info ────────────────────────────────────────────────────────────────
class CampInfoState {
  final String name;
  final String stateCode;
  final String platoon;
  final String company;
  final String campName;
  final DateTime popDate;

  const CampInfoState({
    required this.name,
    required this.stateCode,
    required this.platoon,
    required this.company,
    required this.campName,
    required this.popDate,
  });

  CampInfoState copyWith({
    String? name,
    String? stateCode,
    String? platoon,
    String? company,
    String? campName,
    DateTime? popDate,
  }) =>
      CampInfoState(
        name: name ?? this.name,
        stateCode: stateCode ?? this.stateCode,
        platoon: platoon ?? this.platoon,
        company: company ?? this.company,
        campName: campName ?? this.campName,
        popDate: popDate ?? this.popDate,
      );
}

final campInfoProvider =
    StateNotifierProvider<CampInfoNotifier, CampInfoState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return CampInfoNotifier(prefs);
});

class CampInfoNotifier extends StateNotifier<CampInfoState> {
  CampInfoNotifier(this._prefs)
      : super(CampInfoState(
          name: _prefs.getString('corps_name') ?? 'Corps Member',
          stateCode: _prefs.getString('state_code') ?? 'LA/24A/1234',
          platoon: _prefs.getString('platoon') ?? 'Platoon 3',
          company: _prefs.getString('company') ?? 'Company B',
          campName: _prefs.getString('camp_name') ??
              'NYSC Orientation Camp, Lagos',
          popDate: DateTime.parse(
            _prefs.getString('pop_date') ??
                DateTime.now()
                    .add(const Duration(days: 14))
                    .toIso8601String(),
          ),
        ));

  final SharedPreferences _prefs;

  void update({
    String? name,
    String? stateCode,
    String? platoon,
    String? company,
    String? campName,
    DateTime? popDate,
  }) {
    state = state.copyWith(
        name: name,
        stateCode: stateCode,
        platoon: platoon,
        company: company,
        campName: campName,
        popDate: popDate);
    if (name != null) _prefs.setString('corps_name', name);
    if (stateCode != null) _prefs.setString('state_code', stateCode);
    if (platoon != null) _prefs.setString('platoon', platoon);
    if (company != null) _prefs.setString('company', company);
    if (campName != null) _prefs.setString('camp_name', campName);
    if (popDate != null) _prefs.setString('pop_date', popDate.toIso8601String());
  }
}
