import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class ChoiceChipRow extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;
  final EdgeInsetsGeometry padding;

  const ChoiceChipRow({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(
                  labels[i],
                  style: TextStyle(color: i == selected ? Colors.white : AppColors.ink, fontWeight: FontWeight.w600),
                ),
                selected: i == selected,
                selectedColor: AppColors.teal,
                backgroundColor: Colors.white,
                showCheckmark: false,
                shape: const StadiumBorder(),
                side: BorderSide(color: i == selected ? AppColors.teal : AppColors.inkMuted.withValues(alpha: 0.3)),
                onSelected: (_) => onSelected(i),
              ),
            ),
        ],
      ),
    );
  }
}