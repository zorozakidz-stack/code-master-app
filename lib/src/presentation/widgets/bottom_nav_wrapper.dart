import 'dart:ui';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';

class BottomNavWrapper extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const BottomNavWrapper({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        bottom: true,
        child: Container(
          height: 72, // Mission 5: 72dp Height
          margin: const EdgeInsets.symmetric(
              horizontal: 24, vertical: 12), // Mission 1 & 5
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.4)
                      : Colors.white.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: isDark ? 0.08 : 0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: BottomNavigationBar(
                  currentIndex: navigationShell.currentIndex,
                  onTap: (index) {
                    if (index == 0 && navigationShell.currentIndex == 0) {
                      navigationShell.goBranch(0,
                          initialLocation: true);
                    } else {
                      navigationShell.goBranch(index);
                    }
                  },
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  selectedItemColor: AppTheme.accentGold,
                  unselectedItemColor: isDark
                      ? const Color(0xFFB0B0B0)
                      : const Color(0xFF636E72),
                  selectedFontSize: 14,
                  unselectedFontSize: 12,
                  selectedLabelStyle:
                      const TextStyle(fontWeight: FontWeight.bold),
                  showUnselectedLabels: true,
                  type: BottomNavigationBarType.fixed,
                  iconSize: 28,
                  items: [
                    _buildNavItem(
                        Remix.home_4_line, Remix.home_4_fill, 'home'.tr(), 0),
                    _buildNavItem(Remix.book_open_line, Remix.book_open_fill,
                        'learn'.tr(), 1),
                    _buildNavItem(
                        Remix.flask_line, Remix.flask_fill, 'lab'.tr(), 2),
                    _buildNavItem(Remix.gamepad_line, Remix.gamepad_fill,
                        'games'.tr(), 3),
                    _buildNavItem(Remix.user_3_line, Remix.user_3_fill,
                        'profile'.tr(), 4),
                  ],
                ),
              ),
            ),
          ),
        ),
      )
          .animate()
          .fadeIn(duration: 800.ms)
          .slideY(begin: 0.5, end: 0, curve: Curves.easeOutCubic),
    );
  }

  BottomNavigationBarItem _buildNavItem(
      IconData inactiveIcon, IconData activeIcon, String label, int index) {
    bool isSelected = navigationShell.currentIndex == index;
    return BottomNavigationBarItem(
      icon: Icon(inactiveIcon, size: 28)
          .animate(target: isSelected ? 1 : 0)
          .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1)),
      activeIcon: Icon(activeIcon, size: 28, color: AppTheme.accentGold)
          .animate()
          .scale(duration: 300.ms, curve: Curves.easeOutBack),
      label: label,
    );
  }
}
