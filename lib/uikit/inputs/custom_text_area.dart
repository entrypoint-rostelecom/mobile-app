import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/constants/rt_design_tokens.dart';

class CustomTextArea extends StatefulWidget {
  const CustomTextArea({
    required this.label,
    super.key,
    this.isDisabled = false,
    this.errorText = '',
    this.text = '',
    this.hintText = '',
    this.onChanged,
    this.controller,
    this.maxLength = 256,
  });

  final String label;
  final bool isDisabled;
  final String errorText;
  final String text;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final int maxLength;

  @override
  State<CustomTextArea> createState() => _CustomTextAreaState();
}

class _CustomTextAreaState extends State<CustomTextArea> {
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
    final hasError = widget.errorText.isNotEmpty;
    final hasFocus = _focusNode.hasFocus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: TextStyles.textSSemi),
        const SizedBox(height: 6),
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          enabled: !widget.isDisabled,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          minLines: 4,
          maxLines: null,
          inputFormatters: [LengthLimitingTextInputFormatter(widget.maxLength)],
          decoration: InputDecoration(
            hintText: widget.hintText,
            counterText: '${_controller.text.length}/${widget.maxLength}',
            fillColor: AppColorsExt.bg1,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(RTRadius.xl),
              borderSide: BorderSide(
                color: hasError
                    ? AppColorsExt.negative
                    : hasFocus
                    ? AppColorsExt.primary
                    : AppColorsExt.border2,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(RTRadius.xl),
              borderSide: BorderSide(
                color: hasError ? AppColorsExt.negative : AppColorsExt.primary,
                width: 1.5,
              ),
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
