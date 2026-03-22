import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/rt_design_tokens.dart';
import '../../core/localization/dictionary_helper.dart';

class NoInternetOverlay extends StatelessWidget {
  const NoInternetOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColorsExt.fade,
      child: const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(RTSpace.s4),
            child: _NoInternetText(),
          ),
        ),
      ),
    );
  }
}

class _NoInternetText extends StatelessWidget {
  const _NoInternetText();

  @override
  Widget build(BuildContext context) {
    return Text(context.tl('no_internet'));
  }
}
