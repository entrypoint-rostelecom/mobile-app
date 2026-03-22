import 'package:flutter/material.dart';

import '../../core/constants/rt_design_tokens.dart';

enum RtStatus { active, pending, blocked, offline }

class RtStatusChip extends StatelessWidget {
  const RtStatusChip({required this.status, super.key});

  final RtStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      RtStatus.active => ('Active', RTColors.success),
      RtStatus.pending => ('Pending', RTColors.warning),
      RtStatus.blocked => ('Blocked', RTColors.error),
      RtStatus.offline => ('Offline', RTColors.neutral500),
    };

    return Chip(
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.18),
      side: BorderSide(color: color),
    );
  }
}
