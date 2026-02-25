import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/app_validators.dart';
import '../../../../../core/widgets/app_text_form_field.dart';
import '../../../../../core/widgets/section_label.dart';
import '../../../data/models/countries_response.dart';
import '../../../logic/auth_cubit.dart';
import '../../../logic/auth_state.dart';

class BasicInfoSection extends StatelessWidget {
  const BasicInfoSection({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.addressController,
    required this.selectedCountryId,
    required this.onCountryChanged,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController addressController;
  final int? selectedCountryId;
  final ValueChanged<int?> onCountryChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel(label: 'المعلومات الأساسية'),
        SizedBox(height: 14.h),

        // ── Name ───────────────────────────────────────────────────────────
        AppTextFormField(
          controller: nameController,
          hintText: 'أدخل اسمك الكامل',
          labelText: 'الاسم الكامل',
          keyboardType: TextInputType.name,
          prefixIcon: const Icon(Icons.person_outline_rounded),
          validator: AppValidators.name,
        ),
        SizedBox(height: 14.h),

        // ── Phone ──────────────────────────────────────────────────────────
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

        // ── Country dropdown from API ───────────────────────────────────────
        BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (_, current) =>
              current is GetCountriesLoading ||
              current is GetCountriesSuccess ||
              current is GetCountriesFailure,
          builder: (context, state) {
            if (state is GetCountriesLoading) {
              return _CountryLoadingField();
            }

            final countries =
                state is GetCountriesSuccess ? state.countries : <CountryModel>[];

            return DropdownButtonFormField<int>(
              value: selectedCountryId,
              isExpanded: true,
              decoration: _dropdownDecoration(),
              hint: const Text('اختر بلدك'),
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              items: countries
                  .map(
                    (c) => DropdownMenuItem<int>(
                      value: c.id,
                      child: Text(c.name),
                    ),
                  )
                  .toList(),
              onChanged: onCountryChanged,
              validator: (v) => v == null ? 'البلد مطلوب' : null,
            );
          },
        ),
        SizedBox(height: 14.h),

        // ── Address ────────────────────────────────────────────────────────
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

  InputDecoration _dropdownDecoration() {
    return InputDecoration(
      labelText: 'البلد',
      prefixIcon: const Icon(Icons.public_outlined),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 20.w,
        vertical: 18.h,
      ),
    );
  }
}

// ── Loading placeholder ────────────────────────────────────────────────────────

class _CountryLoadingField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          SizedBox(width: 16.w),
          const Icon(Icons.public_outlined, color: Colors.grey),
          SizedBox(width: 12.w),
          const Text('جاري تحميل الدول...', style: TextStyle(color: Colors.grey)),
          const Spacer(),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: SizedBox(
              width: 16.w,
              height: 16.w,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ],
      ),
    );
  }
}