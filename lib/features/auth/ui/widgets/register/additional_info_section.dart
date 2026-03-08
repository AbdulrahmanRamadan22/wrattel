import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/widgets/app_dropdown.dart';
import '../../../../../core/widgets/section_label.dart';
import '../../../data/profile_data.dart';

class AdditionalInfoSection extends StatelessWidget {
  const AdditionalInfoSection({
    super.key,
    required this.selectedGender,
    required this.selectedQualification,
    required this.selectedProfession,
    required this.onGenderChanged,
    required this.onQualificationChanged,
    required this.onProfessionChanged,
  });

  final String? selectedGender;
  final String? selectedQualification;
  final String? selectedProfession;
  final ValueChanged<String?> onGenderChanged;
  final ValueChanged<String?> onQualificationChanged;
  final ValueChanged<String?> onProfessionChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel(label: 'معلومات إضافية'),
        SizedBox(height: 14.h),
        AppDropdown(
          value: selectedGender,           // ✅ 'ذكر' أو 'أنثى'
          labelText: 'الجنس',
          hintText: 'اختر الجنس',
          prefixIcon: Icons.wc_outlined,
          items: ProfileConstants.genders,      // ✅ ['ذكر', 'أنثى']
          onChanged: onGenderChanged,      // ✅ بيبعت 'ذكر' أو 'أنثى'
        ),
        SizedBox(height: 14.h),
        AppDropdown(
          value: selectedQualification,
          labelText: 'المؤهل الدراسي',
          hintText: 'اختر مؤهلك',
          prefixIcon: Icons.school_outlined,
          items: ProfileConstants.qualifications,
          onChanged: onQualificationChanged,
        ),
        SizedBox(height: 14.h),
        AppDropdown(
          value: selectedProfession,
          labelText: 'الحالة المهنية',
          hintText: 'اختر حالتك المهنية',
          prefixIcon: Icons.work_outline_rounded,
          items: ProfileConstants.professions,
          onChanged: onProfessionChanged,
        ),
      ],
    );
  }
}