import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../theme/bjt_colors.dart';

class BjtShell extends StatelessWidget {
  const BjtShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BjtColors.background,
      body: navigationShell,
      bottomNavigationBar: _BjtBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
      ),
    );
  }
}

class _BjtBottomNav extends StatelessWidget {
  const _BjtBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final void Function(int) onTap;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;

    const tabs = [
      _NavTab(icon: Icons.home_rounded, label: 'Home'),
      _NavTab(icon: Icons.grid_view_rounded, label: 'Strategy'),
      _NavTab(icon: Icons.emoji_events_rounded, label: 'Ranks'),
      _NavTab(icon: Icons.person_rounded, label: 'Profile'),
    ];

    return Container(
      padding: EdgeInsets.fromLTRB(24, 10, 24, bottom + 10),
      decoration: const BoxDecoration(
        color: BjtColors.surfaceDark,
        border: Border(
          top: BorderSide(color: BjtColors.borderSubtle, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: tabs.asMap().entries.map((e) {
          final i = e.key;
          final tab = e.value;
          final isActive = i == currentIndex;

          return GestureDetector(
            onTap: () => onTap(i),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: isActive
                  ? BoxDecoration(
                      gradient: BjtColors.brandGradient,
                      borderRadius: BorderRadius.circular(20),
                    )
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    tab.icon,
                    color: isActive
                        ? BjtColors.textPrimary
                        : BjtColors.textMuted,
                    size: 22,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    tab.label,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight:
                          isActive ? FontWeight.w700 : FontWeight.w500,
                      color: isActive
                          ? BjtColors.textPrimary
                          : BjtColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NavTab {
  const _NavTab({required this.icon, required this.label});
  final IconData icon;
  final String label;
}
