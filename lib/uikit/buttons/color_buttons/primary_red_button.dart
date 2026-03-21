import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'custom_button.dart';

class PrimaryRedButton extends StatelessWidget {
  const PrimaryRedButton({
    required this.onTap,
    required this.text,
    super.key,
    this.width,
    this.disabled = false,
    this.isLoading = false,
  });

  final VoidCallback onTap;
  final String text;
  final double? width;
  final bool disabled;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      disabled: disabled,
      width: width,
      baseColor: AppColorsExt.negative,
      onTap: onTap,
      isLoading: isLoading,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColorsExt.white,
            ),
      ),
    );
  }
}
