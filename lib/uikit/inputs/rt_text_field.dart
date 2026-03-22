import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/constants/rt_design_tokens.dart';

class RtTextField extends StatefulWidget {
  const RtTextField({
    required this.label,
    required this.controller,
    this.isPassword = false,
    this.keyboardType,
    this.hintText,
    this.isDisabled = false,
    this.errorText,
    this.showClearButton = true,
    this.onChanged,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final bool isPassword;
  final TextInputType? keyboardType;
  final String? hintText;
  final bool isDisabled;
  final String? errorText;
  final bool showClearButton;
  final ValueChanged<String>? onChanged;

  @override
  State<RtTextField> createState() => _RtTextFieldState();
}

class _RtTextFieldState extends State<RtTextField> {
  late bool _obscure = widget.isPassword;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(() => setState(() {}));
    widget.controller.addListener(_controllerListener);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_controllerListener);
    _focusNode.dispose();
    super.dispose();
  }

  void _controllerListener() {
    setState(() {});
    widget.onChanged?.call(widget.controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText?.isNotEmpty ?? false;
    final hasFocus = _focusNode.hasFocus;
    final canClear =
        widget.showClearButton && widget.controller.text.isNotEmpty && !widget.isDisabled;

    return TextField(
      focusNode: _focusNode,
      enabled: !widget.isDisabled,
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      obscureText: _obscure,
      style: TextStyles.text.copyWith(
        color: widget.isDisabled ? AppColorsExt.fill1Dis : AppColorsExt.fill1,
      ),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hintText,
        errorText: hasError ? widget.errorText : null,
        errorStyle: TextStyles.textSmall.copyWith(color: AppColorsExt.negative),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canClear)
              IconButton(
                onPressed: () {
                  widget.controller.clear();
                  widget.onChanged?.call('');
                },
                icon: const Icon(Icons.close, size: 18),
              ),
            if (widget.isPassword)
              IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
              ),
          ],
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RTRadius.xl),
          borderSide: BorderSide(
            color: hasError
                ? AppColorsExt.negative
                : hasFocus
                ? AppColorsExt.primary
                : AppColorsExt.border2,
            width: hasFocus || hasError ? 2 : 1.5,
          ),
        ),
      ),
    );
  }
}
