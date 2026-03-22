import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/rt_design_tokens.dart';

class AppDialog extends StatelessWidget {
  const AppDialog({
    required this.content,
    this.title,
    this.subtitle,
    this.scrollable = false,
    super.key,
  });

  final String? title;
  final String? subtitle;
  final List<Widget> content;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.shortestSide >= 600;
    final double maxWidthForPhone = size.width - (RTSpace.s8);
    final double maxWidthForTablet =
      size.width * 0.6 < 500 ? size.width * 0.6 : 500.0;
    final double maxWidth = isTablet
        ? maxWidthForTablet
      : maxWidthForPhone.clamp(0.0, maxWidthForPhone);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: RTSpace.s4),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth, minWidth: 280),
          child: Material(
            color: AppColorsExt.bg1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(RTRadius.xl),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: RTSpace.s5,
                vertical: RTSpace.s8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title?.isNotEmpty ?? false) ...[
                    Text(
                      title!,
                      style: Theme.of(context).textTheme.displaySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: RTSpace.s4),
                  ],
                  if (subtitle?.isNotEmpty ?? false) ...[
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: RTSpace.s4),
                  ],
                  if (scrollable)
                    Flexible(
                      child: SingleChildScrollView(child: Column(children: content)),
                    )
                  else
                    Column(children: content),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
