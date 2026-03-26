// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:wrattel/features/auth/ui/widgets/register/additional_info_section.dart';
// import 'package:wrattel/features/auth/ui/widgets/register/basic_info_section.dart';
// import 'package:wrattel/features/auth/ui/widgets/register/password_section.dart';
// import 'package:wrattel/features/auth/ui/widgets/step_indicator.dart';

// import '../../../../../core/theme/app_colors.dart';
// import '../../../../../core/widgets/app_button.dart';
// import '../../../../../core/widgets/avatar_picker.dart';

// class ProfileFormCard extends StatelessWidget {
//   const ProfileFormCard({super.key, 
//     required this.formKey,
//     required this.nameController,
//     required this.phoneController,
//     required this.addressController,
//     required this.passwordController,
//     required this.confirmPasswordController,
//     required this.selectedCountry,
//     required this.selectedGender,
//     required this.selectedQualification,
//     required this.selectedProfession,
//     required this.isPasswordVisible,
//     required this.isConfirmPasswordVisible,
//     required this.isLoading,
//     required this.passwordValue,
//     required this.onCountryChanged,
//     required this.onGenderChanged,
//     required this.onQualificationChanged,
//     required this.onProfessionChanged,
//     required this.onTogglePassword,
//     required this.onToggleConfirmPassword,
//     required this.onPasswordChanged,
//     required this.onComplete,
//   });

//   final GlobalKey<FormState> formKey;
//   final TextEditingController nameController;
//   final TextEditingController phoneController;
//   final TextEditingController addressController;
//   final TextEditingController passwordController;
//   final TextEditingController confirmPasswordController;
//   final String? selectedCountry;
//   final String? selectedGender;
//   final String? selectedQualification;
//   final String? selectedProfession;
//   final bool isPasswordVisible;
//   final bool isConfirmPasswordVisible;
//   final bool isLoading;
//   final String passwordValue;
//   final ValueChanged<String?> onCountryChanged;
//   final ValueChanged<String?> onGenderChanged;
//   final ValueChanged<String?> onQualificationChanged;
//   final ValueChanged<String?> onProfessionChanged;
//   final VoidCallback onTogglePassword;
//   final VoidCallback onToggleConfirmPassword;
//   final ValueChanged<String?> onPasswordChanged;
//   final VoidCallback onComplete;

//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: DecoratedBox(
//         decoration: BoxDecoration(
//           color: AppColors.backgroundColor,
//           borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
//         ),
//         child: SingleChildScrollView(
//           padding: EdgeInsets.fromLTRB(24.w, 36.h, 24.w, 24.h),
//           child: Form(
//             key: formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 const StepIndicator(currentStep: 3, totalSteps: 3),
//                 SizedBox(height: 28.h),
//                 const AvatarPicker(),
//                 SizedBox(height: 28.h),
//                 BasicInfoSection(
//                   nameController: nameController,
//                   phoneController: phoneController,
//                   addressController: addressController,
//                   selectedCountry: selectedCountry,
//                   onCountryChanged: onCountryChanged,
//                 ),
//                 SizedBox(height: 28.h),
//                 AdditionalInfoSection(
//                   selectedGender: selectedGender,
//                   selectedQualification: selectedQualification,
//                   selectedProfession: selectedProfession,
//                   onGenderChanged: onGenderChanged,
//                   onQualificationChanged: onQualificationChanged,
//                   onProfessionChanged: onProfessionChanged,
//                 ),
//                 SizedBox(height: 28.h),
//                 PasswordSection(
//                   passwordController: passwordController,
//                   confirmPasswordController: confirmPasswordController,
//                   isPasswordVisible: isPasswordVisible,
//                   isConfirmPasswordVisible: isConfirmPasswordVisible,
//                   passwordValue: passwordValue,
//                   onTogglePassword: onTogglePassword,
//                   onToggleConfirmPassword: onToggleConfirmPassword,
//                   onPasswordChanged: onPasswordChanged,
//                 ),
//                 SizedBox(height: 32.h),
//                 AppButton(
//                   buttonText: 'إنشاء الحساب',
//                   onPressed: onComplete,
//                   isLoading: isLoading,
//                 ),
//                 SizedBox(height: 16.h),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }