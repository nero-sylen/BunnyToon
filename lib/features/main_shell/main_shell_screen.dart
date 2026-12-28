import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/floating_bottom_nav.dart';
import '../../shared/widgets/platform_switcher.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  // Di Fase 5 tiap slot ini diganti ke HomeScreen, LibraryScreen, DiscoverScreen, SettingsScreen.
  final List<Widget> _pages = const <Widget>[
    _TabPlaceholder(label: 'Home'),
    _TabPlaceholder(label: 'Library'),
    _TabPlaceholder(label: 'Discover'),
    _TabPlaceholder(label: 'Setting'),
  ];

  void _openSearch() {
    // Disambungkan ke SearchScreen di Fase 5.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('SearchScreen akan disambungkan di Fase 5')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        titleSpacing: 16,
        title: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/bunnytoon_logo.png',
                width: 28,
                height: 28,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'B',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              AppConstants.appName,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(width: 10),
            const PlatformSwitcher(),
          ],
        ),
        actions: <Widget>[
          IconButton(
            onPressed: _openSearch,
            tooltip: 'Cari novel',
            icon: const Icon(
              LucideIcons.search,
              color: AppTheme.textPrimary,
              size: 21,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: FloatingBottomNav(
        currentIndex: _currentIndex,
        onTap: (int idx) => setState(() => _currentIndex = idx),
      ),
    );
  }
}

class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$label Screen',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }
}
