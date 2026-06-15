import 'package:flutter/material.dart';
import '../AppTheme.dart';

class AppTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextDirection textDirection;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final IconData? prefixIcon;
  final Widget? suffix;
  final Widget? suffixIcon; // alias for suffix for clarity
  final bool readOnly;
  final bool enabled;
  final int maxLines;
  final TextInputAction textInputAction;

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textDirection = TextDirection.rtl,
    this.validator,
    this.onChanged,
    this.prefixIcon,
    this.suffix,
    this.suffixIcon,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.textInputAction = TextInputAction.next,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscure = true;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: TextFormField(
        controller: widget.controller,
        obscureText: widget.obscureText ? _obscure : false,
        keyboardType: widget.keyboardType,
        textDirection: widget.textDirection,
        textAlign:
            widget.textDirection == TextDirection.rtl ? TextAlign.right : TextAlign.left,
        validator: widget.validator,
        onChanged: widget.onChanged,
        readOnly: widget.readOnly,
        enabled: widget.enabled,
        maxLines: widget.maxLines,
        textInputAction: widget.textInputAction,
        style: AppTheme.bodyLarge.copyWith(color: AppTheme.textPrimary),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          filled: true,
          fillColor: _focused ? AppTheme.primarySurface : AppTheme.surfaceVariant,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          prefixIcon: widget.prefixIcon != null
              ? Icon(
                  widget.prefixIcon,
                  color: _focused ? AppTheme.primary : AppTheme.textHint,
                  size: 22,
                )
              : null,
          suffixIcon: widget.obscureText
              ? IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: AppTheme.textHint,
                    size: 22,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                )
              : widget.suffixIcon ?? widget.suffix,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            borderSide:
                const BorderSide(color: AppTheme.divider, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            borderSide:
                const BorderSide(color: AppTheme.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            borderSide:
                const BorderSide(color: AppTheme.error, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            borderSide:
                const BorderSide(color: AppTheme.error, width: 2),
          ),
          labelStyle: AppTheme.bodyMedium.copyWith(
            color: _focused ? AppTheme.primary : AppTheme.textSecondary,
          ),
          hintStyle: AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
          errorStyle: AppTheme.bodySmall.copyWith(color: AppTheme.error),
        ),
      ),
    );
  }
}
