import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/app_validators.dart';
import '../../../../../core/widgets/app_dropdown.dart';
import '../../../../../core/widgets/app_text_form_field.dart';
import '../../../../../core/widgets/searchable_country_selector.dart';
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

        // ── Country dropdown with Search ────────────────────────────────────
        BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (_, current) =>
              current is GetCountriesLoading ||
              current is GetCountriesSuccess ||
              current is GetCountriesFailure,
          builder: (context, state) {
            final countries =
                state is GetCountriesSuccess ? state.countries : <CountryModel>[];
            final selectedCountry = countries.isEmpty
                ? null
                : countries.cast<CountryModel?>().firstWhere(
                      (c) => c?.id == selectedCountryId,
                      orElse: () => null,
                    );

            return AppDropdown(
              value: selectedCountry?.name,
              labelText: 'البلد',
              hintText: state is GetCountriesLoading ? 'جاري التحميل...' : 'اختر بلدك',
              prefixIcon: Icons.public_outlined,
              onTap: state is GetCountriesLoading || countries.isEmpty
                  ? null
                  : () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => SearchableCountrySelector(
                          countries: countries,
                          onCountrySelected: (country) {
                            onCountryChanged(country.id);
                          },
                        ),
                      );
                    },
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


}

