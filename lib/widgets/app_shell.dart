import 'package:flutter/material.dart';
import '../screens/home_dashboard.dart';
import '../screens/world_clock_screen.dart';
import '../screens/alarm_screen.dart';
import '../screens/stopwatch_screen.dart';
import '../screens/calendar_screen.dart';
import '../screens/currency_screen.dart';
import '../screens/globe_screen.dart';
import '../screens/settings_screen.dart';

class AppShell extends StatefulWidget {
  final int initialIndex;

  const AppShell({super.key, this.initialIndex = 0});

  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell> {
  late int _currentIndex;

  final _screens = const [
    HomeDashboard(),
    WorldClockScreen(),
    AlarmScreen(),
    StopwatchScreen(),
    CalendarScreen(),
    CurrencyScreen(),
    GlobeScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void switchTab(int index) {
    if (index >= 0 && index < _screens.length) {
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: (isDark ? const Color(0xFF0A0A1A) : Colors.white).withValues(alpha: 0.95),
        border: Border(
          top: BorderSide(
            color: (isDark ? const Color(0xFF2A2A4A) : const Color(0xFFE8ECF0)).withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: Icons.dashboard, label: 'Home', index: 0, currentIndex: _currentIndex, onTap: () => switchTab(0)),
              _NavItem(icon: Icons.public, label: 'Clocks', index: 1, currentIndex: _currentIndex, onTap: () => switchTab(1)),
              _NavItem(icon: Icons.alarm, label: 'Alarms', index: 2, currentIndex: _currentIndex, onTap: () => switchTab(2)),
              _NavItem(icon: Icons.timer, label: 'Timer', index: 3, currentIndex: _currentIndex, onTap: () => switchTab(3)),
              _NavItem(icon: Icons.language, label: 'Globe', index: 6, currentIndex: _currentIndex, onTap: () => switchTab(6)),
              _NavItem(icon: Icons.settings, label: 'Settings', index: 7, currentIndex: _currentIndex, onTap: () => switchTab(7)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int currentIndex;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6C63FF).withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF6C63FF) : (Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF9E9EB8)
                  : const Color(0xFF6B7280)),
              size: 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFF6C63FF) : (Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF9E9EB8)
                    : const Color(0xFF6B7280)),
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
