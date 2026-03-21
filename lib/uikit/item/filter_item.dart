import 'package:flutter/material.dart';

class FilterItem extends StatelessWidget {
  const FilterItem({
    required this.name,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final String name;
  final bool isSelected;
  final ValueChanged<bool> onTap;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: isSelected,
      onChanged: (value) => onTap(value ?? false),
      title: Text(name),
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}
