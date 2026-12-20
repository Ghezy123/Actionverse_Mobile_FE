import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class FigmaTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;

  const FigmaTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.suffixIcon,
  });

  @override
  State<FigmaTextField> createState() => _FigmaTextFieldState();
}

class _FigmaTextFieldState extends State<FigmaTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (mounted) {
      setState(() => _isFocused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: widget.controller.text,
      validator: (_) => widget.validator?.call(widget.controller.text),
      builder: (field) {
        final hasError = field.hasError;
        final borderColor = hasError
            ? const Color(0xFFC62828)
            : _isFocused
                ? AppTheme.pinkAccent
                : Colors.transparent;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppTheme.inputBg,
                borderRadius: BorderRadius.circular(18),
                border: (hasError || _isFocused)
                    ? Border.all(color: borderColor, width: 1.4)
                    : null,
                boxShadow: AppTheme.softShadow,
              ),
              child: TextField(
                focusNode: _focusNode,
                controller: widget.controller,
                obscureText: widget.obscureText,
                keyboardType: widget.keyboardType,
                onChanged: (value) {
                  field.didChange(value);
                  if (hasError) field.validate();
                },
                style: const TextStyle(fontSize: 16, color: AppTheme.darkText),
                decoration: InputDecoration(
                  filled: false,
                  hintText: widget.hint,
                  hintStyle: TextStyle(
                    color: Colors.black.withValues(alpha: 0.42),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  suffixIcon: widget.suffixIcon,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                ),
              ),
            ),
            if (hasError && field.errorText != null)
              Padding(
                padding: const EdgeInsets.only(left: 14, top: 6),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 14,
                      color: Color(0xFFC62828),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        field.errorText!,
                        style: const TextStyle(
                          color: Color(0xFFC62828),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
