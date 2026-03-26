import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class CustomBottomSheetSelector<T> extends StatelessWidget {
  const CustomBottomSheetSelector({
    super.key,
    required this.title,
    required this.items,
    required this.itemBuilder,
    this.searchWidget,
    this.onItemSelected,
  });

  final String title;
  final List<T> items;
  final Widget Function(BuildContext, T) itemBuilder;
  final Widget? searchWidget;
  final ValueChanged<T>? onItemSelected;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required Widget Function(BuildContext, T) itemBuilder,
    Widget? searchWidget,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CustomBottomSheetSelector<T>(
        title: title,
        items: items,
        itemBuilder: itemBuilder,
        searchWidget: searchWidget,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.85.sh,
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
      ),
      child: Column(
        children: [
          // ── Handle ─────────────────────────────────────────────────────────
          SizedBox(height: 12.h),
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.borderColor,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          
          // ── Header ─────────────────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 10.h),
            child: Row(
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 18.sp,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),

          // ── Search Field ───────────────────────────────────────────────────
          if (searchWidget != null) 
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              child: searchWidget!,
            ),

          // ── List ───────────────────────────────────────────────────────────
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
              itemCount: items.length,
              separatorBuilder: (_, __) => Divider(
                color: AppColors.borderColor.withValues(alpha: 0.5),
                height: 1.h,
              ),
              itemBuilder: (context, index) {
                final item = items[index];
                return InkWell(
                  onTap: () {
                    if (onItemSelected != null) {
                      onItemSelected!(item);
                    } else {
                      Navigator.pop(context, item);
                    }
                  },
                  child: itemBuilder(context, item),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
