import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'selection_chip.dart';

class QuranLevelSelector extends StatelessWidget {
  final List<String> quranLevels;
  final String? selectedQuranLevel;
  final ValueChanged<String> onChanged;

  const QuranLevelSelector({
    super.key,
    required this.quranLevels,
    required this.selectedQuranLevel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: quranLevels.map((level) {
        final isSelected = selectedQuranLevel == level;
        return SelectionChip(
          label: level,
          isSelected: isSelected,
          onTap: () => onChanged(level),
        );
      }).toList(),
    );
  }
}
