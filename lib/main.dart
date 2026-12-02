
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testcode/core/utils/camp_time.dart';

import 'core/theme/app_theme.dart';
import 'features/announcements/screens/announcements_screen.dart';
import 'features/camp_map/screens/camp_map_screen.dart';
import 'features/countdown/screens/countdown_screen.dart';
import 'features/dashboard/screens/dashboard_screen.dart';
import 'features/handbook/screens/handbook_screen.dart';
import 'features/market/screens/market_screen.dart';
import 'features/rant_board/screens/rant_board_screen.dart';
import 'features/schedule/screens/schedule_screen.dart';
import 'features/settings/providers/settings_provider.dart';
import 'features/settings/screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CampTime.sync();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MyApp(),
    ),
  );
} // This closing brace was missing!

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/schedule',
      builder: (context, state) => const ScheduleScreen(),
    ),
    GoRoute(
      path: '/announcements',
      builder: (context, state) => const AnnouncementsScreen(),
    ),
    GoRoute(
      path: '/market',
      builder: (context, state) => const MarketScreen(),
    ),
    GoRoute(
      path: '/countdown',
      builder: (context, state) => const CountdownScreen(),
    ),
    GoRoute(
      path: '/rant',
      builder: (context, state) => const RantBoardScreen(),
    ),
    GoRoute(
      path: '/handbook',
      builder: (context, state) => const HandbookScreen(),
    ),
    GoRoute(
      path: '/map',
      builder: (context, state) => const CampMapScreen(),
    ),
  ],
);

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'NYSC Camp Companion',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: _router,
    );
  }
}
