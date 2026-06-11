// ═══════════════════════════════════════════════════════════════
// Trainer: Create/Edit Workout Plan
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../providers/mobile_providers.dart';
import '../../models/mobile_models.dart';

class CreatePlanScreen extends ConsumerStatefulWidget {
  final String? memberId;
  const CreatePlanScreen({super.key, this.memberId});
  @override
  ConsumerState<CreatePlanScreen> createState() => _CreatePlanScreenState();
}

class _CreatePlanScreenState extends ConsumerState<CreatePlanScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String? _selectedMemberId;
  final List<_PlanDay> _days = [];
  String _difficulty = 'intermediate';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _selectedMemberId = widget.memberId;
    _days.add(_PlanDay(name: 'Day 1', exercises: []));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final membersAsync = ref.watch(membersProvider);

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(l10n.createPlan, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Plan name
            _buildTextField(l10n.planName, _nameCtrl),
            const SizedBox(height: 16),
            _buildTextField(l10n.notes, _descCtrl, maxLines: 2),
            const SizedBox(height: 16),

            // Select trainee (if not pre-selected)
            if (_selectedMemberId == null) ...[
              Text(l10n.selectTrainee, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              membersAsync.when(
                loading: () => const CircularProgressIndicator(color: MobileColors.primary),
                error: (e, _) => Text('Error', style: GoogleFonts.inter(color: MobileColors.danger)),
                data: (members) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: MobileColors.darkSurface2, borderRadius: BorderRadius.circular(12)),
                  child: DropdownButton<String>(
                    value: _selectedMemberId,
                    hint: Text(l10n.selectTrainee, style: GoogleFonts.inter(color: MobileColors.darkText3)),
                    isExpanded: true,
                    dropdownColor: MobileColors.darkSurface2,
                    underline: const SizedBox(),
                    items: members.map((m) => DropdownMenuItem(
                      value: m.id,
                      child: Text(m.fullName, style: GoogleFonts.inter(color: MobileColors.darkText)),
                    )).toList(),
                    onChanged: (v) => setState(() => _selectedMemberId = v),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Difficulty
            Row(
              children: ['beginner', 'intermediate', 'advanced'].map((d) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _difficulty = d),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: _difficulty == d ? MobileColors.primary : MobileColors.darkSurface2,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(d[0].toUpperCase() + d.substring(1),
                      style: GoogleFonts.inter(
                        color: _difficulty == d ? const Color(0xFF051424) : MobileColors.darkText3,
                        fontSize: 12, fontWeight: FontWeight.w600,
                      )),
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 24),

            // Days
            ...List.generate(_days.length, (dayIdx) => _buildDayCard(dayIdx, l10n)),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => setState(() => _days.add(_PlanDay(name: 'Day ${_days.length + 1}', exercises: []))),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: MobileColors.primary.withValues(alpha: 0.3)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_rounded, color: MobileColors.primary, size: 18),
                    const SizedBox(width: 8),
                    Text(l10n.day, style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 14, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _savePlan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: MobileColors.primary,
                  foregroundColor: const Color(0xFF051424),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(l10n.savePlan, style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCard(int dayIdx, AppLocalizations l10n) {
    final day = _days[dayIdx];
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: MobileColors.darkSurface2, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${l10n.day} ${dayIdx + 1}', style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 15, fontWeight: FontWeight.w600)),
              if (dayIdx > 0)
                IconButton(
                  onPressed: () => setState(() => _days.removeAt(dayIdx)),
                  icon: const Icon(Icons.delete_outline_rounded, color: MobileColors.danger, size: 20),
                ),
            ],
          ),
          ...day.exercises.asMap().entries.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(e.value.name, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 13)),
                ),
                Text('${e.value.sets}×${e.value.reps}', style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12)),
              ],
            ),
          )),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _addExercise(dayIdx),
            child: Row(
              children: [
                Icon(Icons.add_rounded, color: MobileColors.primary, size: 16),
                const SizedBox(width: 6),
                Text(l10n.addExercise, style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController ctrl, {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: GoogleFonts.inter(color: MobileColors.darkText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(color: MobileColors.darkText3),
        filled: true,
        fillColor: MobileColors.darkSurface2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }

  void _addExercise(int dayIdx) {
    final nameCtrl = TextEditingController();
    final setsCtrl = TextEditingController(text: '3');
    final repsCtrl = TextEditingController(text: '10');
    final weightCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MobileColors.darkSurface2,
        title: Text(AppLocalizations.of(context).addExercise, style: GoogleFonts.inter(color: MobileColors.darkText)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: AppLocalizations.of(context).exerciseName, labelStyle: GoogleFonts.inter(color: MobileColors.darkText3))),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextField(controller: setsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Sets'))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: repsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Reps'))),
              ],
            ),
            const SizedBox(height: 12),
            TextField(controller: weightCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: AppLocalizations.of(context).weight)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppLocalizations.of(context).cancel)),
          TextButton(
            onPressed: () {
              setState(() {
                _days[dayIdx].exercises.add(_PlanExercise(
                  name: nameCtrl.text,
                  sets: int.tryParse(setsCtrl.text) ?? 3,
                  reps: int.tryParse(repsCtrl.text) ?? 10,
                  weight: double.tryParse(weightCtrl.text),
                ));
              });
              Navigator.pop(ctx);
            },
            child: Text(AppLocalizations.of(context).save, style: TextStyle(color: MobileColors.primary)),
          ),
        ],
      ),
    );
  }

  Future<void> _savePlan() async {
    if (_nameCtrl.text.isEmpty || _selectedMemberId == null) return;
    final svc = ref.read(mobileServiceProvider);

    final planId = await svc.createWorkoutPlan({
      'member_id': _selectedMemberId,
      'name': _nameCtrl.text,
      'description': _descCtrl.text,
      'difficulty': _difficulty,
      'is_active': true,
      'start_date': DateTime.now().toIso8601String().split('T')[0],
    });

    for (var dayIdx = 0; dayIdx < _days.length; dayIdx++) {
      final day = _days[dayIdx];
      final dayId = await svc.createWorkoutPlanDay({
        'plan_id': planId,
        'day_number': dayIdx + 1,
        'name': day.name,
      });

      if (day.exercises.isNotEmpty) {
        await svc.createWorkoutPlanExercises(
          day.exercises.asMap().entries.map((e) => {
            'day_id': dayId,
            'name': e.value.name,
            'sets': e.value.sets,
            'reps': e.value.reps,
            'weight_kg': e.value.weight,
            'sort_order': e.key,
          }).toList(),
        );
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).savePlan), backgroundColor: MobileColors.success),
      );
      Navigator.pop(context);
    }
  }
}

class _PlanDay {
  String name;
  List<_PlanExercise> exercises;
  _PlanDay({required this.name, required this.exercises});
}

class _PlanExercise {
  String name;
  int sets;
  int reps;
  double? weight;
  _PlanExercise({required this.name, required this.sets, required this.reps, this.weight});
}
