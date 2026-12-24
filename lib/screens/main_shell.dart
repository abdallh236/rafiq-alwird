import 'package:flutter/material.dart';
import 'package:rafiq_alwird/core/app_theme.dart';
import 'package:rafiq_alwird/screens/adaptive_wird_screen.dart';
import 'package:rafiq_alwird/screens/auth_screen.dart';
import 'package:rafiq_alwird/screens/home_screen.dart';
import 'package:rafiq_alwird/screens/khatma_screen.dart';
import 'package:rafiq_alwird/screens/moods_screen.dart';
import 'package:rafiq_alwird/screens/prayer_times_screen.dart';
import 'package:rafiq_alwird/screens/quran_screen.dart';
import 'package:rafiq_alwird/screens/tasbih_screen.dart';

class MainShell extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const MainShell({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final _titles = [
    'وردك المرن',
    'المصحف الشريف',
    'الأذكار والأدعية',
    'السبحة الإلكترونية',
    'مساحة الطمأنينة',
  ];

  void _openScreen(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            Directionality(textDirection: TextDirection.rtl, child: screen),
      ),
    );
  }

  Widget _buildHeaderButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    double leftMargin = 6,
  }) {
    final color = widget.isDarkMode ? AppTheme.goldAccent : AppTheme.emerald;
    return Container(
      margin: EdgeInsets.only(left: leftMargin),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: color, size: 20),
        tooltip: tooltip,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const AdaptiveWirdScreen(),
      const QuranScreen(),
      const HomeScreen(),
      const TasbihScreen(),
      const MoodsScreen(),
    ];

    return Scaffold(
      extendBody: true,
      appBar: _currentIndex == 2
          ? null
          : AppBar(
              title: Text(
                _titles[_currentIndex],
                style: TextStyle(
                  color: widget.isDarkMode
                      ? AppTheme.goldAccent
                      : AppTheme.emerald,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              actions: [
                _buildHeaderButton(
                  icon: Icons.groups_rounded,
                  tooltip: 'الختمات الجماعية',
                  onPressed: () => _openScreen(const KhatmaScreen()),
                ),
                _buildHeaderButton(
                  icon: Icons.person_rounded,
                  tooltip: 'حسابي',
                  onPressed: () => _openScreen(const AuthScreen()),
                ),
                _buildHeaderButton(
                  icon: Icons.access_time_filled_rounded,
                  tooltip: 'مواقيت الصلاة',
                  onPressed: () => _openScreen(const PrayerTimesScreen()),
                ),
                _buildHeaderButton(
                  icon: widget.isDarkMode
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  tooltip: 'تبديل الوضع الليلي',
                  onPressed: widget.onToggleTheme,
                  leftMargin: 10,
                ),
              ],
            ),
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 14),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: widget.isDarkMode ? const Color(0xFF1A2220) : Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: (widget.isDarkMode ? Colors.white : AppTheme.emerald)
                  .withValues(alpha: 0.08),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: widget.isDarkMode ? 0.45 : 0.1,
                ),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(0, Icons.auto_awesome_rounded, 'الورد'),
              _buildNavItem(1, Icons.import_contacts_rounded, 'المصحف'),
              _buildNavItem(2, Icons.menu_book_rounded, 'الأذكار'),
              _buildNavItem(3, Icons.touch_app_rounded, 'السبحة'),
              _buildNavItem(4, Icons.spa_rounded, 'طمأنينة'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final active = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        padding: EdgeInsets.symmetric(
          horizontal: active ? 14 : 10,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: active ? AppTheme.emerald : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 21,
              color: active
                  ? AppTheme.goldAccent
                  : (widget.isDarkMode ? Colors.white54 : Colors.grey.shade600),
            ),
            if (active) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
