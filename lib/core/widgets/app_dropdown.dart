import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'custom_bottom_sheet_selector.dart';

class AppDropdown extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.value,
    required this.labelText,
    required this.hintText,
    required this.prefixIcon,
    this.items,
    this.onChanged,
    this.onTap,
  });

  final String? value;
  final String labelText;
  final String hintText;
  final IconData prefixIcon;
  final List<String>? items;
  final ValueChanged<String?>? onChanged;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () => _showDefaultBottomSheet(context),
      borderRadius: BorderRadius.circular(10.r),
      child: FormField<String>(
        initialValue: value,
        validator: (v) => v == null ? '$labelText مطلوب' : null,
        builder: (fieldState) {
          return InputDecorator(
            decoration: InputDecoration(
              labelText: labelText,
              prefixIcon: Icon(prefixIcon, color: AppColors.iconSecondary),
              labelStyle: AppTextStyles.labelMedium,
              filled: true,
              fillColor: AppColors.backgroundColor,
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: AppColors.borderColor, width: 1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: AppColors.primaryColor, width: 1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              errorBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: AppColors.errorColor, width: 1.3),
                borderRadius: BorderRadius.circular(10.r),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: AppColors.errorColor, width: 1.3),
                borderRadius: BorderRadius.circular(10.r),
              ),
              errorText: fieldState.errorText,
              contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
              suffixIcon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.iconSecondary,
              ),
            ),
            child: Text(
              value ?? hintText,
              style: value != null
                  ? AppTextStyles.bodyMedium
                  : AppTextStyles.hint,
            ),
          );
        },
      ),
    );
  }

  void _showDefaultBottomSheet(BuildContext context) async {
    if (items == null || onChanged == null) return;

    final selected = await CustomBottomSheetSelector.show<String>(
      context: context,
      title: 'اختر $labelText',
      items: items!,
      itemBuilder: (context, item) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
          child: Row(
            children: [
              Text(
                item,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: item == value ? AppColors.primaryColor : null,
                ),
              ),
              const Spacer(),
              if (item == value)
                const Icon(Icons.check_circle_rounded, color: AppColors.primaryColor),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      onChanged!(selected);
    }
  }
}