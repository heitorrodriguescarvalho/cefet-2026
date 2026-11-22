import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app_colors.dart';
import 'package:resolve_ai/src/models/ticket.dart';

class StatusBadgeWidget extends StatelessWidget {
  const StatusBadgeWidget({super.key, required this.status});

  final TicketStatus status;

  @override
  Widget build(BuildContext context) {
    final (bgColor, fgColor) = switch (status) {
      TicketStatus.open => (
        AppColors.statusOpenBg,
        AppColors.statusOpenFg,
      ),
      TicketStatus.inProgress => (
        AppColors.statusInProgressBg,
        AppColors.statusInProgressFg,
      ),
      TicketStatus.done => (
        AppColors.statusDoneBg,
        AppColors.statusDoneFg,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: fgColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(
              color: fgColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
