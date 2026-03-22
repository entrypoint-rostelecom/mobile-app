import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/constants/rt_design_tokens.dart';

class CustomTextField extends StatefulWidget {
  const CustomTextField({
    required this.label,
    super.key,
    this.text = '',
    this.errorText = '',
    this.showClearButton = false,
    this.showEyeButton = false,
    this.isDisabled = false,
    this.onChanged,
    this.controller,
    this.keyboardType = TextInputType.text,
  });

  final String label;
  final String text;
  final String errorText;
  final bool showClearButton;
  final bool showEyeButton;
  final bool isDisabled;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final TextInputType keyboardType;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _isPasswordVisible = false;
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final bool _isInternalController;

  @override
  void initState() {
    super.initState();
    _isInternalController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController(text: widget.text);
    _focusNode = FocusNode()..addListener(() => setState(() {}));
    _controller.addListener(() {
      setState(() {});
      widget.onChanged?.call(_controller.text);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    if (_isInternalController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasFocus = _focusNode.hasFocus;
    final hasError = widget.errorText.isNotEmpty;
    final hasText = _controller.text.isNotEmpty;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final focusColor = isDark ? AppColorsExt.white : AppColorsExt.primary;
    final idleColor = isDark ? AppColorsExt.white : AppColorsExt.border2;
    final labelColor = hasError
      ? AppColorsExt.negative
      : isDark
      ? AppColorsExt.white
      : hasFocus
      ? AppColorsExt.primary
      : AppColorsExt.fill2;

    final borderColor = hasError
        ? AppColorsExt.negative
        : hasFocus
      ? focusColor
      : idleColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          enabled: !widget.isDisabled,
          obscureText: widget.showEyeButton && !_isPasswordVisible,
          style: TextStyles.text.copyWith(
            color: widget.isDisabled ? AppColorsExt.fill1Dis : AppColorsExt.fill1,
          ),
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: TextStyles.text.copyWith(color: labelColor),
            floatingLabelStyle: TextStyles.text.copyWith(color: labelColor),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.showClearButton && hasText)
                  IconButton(
                    onPressed: widget.isDisabled
                        ? null
                        : () {
                            _controller.clear();
                            widget.onChanged?.call('');
                          },
                    icon: const Icon(Icons.close, size: 18),
                  ),
                if (widget.showEyeButton)
                  IconButton(
                    onPressed: widget.isDisabled
                        ? null
                        : () => setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          }),
                    icon: Icon(
                      _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                    ),
                  ),
              ],
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(RTRadius.xl),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(RTRadius.xl),
              borderSide: BorderSide(color: borderColor, width: 1.5),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Text(
            widget.errorText,
            style: TextStyles.textSmall.copyWith(color: AppColorsExt.negative),
          ),
        ],
      ],
    );
  }
}
