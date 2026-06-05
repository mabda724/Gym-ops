import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/theme.dart';
import '../../core/providers.dart';

class MobileBottomNav extends ConsumerWidget {
  const MobileBottomNav({super.key});

  static const _quickNav = [
    ('dashboard', 'Home', Icons.dashboard_rounded),
    ('members', 'Members', Icons.people_rounded),
    ('purchases', 'Sales', Icons.shopping_bag_rounded),
    ('schedule', 'Schedule', Icons.calendar_month_rounded),
    ('insights', 'AI', Icons.psychology_rounded),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPage = ref.watch(currentPageProvider);
    final isDark = ref.watch(isDarkProvider);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        border: Border(top: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, width: 0.5)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            children: _quickNav.map((nav) {
              final isActive = nav.$1 == currentPage;
              final clr = isActive ? AppColors.accent : (isDark ? AppColors.darkText3 : AppColors.lightText3);
              return Expanded(
                child: GestureDetector(
                  onTap: () => ref.read(currentPageProvider.notifier).state = nav.$1,
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(nav.$3, size: 20, color: clr),
                      const SizedBox(height: 3),
                      Text(nav.$2, style: GoogleFonts.inter(
                        color: clr, fontSize: 9, fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      )),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
