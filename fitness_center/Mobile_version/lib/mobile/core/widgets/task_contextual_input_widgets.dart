// ═══════════════════════════════════════════════════════════════
// Task-Contextual Input Widgets
// Implements Pillar 5: Task-Contextual Input Selection
// Pattern A: Low Precision/One-time Setup (scroll wheels, dials, sliders)
// Pattern B: High Precision/Repetitive Entry (text fields, numeric pads, steppers)
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';

// ─── Pattern A: Low Precision / One-time Setup ─────────────────────

/// Scroll Wheel for age, range selection, onboarding setups
class ScrollWheelInput extends StatefulWidget {
  final String label;
  final int min;
  final int max;
  final int initialValue;
  final ValueChanged<int> onChanged;

  const ScrollWheelInput({
    super.key,
    required this.label,
    this.min = 0,
    this.max = 100,
    this.initialValue = 25,
    required this.onChanged,
  });

  @override
  State<ScrollWheelInput> createState() => _ScrollWheelInputState();
}

class _ScrollWheelInputState extends State<ScrollWheelInput> {
  late FixedExtentScrollController _controller;
  late int _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.initialValue;
    _controller = FixedExtentScrollController(
      initialItem: _selectedValue - widget.min,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            widget.label,
            style: GoogleFonts.inter(
              color: MobileColors.darkText3,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: ListWheelScrollView.useDelegate(
              controller: _controller,
              itemExtent: 50,
              physics: const FixedExtentScrollPhysics(),
              onSelectedItemChanged: (index) {
                setState(() {
                  _selectedValue = widget.min + index;
                });
                widget.onChanged(_selectedValue);
              },
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: widget.max - widget.min + 1,
                builder: (context, index) {
                  final value = widget.min + index;
                  final isSelected = value == _selectedValue;
                  return Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? MobileColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        value.toString(),
                        style: GoogleFonts.inter(
                          color: isSelected
                              ? const Color(0xFF051424)
                              : MobileColors.darkText,
                          fontSize: isSelected ? 24 : 18,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slider for range constraints, general settings
class RangeSliderInput extends StatelessWidget {
  final String label;
  final double min;
  final double max;
  final double value;
  final ValueChanged<double> onChanged;
  final String? unit;

  const RangeSliderInput({
    super.key,
    required this.label,
    required this.min,
    required this.max,
    required this.value,
    required this.onChanged,
    this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  color: MobileColors.darkText3,
                  fontSize: 14,
                ),
              ),
              Text(
                '${value.toStringAsFixed(0)}${unit ?? ''}',
                style: GoogleFonts.inter(
                  color: MobileColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
              activeTrackColor: MobileColors.primary,
              inactiveTrackColor: MobileColors.darkSurface3,
              thumbColor: MobileColors.primary,
              overlayColor: MobileColors.primary.withValues(alpha: 0.2),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Pattern B: High Precision / Repetitive Entry ─────────────────────

/// Numeric Input Pad for exact weight/gram logging
class NumericInputPad extends StatefulWidget {
  final String label;
  final int initialValue;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final String? unit;

  const NumericInputPad({
    super.key,
    required this.label,
    this.initialValue = 0,
    this.min = 0,
    this.max = 9999,
    required this.onChanged,
    this.unit,
  });

  @override
  State<NumericInputPad> createState() => _NumericInputPadState();
}

class _NumericInputPadState extends State<NumericInputPad> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateValue(int delta) {
    final current = int.tryParse(_controller.text) ?? widget.initialValue;
    final newValue = (current + delta).clamp(widget.min, widget.max);
    _controller.text = newValue.toString();
    widget.onChanged(newValue);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: GoogleFonts.inter(
              color: MobileColors.darkText3,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Decrement button
              _StepperButton(
                icon: Icons.remove_rounded,
                onTap: () => _updateValue(-1),
              ),
              const SizedBox(width: 16),
              // Value display
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: MobileColors.darkSurface3,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _controller.text,
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (widget.unit != null) ...[
                          const SizedBox(width: 4),
                          Text(
                            widget.unit!,
                            style: GoogleFonts.inter(
                              color: MobileColors.darkText3,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Increment button
              _StepperButton(
                icon: Icons.add_rounded,
                onTap: () => _updateValue(1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: MobileColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFF051424), size: 24),
      ),
    );
  }
}

/// Text Field for precise manual entry
class PreciseTextField extends StatefulWidget {
  final String label;
  final String? initialValue;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;
  final String? hintText;
  final int? maxLength;

  const PreciseTextField({
    super.key,
    required this.label,
    this.initialValue,
    required this.onChanged,
    this.keyboardType,
    this.hintText,
    this.maxLength,
  });

  @override
  State<PreciseTextField> createState() => _PreciseTextFieldState();
}

class _PreciseTextFieldState extends State<PreciseTextField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
    _controller.addListener(() {
      widget.onChanged(_controller.text);
    });
  }

  @override
  void didUpdateWidget(covariant PreciseTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      _controller.text = widget.initialValue ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: GoogleFonts.inter(
              color: MobileColors.darkText3,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: widget.keyboardType,
            maxLength: widget.maxLength,
            style: GoogleFonts.inter(
              color: MobileColors.darkText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: GoogleFonts.inter(
                color: MobileColors.darkText3,
                fontSize: 14,
              ),
              filled: true,
              fillColor: MobileColors.darkSurface3,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
