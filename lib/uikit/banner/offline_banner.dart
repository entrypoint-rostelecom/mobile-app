import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/constants/rt_design_tokens.dart';
import '../../core/localization/dictionary_helper.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: RTSpace.s3, vertical: RTSpace.s2),
      color: AppColorsExt.warning.withValues(alpha: 0.14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off, size: 18, color: AppColorsExt.fill1),
          const SizedBox(width: RTSpace.s2),
          Text(
            context.tl('no_internet'),
            style: TextStyles.textSReg.copyWith(color: AppColorsExt.fill1),
          ),
        ],
      ),
    );
  }
}
