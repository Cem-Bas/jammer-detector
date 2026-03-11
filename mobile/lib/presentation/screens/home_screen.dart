import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/providers/ble_provider.dart';
import '../../domain/providers/jam_detection_provider.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

final _tabIndexProvider = StateProvider<int>((ref) => 0);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _screens = [
    DashboardScreen(),
    HistoryScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Auto-connect to paired Flipper on launch
    Future.microtask(() {
      ref.read(bleServiceProvider).autoConnect();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabIndex = ref.watch(_tabIndexProvider);

    // Keep jam detection provider alive
    ref.watch(jamDetectionProvider);

    return Scaffold(
      body: SafeArea(child: _screens[tabIndex]),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: BottomNavigationBar(
          currentIndex: tabIndex,
          onTap: (i) => ref.read(_tabIndexProvider.notifier).state = i,
          iconSize: 18,
          selectedFontSize: 9,
          unselectedFontSize: 9,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Theme.of(context).colorScheme.primary,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          items: const [
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 1),
                child: Icon(Icons.dashboard_outlined, size: 18),
              ),
              activeIcon: Padding(
                padding: EdgeInsets.only(bottom: 1),
                child: Icon(Icons.dashboard, size: 18),
              ),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 1),
                child: Icon(Icons.history_outlined, size: 18),
              ),
              activeIcon: Padding(
                padding: EdgeInsets.only(bottom: 1),
                child: Icon(Icons.history, size: 18),
              ),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 1),
                child: Icon(Icons.settings_outlined, size: 18),
              ),
              activeIcon: Padding(
                padding: EdgeInsets.only(bottom: 1),
                child: Icon(Icons.settings, size: 18),
              ),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
