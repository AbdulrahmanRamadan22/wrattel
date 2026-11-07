import 'package:flutter/material.dart';
import '../../../../core/theme/app_dimensions.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'selection_toggle_button.dart';

class LanguageToggleGroup extends StatelessWidget {
  final String selectedLanguage;
  final ValueChanged<String> onChanged;

  const LanguageToggleGroup({
    super.key,
    required this.selectedLanguage,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SelectionToggleButton(
          label: 'العربية',
          icon: Icons.language_rounded,
          isSelected: selectedLanguage == 'العربية',
          onTap: () => onChanged('العربية'),
        ),
        SizedBox(width: AppDimensions.spaceM.w),
        SelectionToggleButton(
          label: 'الإنجليزية',
          icon: Icons.translate_rounded,
          isSelected: selectedLanguage == 'الإنجليزية',
          onTap: () => onChanged('الإنجليزية'),
        ),
      ],
    );
  }
}
