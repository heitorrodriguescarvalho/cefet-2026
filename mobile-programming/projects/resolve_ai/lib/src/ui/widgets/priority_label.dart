import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app_colors.dart';
import 'package:resolve_ai/src/models/ticket.dart';

class PriorityLabelWidget extends StatelessWidget {
  const PriorityLabelWidget({
    super.key,
    required this.priority,
    this.includePrefix = false,
  });

  final TicketPriority priority;
  final bool includePrefix;

  @override
  Widget build(BuildContext context) {
    final color = switch (priority) {
      TicketPriority.critical => AppColors.priorityCritical,
      TicketPriority.high => AppColors.priorityHigh,
      TicketPriority.medium => AppColors.priorityMedium,
      TicketPriority.low => AppColors.priorityLow,
    };

    final text = includePrefix
        ? 'Prioridade ${priority.label.toLowerCase()}'
        : priority.label;

    return Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
