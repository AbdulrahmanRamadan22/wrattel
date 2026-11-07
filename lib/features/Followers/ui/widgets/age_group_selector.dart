import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'selection_chip.dart';

class AgeGroupSelector extends StatelessWidget {
  final List<String> ageGroups;
  final String? selectedAgeGroup;
  final ValueChanged<String> onChanged;

  const AgeGroupSelector({
    super.key,
    required this.ageGroups,
    required this.selectedAgeGroup,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: ageGroups.map((group) {
        final isSelected = selectedAgeGroup == group;
        return SelectionChip(
          label: group,
          isSelected: isSelected,
          onTap: () => onChanged(group),
        );
      }).toList(),
    );
  }
}
