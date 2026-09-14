import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/auth/ui/widgets/register/additional_info_section.dart';
import 'package:wrattel/features/auth/ui/widgets/register/basic_info_section.dart';
import 'package:wrattel/features/auth/ui/widgets/register/complete_profile_bloc_listener.dart';
import 'package:wrattel/features/auth/ui/widgets/register/complete_profile_form_bloc_builder.dart';
import 'package:wrattel/features/auth/ui/widgets/register/password_section.dart';
import 'package:wrattel/features/auth/ui/widgets/step_indicator.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/avatar_picker.dart';

class ProfileFormSliver extends StatelessWidget {
  const ProfileFormSliver({super.key, 
    required this.nameController,
    required this.phoneController,
    required this.addressController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.selectedCountryId,
    required this.selectedGender,
    required this.selectedBirthDate,
    required this.selectedQualification,
    required this.selectedProfession,
    required this.isPasswordVisible,
    required this.isConfirmPasswordVisible,
    required this.passwordValue,
    required this.profilePhoto,
    required this.onCountryChanged,
    required this.onGenderChanged,
    required this.onBirthDateChanged,
    required this.onQualificationChanged,
    required this.onProfessionChanged,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.onPasswordChanged,
    required this.onImageSelected,
    required this.onComplete,
    required this.onSuccess,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController addressController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final int? selectedCountryId;
  final String? selectedGender;
  final String? selectedBirthDate;
  final String? selectedQualification;
  final String? selectedProfession;
  final bool isPasswordVisible;
  final bool isConfirmPasswordVisible;
  final String passwordValue;
  final File? profilePhoto;
  final ValueChanged<int?> onCountryChanged;
  final ValueChanged<String?> onGenderChanged;
  final ValueChanged<String?> onBirthDateChanged;
  final ValueChanged<String?> onQualificationChanged;
  final ValueChanged<String?> onProfessionChanged;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final ValueChanged<String?> onPasswordChanged;
  final ValueChanged<File?> onImageSelected;
  final VoidCallback onComplete;
  final VoidCallback onSuccess;

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 36.h, 24.w, 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Step Indicator ─────────────────────────────────────────
              const StepIndicator(currentStep: 3, totalSteps: 3),
              SizedBox(height: 20.h),

              // ── Avatar ─────────────────────────────────────────────────
              AvatarPicker(onImageSelected: onImageSelected),
              SizedBox(height: 28.h),

              // ── Basic Info ─────────────────────────────────────────────
              BasicInfoSection(
                nameController: nameController,
                phoneController: phoneController,
                addressController: addressController,
                selectedCountryId: selectedCountryId,
                onCountryChanged: onCountryChanged,
              ),
              SizedBox(height: 28.h),

              // ── Additional Info ────────────────────────────────────────
              AdditionalInfoSection(
                selectedGender: selectedGender,
                selectedBirthDate: selectedBirthDate,
                selectedQualification: selectedQualification,
                selectedProfession: selectedProfession,
                onGenderChanged: onGenderChanged,
                onBirthDateChanged: onBirthDateChanged,
                onQualificationChanged: onQualificationChanged,
                onProfessionChanged: onProfessionChanged,
              ),
              SizedBox(height: 28.h),

              // ── Password ───────────────────────────────────────────────
              PasswordSection(
                passwordController: passwordController,
                confirmPasswordController: confirmPasswordController,
                isPasswordVisible: isPasswordVisible,
                isConfirmPasswordVisible: isConfirmPasswordVisible,
                passwordValue: passwordValue,
                onTogglePassword: onTogglePassword,
                onToggleConfirmPassword: onToggleConfirmPassword,
                onPasswordChanged: onPasswordChanged,
              ),
              SizedBox(height: 32.h),

              // ── Submit Button ──────────────────────────────────────────
              CompleteProfileFormBlocBuilder(onComplete: onComplete),
              SizedBox(height: 16.h),

              // ── BlocListener ───────────────────────────────────────────
              CompleteProfileBlocListener(onSuccess: onSuccess),
            ],
          ),
        ),
      ),
    );
  }
}