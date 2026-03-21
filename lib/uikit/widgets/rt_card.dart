import 'package:flutter/material.dart';

class RtCard extends StatelessWidget {
  const RtCard({required this.child, super.key, this.padding = const EdgeInsets.all(20)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}
