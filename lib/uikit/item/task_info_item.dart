import 'package:flutter/material.dart';

class TaskInfoItem extends StatelessWidget {
  const TaskInfoItem({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
