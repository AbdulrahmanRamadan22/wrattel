// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_text_styles.dart';
import '../theme/app_colors.dart';

// ignore: must_be_immutable
class AppTextFormField extends StatelessWidget {
  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? focusedBorder;
  final InputBorder? enabledBorder;
  final TextStyle? inputTextStyle;
  final TextStyle? hintStyle;
  final String hintText;
  final String? labelText;
  final bool? isObscureText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final Color? backgroundColor;
  final TextInputType? keyboardType;
  final TextDirection? textDirection;
  final TextEditingController? controller;
  final Function(String?) validator;
  final Iterable<String>? autofillHints;
  final Function(String?)? onChanged; // ← جديد
  void Function()? onTap;
  int? maxLines;
  bool readOnly;

  AppTextFormField({
    super.key,
    this.contentPadding,
    this.focusedBorder,
    this.enabledBorder,
    this.inputTextStyle,
    this.hintStyle,
    required this.hintText,
    this.labelText,
    this.isObscureText,
    this.suffixIcon,
    this.prefixIcon,
    this.backgroundColor,
    this.keyboardType,
    this.controller,
    required this.validator,
    this.autofillHints,
    this.onChanged, // ← جديد
    this.textDirection,
    this.maxLines,
    this.onTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isObscure = isObscureText ?? false;
    final int safeMaxLines = isObscure ? 1 : (maxLines ?? 1);

    return TextFormField(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      onTap: onTap,
      readOnly: readOnly,
      maxLines: safeMaxLines,
      autofillHints: autofillHints,
      keyboardType: keyboardType,
      controller: controller,
      textDirection: textDirection,
      onChanged: (v) => onChanged?.call(v), // ← جديد
      decoration: InputDecoration(
        border: InputBorder.none,
        isDense: true,
        contentPadding:
            contentPadding ??
            EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
        focusedBorder:
            focusedBorder ??
            OutlineInputBorder(
              borderSide: const BorderSide(
                color: AppColors.primaryColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(10.0),
            ),
        enabledBorder:
            enabledBorder ??
            OutlineInputBorder(
              borderSide: const BorderSide(
                color: AppColors.borderColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(10.0),
            ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.errorColor, width: 1.3),
          borderRadius: BorderRadius.circular(10.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.errorColor, width: 1.3),
          borderRadius: BorderRadius.circular(10.0),
        ),
        errorStyle: AppTextStyles.error,
        prefixStyle: AppTextStyles.error,
        hintStyle: hintStyle ?? AppTextStyles.hint,
        counterStyle: AppTextStyles.caption,
        labelStyle: AppTextStyles.labelMedium.copyWith(
          color: AppColors.textSecondaryColor,
        ),
        hintText: hintText,
        suffixIcon: suffixIcon,
        prefixIcon: prefixIcon,
        prefixIconColor: AppColors.iconSecondary,
        suffixIconColor: AppColors.iconSecondary,
        labelText: labelText,
        fillColor: backgroundColor ?? AppColors.backgroundColor,
        filled: true,
      ),
      obscureText: isObscure,
      style: inputTextStyle ?? AppTextStyles.bodyMedium,
      validator: (value) => validator(value),
    );
  }
}
