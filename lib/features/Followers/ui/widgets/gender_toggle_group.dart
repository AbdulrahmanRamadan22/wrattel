import 'package:flutter/material.dart';
import '../../../../core/theme/app_dimensions.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'selection_toggle_button.dart';

class GenderToggleGroup extends StatelessWidget {
  final String selectedGender;
  final ValueChanged<String> onChanged;

  const GenderToggleGroup({
    super.key,
    required this.selectedGender,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SelectionToggleButton(
          label: 'ذكر',
          icon: Icons.male_rounded,
          isSelected: selectedGender == 'ذكر',
          onTap: () => onChanged('ذكر'),
        ),
        SizedBox(width: AppDimensions.spaceM.w),
        SelectionToggleButton(
          label: 'أنثى',
          icon: Icons.female_rounded,
          isSelected: selectedGender == 'أنثى',
          onTap: () => onChanged('أنثى'),
        ),
      ],
    );
  }
}
