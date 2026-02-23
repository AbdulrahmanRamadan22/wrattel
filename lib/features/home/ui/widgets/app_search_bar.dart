import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/home/ui/widgets/filter_button.dart';
import 'package:wrattel/features/home/ui/widgets/search_field.dart';

class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    this.hintText = 'ابحث...',
    this.controller,
    this.onChanged,
    this.onFilterTap,
  });

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  /// لو null — مش هيظهر زرار الفلتر
  final VoidCallback? onFilterTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        children: [
          Expanded(
            child: SearchField(
              hintText: hintText,
              controller: controller,
              onChanged: onChanged,
            ),
          ),
          if (onFilterTap != null) ...[
            SizedBox(width: 12.w),
            FilterButton(onTap: onFilterTap!),
          ],
        ],
      ),
    );
  }
}
