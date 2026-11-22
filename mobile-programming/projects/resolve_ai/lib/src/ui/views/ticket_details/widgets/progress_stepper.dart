import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app_colors.dart';
import 'package:resolve_ai/src/models/ticket.dart';

class ProgressStepperWidget extends StatelessWidget {
  const ProgressStepperWidget({super.key, required this.status});

  final TicketStatus status;

  @override
  Widget build(BuildContext context) {
    final steps = TicketStatus.values;
    final currentIndex = status.stepIndex;
    final allDone = status == TicketStatus.done;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: _StepItem(
              index: i,
              label: steps[i].shortLabel,
              isDone: i < currentIndex || (allDone && i == currentIndex),
              isCurrent: !allDone && i == currentIndex,
              showLeftLine: i > 0,
              showRightLine: i < steps.length - 1,
              leftLineActive: i <= currentIndex,
              rightLineActive: i < currentIndex,
            ),
          ),
      ],
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.index,
    required this.label,
    required this.isDone,
    required this.isCurrent,
    required this.showLeftLine,
    required this.showRightLine,
    required this.leftLineActive,
    required this.rightLineActive,
  });

  final int index;
  final String label;
  final bool isDone;
  final bool isCurrent;
  final bool showLeftLine;
  final bool showRightLine;
  final bool leftLineActive;
  final bool rightLineActive;

  @override
  Widget build(BuildContext context) {
    final ringBg = isDone
        ? AppColors.cobalt
        : isCurrent
        ? AppColors.surfacePaper
        : AppColors.surfaceSubtle;
    final ringBorder = isDone || isCurrent
        ? AppColors.cobalt
        : AppColors.borderLight;
    final ringFg = isDone
        ? AppColors.onCobalt
        : isCurrent
        ? AppColors.cobalt
        : AppColors.textSteel;
    final labelColor = isCurrent
        ? AppColors.cobalt
        : isDone
        ? AppColors.textGraphite
        : AppColors.textSteel;

    return Column(
      children: [
        SizedBox(
          height: 30,
          child: Row(
            children: [
              Expanded(
                child: showLeftLine
                    ? Container(
                        height: 2,
                        color: leftLineActive
                            ? AppColors.cobalt
                            : AppColors.borderLight,
                      )
                    : const SizedBox.shrink(),
              ),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: ringBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: ringBorder, width: 1.5),
                  boxShadow: isCurrent
                      ? const [
                          BoxShadow(
                            color: AppColors.cobaltSoft,
                            spreadRadius: 3,
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: isDone
                    ? const Icon(
                        Icons.check,
                        size: 14,
                        color: AppColors.onCobalt,
                      )
                    : Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ringFg,
                        ),
                      ),
              ),
              Expanded(
                child: showRightLine
                    ? Container(
                        height: 2,
                        color: rightLineActive
                            ? AppColors.cobalt
                            : AppColors.borderLight,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
            color: labelColor,
          ),
        ),
      ],
    );
  }
}
