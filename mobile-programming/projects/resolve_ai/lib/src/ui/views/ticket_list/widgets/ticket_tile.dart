import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app_colors.dart';
import 'package:resolve_ai/src/core/constants.dart';
import 'package:resolve_ai/src/models/ticket.dart';
import 'package:resolve_ai/src/ui/widgets/priority_label.dart';
import 'package:resolve_ai/src/ui/widgets/status_badge.dart';

class TicketTileWidget extends StatelessWidget {
  const TicketTileWidget({
    super.key,
    required this.ticket,
    required this.onTap,
  });

  final Ticket ticket;
  final VoidCallback onTap;

  Color get _stripeColor => switch (ticket.priority) {
    TicketPriority.critical => AppColors.priorityCritical,
    TicketPriority.high => AppColors.priorityHigh,
    TicketPriority.medium => Colors.transparent,
    TicketPriority.low => Colors.transparent,
  };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfacePaper,
      child: InkWell(
        onTap: onTap,
        hoverColor: AppColors.hoverRow,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: _stripeColor, width: 4),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusBadgeWidget(status: ticket.status),
                  const SizedBox(width: 8),
                  PriorityLabelWidget(priority: ticket.priority),
                  const Spacer(),
                  Text(
                    ticket.id,
                    style: const TextStyle(
                      fontFamily: AppConstants.monoFontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSteel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                ticket.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                  letterSpacing: -0.15,
                  color: AppColors.textGraphite,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ticket.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSteel,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    ticket.relativeCreatedAt,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSteel,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
