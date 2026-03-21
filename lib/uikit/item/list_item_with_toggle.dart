import 'package:flutter/material.dart';

import '../buttons/switches/app_switch.dart';

class ListItemWithToggle extends StatelessWidget {
  const ListItemWithToggle({
    required this.name,
    required this.value,
    required this.onTap,
    super.key,
  });

  final String name;
  final bool value;
  final ValueChanged<bool> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          AppSwitch(value: value, onChanged: onTap),
        ],
      ),
    );
  }
}
