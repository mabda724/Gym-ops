// ═══════════════════════════════════════════════════════════════
// One-time Coach Help Request
// Trainee requests a trainer for a specific day
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../config/mobile_theme.dart';
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';

class RequestCoachScreen extends ConsumerStatefulWidget {
  const RequestCoachScreen({super.key});

  @override
  ConsumerState<RequestCoachScreen> createState() => _RequestCoachScreenState();
}

class _RequestCoachScreenState extends ConsumerState<RequestCoachScreen> {
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  String _time = '10:00';
  String _focusArea = 'general';
  final _notesCtrl = TextEditingController();
  String? _selectedTrainerId;
  bool _loading = false;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _time = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
    }
  }

  Future<void> _submit() async {
    final user = ref.read(mobileAuthProvider);
    if (user == null) return;
    setState(() => _loading = true);
    try {
      await ref.read(mobileServiceProvider).createHelpRequest({
        'trainee_id': user.id,
        'trainer_id': _selectedTrainerId,
        'requested_date': _date.toIso8601String().split('T').first,
        'requested_time': _time,
        'duration_minutes': 60,
        'focus_area': _focusArea,
        'notes': _notesCtrl.text.trim(),
      });
      ref.read(helpRequestRefreshProvider.notifier).state++;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إرسال طلب المساعدة ✓')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(mobileAuthProvider);
    if (user == null) return const SizedBox.shrink();
    final trainersAsync = ref.watch(trainerDirectoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: MobileAppBar(title: 'طلب مساعدة من مدرب', showGradient: true, onBack: () => Navigator.pop(context)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: MobileColors.info.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: MobileColors.info.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded, color: MobileColors.info, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'اطلب مدرباً يساعدك في تمرين استثنائي في يوم محدد. هذا الطلب ليوم واحد فقط.',
                      style: GoogleFonts.inter(
                        color: isDark ? MobileColors.darkText2 : MobileColors.lightText2,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Trainer selection (optional)
            const MobileSectionHeader(title: 'اختر المدرب (اختياري)', icon: Icons.school_rounded),
            trainersAsync.when(
              data: (trainers) {
                if (trainers.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text('لا يوجد مدربون متاحون',
                        style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12)),
                  );
                }
                return Wrap(
                  spacing: 8, runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('أي مدرب'),
                      selected: _selectedTrainerId == null,
                      onSelected: (_) => setState(() => _selectedTrainerId = null),
                    ),
                    ...trainers.map((t) => ChoiceChip(
                          label: Text(t.specialization ?? 'مدرب'),
                          selected: _selectedTrainerId == t.userId,
                          onSelected: (_) => setState(() => _selectedTrainerId = t.userId),
                        )),
                  ],
                );
              },
              loading: () => const MobileLoading(),
              error: (e, _) => Text('خطأ: $e'),
            ),
            const SizedBox(height: 20),

            // Date & Time
            const MobileSectionHeader(title: 'الموعد', icon: Icons.event_rounded),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? MobileColors.darkSurface : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder, width: 0.5),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, size: 18, color: MobileColors.primary),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('التاريخ',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: isDark ? MobileColors.darkText3 : MobileColors.lightText3,
                                  )),
                              Text(DateFormat('yyyy/MM/dd').format(_date),
                                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: _pickTime,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? MobileColors.darkSurface : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder, width: 0.5),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time_rounded, size: 18, color: MobileColors.primary),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('الوقت',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: isDark ? MobileColors.darkText3 : MobileColors.lightText3,
                                  )),
                              Text(_time,
                                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Focus area
            const MobileSectionHeader(title: 'مجال التركيز', icon: Icons.fitness_center_rounded),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: [
                _focusChip('عضم كامل', 'full_body', Icons.accessibility_new_rounded),
                _focusChip('صدر', 'chest', Icons.fitness_center_rounded),
                _focusChip('ظهر', 'back', Icons.fitness_center_rounded),
                _focusChip('أرجل', 'legs', Icons.directions_run_rounded),
                _focusChip('أكتاف', 'shoulders', Icons.fitness_center_rounded),
                _focusChip('ذراعين', 'arms', Icons.fitness_center_rounded),
                _focusChip('بطن', 'core', Icons.straighten_rounded),
                _focusChip('كارديو', 'cardio', Icons.directions_bike_rounded),
                _focusChip('عام', 'general', Icons.spa_rounded),
              ],
            ),
            const SizedBox(height: 20),

            // Notes
            const MobileSectionHeader(title: 'ملاحظات إضافية', icon: Icons.notes_rounded),
            TextField(
              controller: _notesCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'صف ما تحتاج مساعدة فيه...',
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _submit,
                icon: _loading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.send_rounded),
                label: const Text('إرسال الطلب'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _focusChip(String label, String value, IconData icon) {
    final selected = _focusArea == value;
    return GestureDetector(
      onTap: () => setState(() => _focusArea = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? MobileColors.primary : (Theme.of(context).brightness == Brightness.dark ? MobileColors.darkSurface : Colors.white),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? MobileColors.primary : (Theme.of(context).brightness == Brightness.dark ? MobileColors.darkBorder : MobileColors.lightBorder),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: selected ? Colors.white : MobileColors.primary),
            const SizedBox(width: 6),
            Text(label,
                style: GoogleFonts.inter(
                  color: selected ? Colors.white : MobileColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                )),
          ],
        ),
      ),
    );
  }
}
