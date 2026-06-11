import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/theme.dart';
import '../../core/providers.dart';

class SearchOverlay extends ConsumerStatefulWidget {
  const SearchOverlay({super.key});

  @override
  ConsumerState<SearchOverlay> createState() => _SearchOverlayState();
}

class _SearchOverlayState extends ConsumerState<SearchOverlay> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<_SearchItem> _getItems() {
    return [
      _SearchItem('Dashboard', Icons.dashboard_rounded, 'dashboard', 'Main overview'),
      _SearchItem('Members', Icons.people_rounded, 'members', 'Manage gym members'),
      _SearchItem('Subscriptions', Icons.card_membership_rounded, 'subscriptions', 'Plans & billing'),
      _SearchItem('Coaches', Icons.school_rounded, 'coaches', 'Coach directory'),
      _SearchItem('Schedule', Icons.calendar_month_rounded, 'schedule', 'Class timetable'),
      _SearchItem('Purchases', Icons.shopping_bag_rounded, 'purchases', 'Point of sale'),
      _SearchItem('Analytics', Icons.bar_chart_rounded, 'analytics', 'Reports & data'),
      _SearchItem('AI Insights', Icons.psychology_rounded, 'insights', 'Smart recommendations'),
      _SearchItem('Users', Icons.manage_accounts_rounded, 'users', 'User management'),
      _SearchItem('License', Icons.verified_rounded, 'licensing', 'License info'),
      _SearchItem('Access Control', Icons.lock_rounded, 'access', 'Roles & permissions'),
      _SearchItem('Security', Icons.shield_rounded, 'security', 'Security settings'),
      _SearchItem('Email Reports', Icons.email_rounded, 'email', 'Email configuration'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkProvider);
    final items = _getItems();
    final filtered = _query.isEmpty
        ? items
        : items.where((i) => i.label.toLowerCase().contains(_query.toLowerCase())).toList();

    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Scaffold(
        backgroundColor: Colors.black.withValues(alpha: 0.5),
        body: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: 520,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 40)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Search input
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, size: 20, color: isDark ? AppColors.darkText3 : AppColors.lightText3),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            onChanged: (v) => setState(() => _query = v),
                            style: GoogleFonts.inter(color: isDark ? AppColors.darkText : AppColors.lightText, fontSize: 15),
                            decoration: InputDecoration(
                              hintText: 'Search pages, features...',
                              hintStyle: GoogleFonts.inter(color: isDark ? AppColors.darkText3 : AppColors.lightText3, fontSize: 15),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 18),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('ESC', style: GoogleFonts.inter(color: isDark ? AppColors.darkText3 : AppColors.lightText3, fontSize: 10, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  // Results
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('No results found', style: GoogleFonts.inter(color: isDark ? AppColors.darkText3 : AppColors.lightText3, fontSize: 13)),
                    )
                  else
                    Material(
                      type: MaterialType.transparency,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 360),
                        child: ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: filtered.length,
                          itemBuilder: (ctx, i) {
                            final item = filtered[i];
                            return ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                              leading: Container(
                                width: 36, height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(item.icon, size: 18, color: AppColors.accent),
                              ),
                              title: Text(item.label, style: GoogleFonts.inter(color: isDark ? AppColors.darkText : AppColors.lightText, fontSize: 13, fontWeight: FontWeight.w600)),
                              subtitle: Text(item.description, style: GoogleFonts.inter(color: isDark ? AppColors.darkText3 : AppColors.lightText3, fontSize: 11)),
                              trailing: Icon(Icons.arrow_forward_ios_rounded, size: 12, color: isDark ? AppColors.darkText3 : AppColors.lightText3),
                              onTap: () {
                                ref.read(currentPageProvider.notifier).state = item.page;
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  // Footer
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                    ),
                    child: Row(children: [
                      Icon(Icons.keyboard_rounded, size: 14, color: isDark ? AppColors.darkText3 : AppColors.lightText3),
                      const SizedBox(width: 6),
                      Text('Navigate with ↑↓  •  Select with ↵', style: GoogleFonts.inter(color: isDark ? AppColors.darkText3 : AppColors.lightText3, fontSize: 10)),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchItem {
  final String label;
  final IconData icon;
  final String page;
  final String description;
  const _SearchItem(this.label, this.icon, this.page, this.description);
}

// Keyboard shortcut handler
class SearchShortcutHandler extends StatefulWidget {
  final Widget child;
  const SearchShortcutHandler({super.key, required this.child});

  @override
  State<SearchShortcutHandler> createState() => _SearchShortcutHandlerState();
}

class _SearchShortcutHandlerState extends State<SearchShortcutHandler> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.keyK) {
      final isCtrl = HardwareKeyboard.instance.isControlPressed || HardwareKeyboard.instance.isMetaPressed;
      if (isCtrl && context.mounted) {
        showDialog(context: context, builder: (_) => const SearchOverlay());
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
