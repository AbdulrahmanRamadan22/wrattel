import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';

/// Floating App Bar — shows current Surah/Juz, tapping opens the index sheet
class QuranFloatingAppBar extends StatelessWidget {
  final String title;
  final VoidCallback onBackTap;
  final VoidCallback onTitleTap;

  const QuranFloatingAppBar({
    super.key,
    required this.title,
    required this.onBackTap,
    required this.onTitleTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: ScreenUtil().statusBarHeight + 8.h,
        bottom: 12.h,
        left: 16.w,
        right: 16.w,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: onBackTap,
            child: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(Icons.arrow_back_ios_new_rounded, size: 16.sp, color: const Color(0xFF1E293B)),
            ),
          ),
          SizedBox(width: 12.w),

          // Title pill — tapping opens the index
          Expanded(
            child: GestureDetector(
              onTap: onTitleTap,
              child: Container(
                height: 38.h,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.menu_book_rounded, color: AppColors.primaryColor, size: 16.sp),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryColor,
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(Icons.expand_more_rounded, color: AppColors.primaryColor, size: 18.sp),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Floating Bottom Bar — premium redesign with gradient and glow
class QuranFloatingBottomBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPageTap;

  const QuranFloatingBottomBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPrevious,
    required this.onNext,
    required this.onPageTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFirst = currentPage <= 1;
    final bool isLast = currentPage >= totalPages;
    final double progress = totalPages > 0 ? currentPage / totalPages : 0;

    return Container(
      height: 72.h,
      margin: EdgeInsets.only( bottom: 60.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryColor.withValues(alpha: 0.95),
            AppColors.primaryColor,
            const Color(0xFF059669),
          ],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.45),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Progress bar at the top of the bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 3,
                backgroundColor: Colors.white.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withValues(alpha: 0.7)),
              ),
            ),
          ),

          // Controls row
          Row(
            children: [
              // Previous
              _GlowNavButton(
                icon: Icons.chevron_left_rounded,
                onTap: isFirst ? null : onPrevious,
                isDisabled: isFirst,
              ),

              // Page counter pill
              Expanded(
                child: GestureDetector(
                  onTap: onPageTap,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '$currentPage',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.w900,
                                fontSize: 22.sp,
                                color: Colors.white,
                                height: 1.1,
                              ),
                            ),
                            TextSpan(
                              text: ' / $totalPages',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.w500,
                                fontSize: 13.sp,
                                color: Colors.white.withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'اضغط للانتقال',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 9.sp,
                          color: Colors.white.withValues(alpha: 0.5),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Next
              _GlowNavButton(
                icon: Icons.chevron_right_rounded,
                onTap: isLast ? null : onNext,
                isDisabled: isLast,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GlowNavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool isDisabled;

  const _GlowNavButton({required this.icon, required this.onTap, required this.isDisabled});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64.w,
        height: double.infinity,
        alignment: Alignment.center,
        child: Container(
          width: 40.w,
          height: 40.w,
          decoration: BoxDecoration(
            color: isDisabled ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isDisabled ? Colors.transparent : Colors.white.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            size: 26.sp,
            color: isDisabled ? Colors.white.withValues(alpha: 0.2) : Colors.white,
          ),
        ),
      ),
    );
  }
}