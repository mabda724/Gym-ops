// ═══════════════════════════════════════════════════════════════
// Help Requests Screen
// Trainer views pending/accepted help requests
// Trainee views their own requests
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../config/mobile_theme.dart';
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';

class HelpRequestsScreen extends ConsumerStatefulWidget {
  const HelpRequestsScreen({super.key});

  @override
  ConsumerState<HelpRequestsScreen> createState() => _HelpRequestsScreenState();
}

class _HelpRequestsScreenState extends ConsumerState<HelpRequestsScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(mobileAuthProvider);
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        title: Text(user.isTrainer ? 'طلبات المساعدة' : 'طلباتي',
            style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: MobileColors.headerGradient)),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tab,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withValues(alpha: 0.6),
          isScrollable: true,
          tabs: const [
            Tab(text: 'الكل'),
            Tab(text: 'قيد الانتظار'),
            Tab(text: 'مقبولة'),
            Tab(text: 'منتهية'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _list(ref, user.id, null),
          _list(ref, user.id, HelpRequestStatus.pending),
          _list(ref, user.id, HelpRequestStatus.accepted),
          _list(ref, user.id, HelpRequestStatus.completed),
        ],
      ),
    );
  }

  Widget _list(WidgetRef ref, String userId, HelpRequestStatus? statusFilter) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allAsync = ref.watch(helpRequestsProvider(userId));
    return allAsync.when(
      data: (list) {
        final filtered = statusFilter == null
            ? list
            : list.where((r) => r.status == statusFilter).toList();
        if (filtered.isEmpty) {
          return const MobileEmptyState(icon: Icons.support_agent_outlined, title: 'لا توجد طلبات');
        }
        return RefreshIndicator(
          onRefresh: () async => ref.read(helpRequestRefreshProvider.notifier).state++,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) => _requestCard(context, ref, filtered[i], isDark),
          ),
        );
      },
      loading: () => const MobileLoading(),
      error: (e, _) => MobileErrorView(message: e.toString()),
    );
  }

  Widget _requestCard(BuildContext context, WidgetRef ref, CoachHelpRequest r, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? MobileColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: _statusColor(r.status).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.support_agent_rounded, color: _statusColor(r.status), size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${r.focusArea ?? "مساعدة عامة"} • ${DateFormat('yyyy/MM/dd').format(r.requestedDate)}',
                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      r.requestedTime ?? '',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: isDark ? MobileColors.darkText3 : MobileColors.lightText3,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(label: _statusLabel(r.status), color: _statusColor(r.status)),
            ],
          ),
          if (r.notes != null && r.notes!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? MobileColors.darkSurface2 : MobileColors.lightSurface2,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(r.notes!,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: isDark ? MobileColors.darkText2 : MobileColors.lightText2,
                    height: 1.5,
                  )),
            ),
          ],
          if (r.trainerResponse != null && r.trainerResponse!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('رد المدرب: ${r.trainerResponse}',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: MobileColors.primary,
                )),
          ],
          const SizedBox(height: 12),
          _actions(context, ref, r),
        ],
      ),
    );
  }

  Widget _actions(BuildContext context, WidgetRef ref, CoachHelpRequest r) {
    final user = ref.read(mobileAuthProvider);
    if (user == null) return const SizedBox.shrink();
    if (user.isTrainer) {
      if (r.status == HelpRequestStatus.pending) {
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _respond(context, ref, r, false),
                style: OutlinedButton.styleFrom(foregroundColor: MobileColors.danger, side: const BorderSide(color: MobileColors.danger)),
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('رفض'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _respond(context, ref, r, true),
                icon: const Icon(Icons.check_rounded, size: 16),
                label: const Text('قبول'),
              ),
            ),
          ],
        );
      }
      if (r.status == HelpRequestStatus.accepted) {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () async {
              await ref.read(mobileServiceProvider).completeHelpRequest(r.id);
              ref.read(helpRequestRefreshProvider.notifier).state++;
            },
            icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
            label: const Text('إنهاء الجلسة'),
          ),
        );
      }
    } else {
      // trainee
      if (r.status == HelpRequestStatus.pending) {
        return SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              await ref.read(mobileServiceProvider).cancelHelpRequest(r.id);
              ref.read(helpRequestRefreshProvider.notifier).state++;
            },
            style: OutlinedButton.styleFrom(foregroundColor: MobileColors.danger, side: const BorderSide(color: MobileColors.danger)),
            icon: const Icon(Icons.close_rounded, size: 16),
            label: const Text('إلغاء الطلب'),
          ),
        );
      }
    }
    return const SizedBox.shrink();
  }

  Future<void> _respond(BuildContext context, WidgetRef ref, CoachHelpRequest r, bool accept) async {
    final ctrl = TextEditingController();
    if (accept) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('رد المدرب'),
          content: TextField(
            controller: ctrl,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'رسالة للمتدرب (اختياري)'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('قبول')),
          ],
        ),
      );
      if (ok != true) return;
    }
    await ref.read(mobileServiceProvider).respondHelpRequest(r.id, accept: accept, response: ctrl.text);
    ref.read(helpRequestRefreshProvider.notifier).state++;
  }

  Color _statusColor(HelpRequestStatus s) {
    switch (s) {
      case HelpRequestStatus.pending:
        return MobileColors.accent;
      case HelpRequestStatus.accepted:
        return MobileColors.info;
      case HelpRequestStatus.rejected:
        return MobileColors.danger;
      case HelpRequestStatus.completed:
        return MobileColors.success;
      case HelpRequestStatus.cancelled:
        return MobileColors.darkText3;
    }
  }

  String _statusLabel(HelpRequestStatus s) {
    switch (s) {
      case HelpRequestStatus.pending:
        return 'انتظار';
      case HelpRequestStatus.accepted:
        return 'مقبول';
      case HelpRequestStatus.rejected:
        return 'مرفوض';
      case HelpRequestStatus.completed:
        return 'منتهي';
      case HelpRequestStatus.cancelled:
        return 'ملغي';
    }
  }
}
