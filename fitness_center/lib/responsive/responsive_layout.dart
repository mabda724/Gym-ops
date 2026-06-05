import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/config/theme.dart';
import '../core/providers.dart';

class ResponsiveLayout extends ConsumerWidget {
  final Widget sidebar;
  final Widget child;

  const ResponsiveLayout({super.key, required this.sidebar, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 768) {
          return _MobileLayout(sidebar: sidebar, child: child, ref: ref);
        }
        return _DesktopLayout(sidebar: sidebar, child: child);
      },
    );
  }
}

class _DesktopLayout extends StatelessWidget {
  final Widget sidebar;
  final Widget child;

  const _DesktopLayout({required this.sidebar, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          sidebar,
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  final Widget sidebar;
  final Widget child;
  final WidgetRef ref;

  const _MobileLayout({required this.sidebar, required this.child, required this.ref});

  static const _bottomNavItems = [
    {'key': 'dashboard', 'icon': Icons.dashboard_rounded, 'label': 'Home'},
    {'key': 'members', 'icon': Icons.people_rounded, 'label': 'Members'},
    {'key': 'purchases', 'icon': Icons.shopping_bag_rounded, 'label': 'Sales'},
    {'key': 'analytics', 'icon': Icons.bar_chart_rounded, 'label': 'Stats'},
    {'key': 'more', 'icon': Icons.menu_rounded, 'label': 'More'},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentPage = ref.watch(currentPageProvider);

    return Scaffold(
      drawer: Drawer(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        child: sidebar,
      ),
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: (isDark ? AppColors.darkBorder : AppColors.lightBorder).withValues(alpha: 0.5),
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _bottomNavItems.map((item) {
                final isActive = item['key'] == currentPage;
                return _MobileNavItem(
                  icon: item['icon'] as IconData,
                  label: item['label'] as String,
                  isActive: isActive,
                  onTap: () {
                    if (item['key'] == 'more') {
                      Scaffold.of(context).openDrawer();
                    } else {
                      ref.read(currentPageProvider.notifier).state = item['key'] as String;
                    }
                  },
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _MobileNavItem({required this.icon, required this.label, this.isActive = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.accent : const Color(0xFF00805A);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 20,
            color: isActive ? accent : (isDark ? AppColors.darkText3 : AppColors.lightText3),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 9,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? accent : (isDark ? AppColors.darkText3 : AppColors.lightText3),
            ),
          ),
        ],
      ),
    );
  }
}
