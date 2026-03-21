import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'custom_button.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.onTap,
    required this.text,
    super.key,
    this.icon,
    this.width,
    this.disabled = false,
    this.isLoading = false,
  });

  final VoidCallback onTap;
  final IconData? icon;
  final String text;
  final double? width;
  final bool disabled;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      disabled: disabled,
      width: width,
      baseColor: AppColorsExt.primary,
      onTap: onTap,
      isLoading: isLoading,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: AppColorsExt.white),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColorsExt.white,
                ),
          ),
        ],
      ),
    );
  }
}
