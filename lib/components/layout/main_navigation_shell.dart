import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../pages/home/home_screen.dart';
import '../../pages/explore/explore_screen.dart';
import '../../pages/game/play_screen.dart';
import '../../pages/social/leaderboard_screen.dart';
import '../../pages/profile/profile_screen.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  void _navigateToIndex(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(
        onNavigateToExplore: () => _navigateToIndex(1),
        onNavigateToPlay: () => _navigateToIndex(2),
      ),
      const ExploreScreen(),
      const PlayScreen(),
      const LeaderboardScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _navigateToIndex,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.surfaceElevated,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: _PlayIcon(),
            selectedIcon: _PlayIcon(),
            label: 'Play',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard_rounded),
            label: 'Rankings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _PlayIcon extends StatelessWidget {
  const _PlayIcon();
  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const LinearGradient(
        colors: [AppColors.primaryLight, AppColors.primary],
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: .25),
          blurRadius: 12,
        ),
      ],
    ),
    child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
  );
}
