import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/constants/rt_design_tokens.dart';

class RtLogo extends StatelessWidget {
  const RtLogo({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 40.0 : 58.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColorsExt.primary,
            borderRadius: BorderRadius.circular(RTRadius.xl),
          ),
          child: Padding(
            padding: const EdgeInsets.all(RTSpace.s2),
            child: Image.asset(
              AppAssets.horizontalLogoForLocale(Localizations.localeOf(context)),
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(width: RTSpace.s2),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Ростелеком', style: TextStyles.h3),
            Text('Entry Point', style: TextStyles.textSmall),
          ],
        ),
      ],
    );
  }
}
