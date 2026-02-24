import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/app_validators.dart';
import '../../../../../core/widgets/app_dropdown.dart';
import '../../../../../core/widgets/app_text_form_field.dart';
import '../../../../../core/widgets/section_label.dart';
import '../../../data/profile_data.dart';

class BasicInfoSection extends StatelessWidget {
  const BasicInfoSection({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.addressController,
    required this.selectedCountry,
    required this.onCountryChanged,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController addressController;
  final String? selectedCountry;
  final ValueChanged<String?> onCountryChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel(label: 'المعلومات الأساسية'),
        SizedBox(height: 14.h),
        AppTextFormField(
          controller: nameController,
          hintText: 'أدخل اسمك الكامل',
          labelText: 'الاسم الكامل',
          keyboardType: TextInputType.name,
          prefixIcon: const Icon(Icons.person_outline_rounded),
          validator: AppValidators.name,
        ),
        SizedBox(height: 14.h),
        AppTextFormField(
          controller: phoneController,
          hintText: 'أدخل رقم جوالك',
          labelText: 'رقم الجوال',
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          prefixIcon: const Icon(Icons.phone_outlined),
          validator: AppValidators.phone,
        ),
        SizedBox(height: 14.h),
        AppDropdown(
          value: selectedCountry,
          labelText: 'البلد',
          hintText: 'اختر بلدك',
          prefixIcon: Icons.public_outlined,
          items: ProfileData.countries,
          onChanged: onCountryChanged,
        ),
        SizedBox(height: 14.h),
        AppTextFormField(
          controller: addressController,
          hintText: 'أدخل عنوانك',
          labelText: 'العنوان',
          prefixIcon: const Icon(Icons.location_on_outlined),
          validator: AppValidators.required('العنوان'),
        ),
      ],
    );
  }
}