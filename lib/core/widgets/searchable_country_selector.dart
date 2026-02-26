import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../../features/auth/data/models/countries_response.dart';
import 'custom_bottom_sheet_selector.dart';

class SearchableCountrySelector extends StatefulWidget {
  const SearchableCountrySelector({
    super.key,
    required this.countries,
    required this.onCountrySelected,
  });

  final List<CountryModel> countries;
  final ValueChanged<CountryModel> onCountrySelected;

  @override
  State<SearchableCountrySelector> createState() => _SearchableCountrySelectorState();
}

class _SearchableCountrySelectorState extends State<SearchableCountrySelector> {
  late List<CountryModel> _filteredCountries;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredCountries = widget.countries;
  }

  void _filterCountries(String query) {
    setState(() {
      _filteredCountries = widget.countries
          .where((country) =>
              country.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomBottomSheetSelector<CountryModel>(
      title: 'اختر الدولة',
      items: _filteredCountries,
      searchWidget: TextField(
        controller: _searchController,
        onChanged: _filterCountries,
        decoration: InputDecoration(
          hintText: 'ابحث عن دولة...',
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primaryColor),
          filled: true,
          fillColor: AppColors.primaryColor.withValues(alpha: 0.05),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15.r),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        ),
      ),
      itemBuilder: (context, country) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.public_outlined, color: AppColors.primaryColor),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  country.name,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14.sp,
                color: AppColors.iconSecondary,
              ),
            ],
          ),
        );
      },
      onItemSelected: (country) {
        widget.onCountrySelected(country);
        Navigator.pop(context);
      },
    );
  }
}
