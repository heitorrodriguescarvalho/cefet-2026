import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app_colors.dart';

class SelectionOption {
  const SelectionOption({
    required this.value,
    required this.label,
    this.subtitle,
  });

  final String value;
  final String label;
  final String? subtitle;
}

class SelectionBottomSheetWidget extends StatefulWidget {
  const SelectionBottomSheetWidget({
    super.key,
    required this.title,
    required this.hint,
    required this.options,
    this.initialValue,
    this.emptyMessage = 'Nenhuma opção disponível.',
  });

  final String title;
  final String hint;
  final List<SelectionOption> options;
  final String? initialValue;
  final String emptyMessage;

  @override
  State<SelectionBottomSheetWidget> createState() =>
      _SelectionBottomSheetWidgetState();
}

class _SelectionBottomSheetWidgetState
    extends State<SelectionBottomSheetWidget> {
  String? _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(top: 4, bottom: 14),
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              widget.title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textGraphite,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.hint,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSteel,
              ),
            ),
            const SizedBox(height: 14),
            if (widget.options.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  widget.emptyMessage,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSteel,
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: widget.options.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final option = widget.options[index];
                    final isSelected = option.value == _selectedValue;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedValue = option.value;
                        });
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.cobaltSoft
                              : AppColors.surfacePaper,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.cobalt
                                : AppColors.borderStrong,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                option.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.cobalt
                                      : AppColors.textGraphite,
                                ),
                              ),
                            ),
                            if (option.subtitle != null)
                              Text(
                                option.subtitle!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSteel,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _selectedValue == null
                  ? null
                  : () => Navigator.pop(context, _selectedValue),
              child: const Text('Confirmar'),
            ),
          ],
        ),
      ),
    );
  }
}
