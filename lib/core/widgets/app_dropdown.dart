import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'custom_bottom_sheet_selector.dart';

class AppDropdown extends StatefulWidget {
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
  State<AppDropdown> createState() => _AppDropdownState();
}

class _AppDropdownState extends State<AppDropdown> {
  final _fieldKey = GlobalKey<FormFieldState<String>>();

  @override
  void didUpdateWidget(covariant AppDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final fieldState = _fieldKey.currentState;
        if (fieldState != null && fieldState.value != widget.value) {
          fieldState.didChange(widget.value);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      key: _fieldKey,
      initialValue: widget.value,
      validator: (v) =>
          (widget.value ?? v) == null ? '${widget.labelText} مطلوب' : null,
      builder: (fieldState) {
        return InkWell(
          onTap: widget.onTap ??
              () => _showDefaultBottomSheet(context, fieldState),
          borderRadius: BorderRadius.circular(10.r),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: widget.labelText,
              prefixIcon:
                  Icon(widget.prefixIcon, color: AppColors.iconSecondary),
              labelStyle: AppTextStyles.labelMedium,
              filled: true,
              fillColor: AppColors.backgroundColor,
              enabledBorder: OutlineInputBorder(
                borderSide:
                    const BorderSide(color: AppColors.borderColor, width: 1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide:
                    const BorderSide(color: AppColors.primaryColor, width: 1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              errorBorder: OutlineInputBorder(
                borderSide:
                    const BorderSide(color: AppColors.errorColor, width: 1.3),
                borderRadius: BorderRadius.circular(10.r),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderSide:
                    const BorderSide(color: AppColors.errorColor, width: 1.3),
                borderRadius: BorderRadius.circular(10.r),
              ),
              errorText: fieldState.errorText,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
              suffixIcon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.iconSecondary,
              ),
            ),
            child: Text(
              widget.value ?? widget.hintText,
              style: widget.value != null
                  ? AppTextStyles.bodyMedium
                  : AppTextStyles.hint,
            ),
          ),
        );
      },
    );
  }

  void _showDefaultBottomSheet(
    BuildContext context,
    FormFieldState<String> fieldState,
  ) async {
    if (widget.items == null || widget.onChanged == null) return;

    final selected = await CustomBottomSheetSelector.show<String>(
      context: context,
      title: 'اختر ${widget.labelText}',
      items: widget.items!,
      itemBuilder: (context, item) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
          child: Row(
            children: [
              Text(
                item,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: item == widget.value ? AppColors.primaryColor : null,
                ),
              ),
              const Spacer(),
              if (item == widget.value)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primaryColor,
                ),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      fieldState.didChange(selected);
      widget.onChanged!(selected);
    }
  }
}