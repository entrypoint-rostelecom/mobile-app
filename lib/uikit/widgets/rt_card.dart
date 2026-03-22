import 'package:flutter/material.dart';

import '../../core/constants/rt_design_tokens.dart';

class RtCard extends StatelessWidget {
  const RtCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(RTSpace.s5),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RTRadius.xl),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}
