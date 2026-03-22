import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/rt_design_tokens.dart';

class AppSwitch extends StatefulWidget {
  const AppSwitch({
    required this.value,
    required this.onChanged,
    super.key,
    this.isDisabled = false,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isDisabled;

  @override
  State<AppSwitch> createState() => _AppSwitchState();
}

class _AppSwitchState extends State<AppSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _moveAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: widget.value ? 1 : 0,
    );
    _moveAnimation = Tween<double>(begin: 0, end: 1).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant AppSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      widget.value ? _controller.forward() : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final backgroundColor = widget.isDisabled
        ? (widget.value ? AppColorsExt.white : AppColorsExt.bg4)
        : (widget.value ? colorScheme.primary : AppColorsExt.bg4);

    return GestureDetector(
      onTap: widget.isDisabled ? null : () => widget.onChanged(!widget.value),
      child: SizedBox(
        width: 44,
        height: 28,
        child: Stack(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(RTRadius.xl),
              ),
              child: const SizedBox.expand(),
            ),
            AnimatedBuilder(
              animation: _controller,
              builder: (_, __) {
                final offset = 2 + (44 - 24 - 4) * _moveAnimation.value;
                return Positioned(
                  left: offset,
                  top: 2,
                  child: Material(
                    color: AppColorsExt.white,
                    shape: const CircleBorder(),
                    child: const SizedBox(width: 24, height: 24),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
