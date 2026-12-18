import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_dropdown.dart';
import '../../../../../core/widgets/section_label.dart';
import '../../../data/profile_data.dart';

class AdditionalInfoSection extends StatelessWidget {
  const AdditionalInfoSection({
    super.key,
    required this.selectedGender,
    required this.selectedBirthDate,
    required this.selectedQualification,
    required this.selectedProfession,
    required this.onGenderChanged,
    required this.onBirthDateChanged,
    required this.onQualificationChanged,
    required this.onProfessionChanged,
  });

  final String? selectedGender;
  final String? selectedBirthDate;
  final String? selectedQualification;
  final String? selectedProfession;
  final ValueChanged<String?> onGenderChanged;
  final ValueChanged<String?> onBirthDateChanged;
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

        // ── Birth Date Picker ─────────────────────────────────────
        FormField<String>(
          initialValue: selectedBirthDate,
          validator: (v) =>
              (selectedBirthDate == null || selectedBirthDate!.isEmpty)
                  ? 'تاريخ الميلاد مطلوب'
                  : null,
          builder: (fieldState) {
            return InkWell(
              onTap: () async {
                final now = DateTime.now();
                final initial = selectedBirthDate != null
                    ? DateTime.tryParse(selectedBirthDate!) ??
                        DateTime(2000, 1, 1)
                    : DateTime(2000, 1, 1);
                final picked = await showDatePicker(
                  context: context,
                  initialDate: initial,
                  firstDate: DateTime(1930, 1, 1),
                  lastDate: now,
                  helpText: 'اختر تاريخ الميلاد',
                  cancelText: 'إلغاء',
                  confirmText: 'تأكيد',
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.light(
                          primary: AppColors.primaryColor,
                          onPrimary: Colors.white,
                          onSurface: AppColors.textPrimaryColor,
                        ),
                        textButtonTheme: TextButtonThemeData(
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primaryColor,
                          ),
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (picked != null) {
                  final formatted =
                      "${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                  fieldState.didChange(formatted);
                  onBirthDateChanged(formatted);
                }
              },
              borderRadius: BorderRadius.circular(10.r),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'تاريخ الميلاد',
                  prefixIcon: const Icon(Icons.cake_outlined,
                      color: AppColors.iconSecondary),
                  suffixIcon: const Icon(Icons.calendar_month_rounded,
                      color: AppColors.iconSecondary),
                  labelStyle: AppTextStyles.labelMedium,
                  filled: true,
                  fillColor: AppColors.backgroundColor,
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: AppColors.borderColor, width: 1),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: AppColors.primaryColor, width: 1),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: AppColors.errorColor, width: 1.3),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: AppColors.errorColor, width: 1.3),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  errorText: fieldState.errorText,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
                ),
                child: Text(
                  selectedBirthDate ?? 'اختر تاريخ ميلادك',
                  style: selectedBirthDate != null
                      ? AppTextStyles.bodyMedium
                      : AppTextStyles.hint,
                ),
              ),
            );
          },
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