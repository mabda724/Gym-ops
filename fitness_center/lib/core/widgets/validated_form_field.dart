import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';

/// Validation result
class ValidationResult {
  final bool isValid;
  final String? errorMessage;
  final ValidationLevel level;

  const ValidationResult({
    required this.isValid,
    this.errorMessage,
    this.level = ValidationLevel.error,
  });

  static const valid = ValidationResult(isValid: true);
  static ValidationResult error(String message) => 
      ValidationResult(isValid: false, errorMessage: message);
  static ValidationResult warning(String message) => 
      ValidationResult(isValid: true, errorMessage: message, level: ValidationLevel.warning);
}

enum ValidationLevel {
  error,
  warning,
  info,
}

/// Form field validator type
typedef FieldValidator = String? Function(String? value);

/// Validated text field with real-time feedback
class ValidatedFormField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final List<FieldValidator> validators;
  final bool isRequired;
  final bool obscureText;
  final int? maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? hintText;
  final String? helperText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool enabled;
  final Function(String)? onChanged;
  final Function(String)? onSubmitted;
  final FocusNode? focusNode;
  final bool showValidationOnFocus;

  const ValidatedFormField({
    super.key,
    required this.label,
    required this.controller,
    this.validators = const [],
    this.isRequired = false,
    this.obscureText = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.inputFormatters,
    this.hintText,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.showValidationOnFocus = true,
  });

  @override
  State<ValidatedFormField> createState() => _ValidatedFormFieldState();
}

class _ValidatedFormFieldState extends State<ValidatedFormField> {
  late FocusNode _focusNode;
  bool _hasFocused = false;
  ValidationResult? _validationResult;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      if (_focusNode.hasFocus) {
        _hasFocused = true;
      }
    });
  }

  void _onTextChanged() {
    if (widget.showValidationOnFocus && _hasFocused) {
      _validate();
    }
    widget.onChanged?.call(widget.controller.text);
  }

  ValidationResult _validate() {
    final value = widget.controller.text.trim();

    // Check required
    if (widget.isRequired && value.isEmpty) {
      setState(() {
        _validationResult = ValidationResult.error('${widget.label} is required');
      });
      return _validationResult!;
    }

    // Run custom validators
    for (final validator in widget.validators) {
      final result = validator(value);
      if (result != null) {
        setState(() {
          _validationResult = ValidationResult.error(result);
        });
        return _validationResult!;
      }
    }

    setState(() {
      _validationResult = ValidationResult.valid;
    });
    return ValidationResult.valid;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shouldShowValidation = _hasFocused && _validationResult != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Row(
          children: [
            Text(
              widget.label.toUpperCase(),
              style: GoogleFonts.inter(
                color: isDark ? AppColors.darkText3 : AppColors.lightText3,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
            if (widget.isRequired) ...[
              const SizedBox(width: 4),
              Text(
                '*',
                style: GoogleFonts.inter(
                  color: AppColors.red,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),

        // Text field
        TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          obscureText: widget.obscureText,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          enabled: widget.enabled,
          onSubmitted: widget.onSubmitted,
          style: GoogleFonts.inter(
            color: isDark ? AppColors.darkText : AppColors.lightText,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: GoogleFonts.inter(
              color: isDark ? AppColors.darkText3.withValues(alpha: 0.5) : AppColors.lightText3.withValues(alpha: 0.5),
              fontSize: 13,
            ),
            prefixIcon: widget.prefixIcon != null 
                ? Icon(widget.prefixIcon, size: 18, color: isDark ? AppColors.darkText3 : AppColors.lightText3)
                : null,
            suffixIcon: widget.suffixIcon,
            filled: true,
            fillColor: isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: shouldShowValidation && !_validationResult!.isValid
                    ? AppColors.red
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                width: shouldShowValidation && !_validationResult!.isValid ? 1.5 : 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: shouldShowValidation && !_validationResult!.isValid
                    ? AppColors.red
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                width: shouldShowValidation && !_validationResult!.isValid ? 1.5 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: shouldShowValidation && !_validationResult!.isValid
                    ? AppColors.red
                    : AppColors.accent,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.red, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.red, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            counterText: '',
          ),
        ),

        // Validation message
        if (shouldShowValidation && _validationResult != null && !_validationResult!.isValid) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 12,
                color: AppColors.red,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  _validationResult!.errorMessage ?? '',
                  style: GoogleFonts.inter(
                    color: AppColors.red,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],

        // Helper text
        if (widget.helperText != null && !(shouldShowValidation && _validationResult != null && !_validationResult!.isValid)) ...[
          const SizedBox(height: 6),
          Text(
            widget.helperText!,
            style: GoogleFonts.inter(
              color: isDark ? AppColors.darkText3 : AppColors.lightText3,
              fontSize: 11,
            ),
          ),
        ],
      ],
    );
  }
}

/// Common validators
class FormFieldValidators {
  static FieldValidator email() {
    return (value) {
      if (value == null || value.isEmpty) return null;
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(value)) {
        return 'Please enter a valid email address';
      }
      return null;
    };
  }

  static FieldValidator phone() {
    return (value) {
      if (value == null || value.isEmpty) return null;
      final phoneRegex = RegExp(r'^[\d\+\-\(\)\s]{10,}$');
      if (!phoneRegex.hasMatch(value)) {
        return 'Please enter a valid phone number';
      }
      return null;
    };
  }

  static FieldValidator minLength(int length) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      if (value.length < length) {
        return 'Must be at least $length characters';
      }
      return null;
    };
  }

  static FieldValidator maxLength(int length) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      if (value.length > length) {
        return 'Must not exceed $length characters';
      }
      return null;
    };
  }

  static FieldValidator numeric() {
    return (value) {
      if (value == null || value.isEmpty) return null;
      final numericRegex = RegExp(r'^[\d\.]+$');
      if (!numericRegex.hasMatch(value)) {
        return 'Must be a number';
      }
      return null;
    };
  }

  static FieldValidator positiveNumber() {
    return (value) {
      if (value == null || value.isEmpty) return null;
      final numValue = double.tryParse(value);
      if (numValue == null || numValue <= 0) {
        return 'Must be a positive number';
      }
      return null;
    };
  }

  static FieldValidator matches(String pattern, String errorMessage) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      final regex = RegExp(pattern);
      if (!regex.hasMatch(value)) {
        return errorMessage;
      }
      return null;
    };
  }

  static FieldValidator notEmpty() {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return 'This field cannot be empty';
      }
      return null;
    };
  }

  static FieldValidator noSpaces() {
    return (value) {
      if (value == null || value.isEmpty) return null;
      if (value.contains(' ')) {
        return 'Cannot contain spaces';
      }
      return null;
    };
  }
}
