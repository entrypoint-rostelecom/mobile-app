import 'package:flutter/material.dart';

import '../../../core/constants/rt_design_tokens.dart';
import '../../../core/theme/app_theme.dart';

class AppColorSet {
  const AppColorSet({
    required this.normal,
    required this.pressed,
    required this.disabled,
  });

  final Color normal;
  final Color pressed;
  final Color disabled;

  static AppColorSet fromBase(Color baseColor) {
    final hsl = HSLColor.fromColor(baseColor);
    return AppColorSet(
      normal: baseColor,
      pressed: hsl
          .withLightness((hsl.lightness - 0.15).clamp(0.0, 1.0))
          .withSaturation((hsl.saturation - 0.05).clamp(0.0, 1.0))
          .toColor(),
      disabled: hsl
          .withLightness((hsl.lightness + 0.25).clamp(0.0, 1.0))
          .withSaturation((hsl.saturation + 0.10).clamp(0.0, 1.0))
          .toColor(),
    );
  }
}

class CustomButton extends StatelessWidget {
  const CustomButton({
    required this.baseColor,
    required this.onTap,
    required this.child,
    required this.isLoading,
    super.key,
    this.disabled = false,
    this.width,
    this.disabledColor,
    this.loaderColor = Colors.white,
    this.height = 40,
    this.contentAlignment = Alignment.center,
    this.borderRadius,
  });

  final double? width;
  final Color baseColor;
  final VoidCallback onTap;
  final Widget child;
  final bool disabled;
  final Color? disabledColor;
  final bool isLoading;
  final Color loaderColor;
  final double? height;
  final AlignmentGeometry contentAlignment;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final customTheme = Theme.of(context).extension<CustomButtonTheme>();
    final resolvedBaseColor = customTheme?.primaryBackground ?? baseColor;
    final colors = AppColorSet.fromBase(resolvedBaseColor);
    final isDisabled = disabled || isLoading;
    final bgColor = isDisabled ? (disabledColor ?? colors.disabled) : colors.normal;

    return Material(
      color: bgColor,
      borderRadius: borderRadius ?? BorderRadius.circular(RTRadius.xl),
      child: InkWell(
        onTap: isDisabled ? null : onTap,
        splashColor: colors.pressed,
        highlightColor: colors.pressed,
        borderRadius:
            borderRadius ?? const BorderRadius.all(Radius.circular(RTRadius.xl)),
        child: SizedBox(
          height: height,
          width: width,
          child: Align(
            alignment: contentAlignment,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isLoading)
                  Padding(
                    padding: const EdgeInsets.only(right: RTSpace.s2),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(loaderColor),
                      ),
                    ),
                  ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
