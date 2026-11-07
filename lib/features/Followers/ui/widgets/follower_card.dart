import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/routing/routes_name.dart';
import '../../data/models/followers_response.dart';
import '../../logic/follower_cubit.dart';
import '../../logic/follower_state.dart';

class FollowerCard extends StatelessWidget {
  final FollowerModel follower;

  const FollowerCard({super.key, required this.follower});

  String get _avatarChar =>
      follower.name?.isNotEmpty == true ? follower.name![0] : 'ت';

  /// Returns age from the API field, or calculates it from birth_date as fallback
  int? get _age {
    if (follower.age != null) return follower.age;
    if (follower.birthDate == null || follower.birthDate!.isEmpty) return null;
    try {
      final birth = DateTime.parse(follower.birthDate!);
      final today = DateTime.now();
      int age = today.year - birth.year;
      if (today.month < birth.month ||
          (today.month == birth.month && today.day < birth.day)) {
        age--;
      }
      return age;
    } catch (_) {
      return null;
    }
  }

  /// Formats next_session string to readable Arabic date and time
  Map<String, String>? get _sessionInfo {
    if (follower.nextSession == null || follower.nextSession!.isEmpty) {
      return null;
    }
    try {
      final dt = DateTime.parse(follower.nextSession!).toLocal();
      final months = [
        'يناير', 'فبراير', 'مارس', 'إبريل', 'مايو', 'يونيو',
        'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
      ];
      final days = [
        'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس',
        'الجمعة', 'السبت', 'الأحد'
      ];
      final dayName = days[dt.weekday - 1];
      final dateStr = '$dayName  ${dt.day} ${months[dt.month - 1]}';
      final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final minute = dt.minute.toString().padLeft(2, '0');
      final ampm = dt.hour < 12 ? 'ص' : 'م';
      final timeStr = '$hour12:$minute $ampm';
      return {'date': dateStr, 'time': timeStr};
    } catch (_) {
      return {'date': follower.nextSession!, 'time': ''};
    }
  }

  String? get _imageUrl {
    if (follower.avatar != null && follower.avatar!.isNotEmpty) {
      return follower.avatar;
    }
    if (follower.profilePhotoPath != null && follower.profilePhotoPath!.isNotEmpty) {
      return follower.profilePhotoPath;
    }
    return null;
  }

  Widget _buildAvatar() {
    final imageUrl = _imageUrl;
    if (imageUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          width: 64.w,
          height: 64.w,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(
            width: 64.w,
            height: 64.w,
            decoration: BoxDecoration(
              color: const Color(0xFFE2F0EC),
              borderRadius: BorderRadius.circular(16.r),
            ),
            alignment: Alignment.center,
            child: Text(
              _avatarChar,
              style: TextStyle(
                color: AppColors.primaryColor,
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          errorWidget: (_, __, ___) => Container(
            width: 64.w,
            height: 64.w,
            decoration: BoxDecoration(
              color: const Color(0xFFE2F0EC),
              borderRadius: BorderRadius.circular(16.r),
            ),
            alignment: Alignment.center,
            child: Text(
              _avatarChar,
              style: TextStyle(
                color: AppColors.primaryColor,
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      );
    }
    // No image → show first letter
    return Container(
      width: 64.w,
      height: 64.w,
      decoration: BoxDecoration(
        color: const Color(0xFFE2F0EC),
        borderRadius: BorderRadius.circular(16.r),
      ),
      alignment: Alignment.center,
      child: Text(
        _avatarChar,
        style: TextStyle(
          color: AppColors.primaryColor,
          fontSize: 24.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showActionsSheet(BuildContext context) {
    final cubit = context.read<FollowerCubit>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _FollowerActionsSheet(
          follower: follower,
          avatarChar: _avatarChar,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = (follower.progressPercentage ?? 0).toDouble() / 100;
    final sessionData = _sessionInfo;
    final hasSession = sessionData != null;

    return Container(
      margin: EdgeInsets.only(bottom: AppDimensions.spaceM.h),
      padding: EdgeInsets.all(AppDimensions.paddingM.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000), // 5% opacity
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              _buildAvatar(),
              SizedBox(width: 14.w),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      follower.name ?? 'بدون اسم',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${_age != null ? '$_age سنوات • ' : ''}${follower.readingLevel ?? 'غير محدد'}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: const Color(0xFF9CA3AF),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (hasSession) ...[
                      SizedBox(height: 10.h),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED), // Light orange bg
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.access_time_rounded, color: const Color(0xFFD97706), size: 14.sp),
                            SizedBox(width: 6.w),
                            Text(
                              'الجلسة: ${sessionData['date']}${sessionData['time']!.isNotEmpty ? ', ${sessionData['time']}' : ''}',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: const Color(0xFFD97706),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Settings Icon
              GestureDetector(
                onTap: () => _showActionsSheet(context),
                child: Container(
                  padding: EdgeInsets.all(8.w),
                  color: Colors.transparent,
                  child: Icon(
                    Icons.settings_outlined,
                    color: const Color(0xFF9CA3AF),
                    size: 24.sp,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // ── Quick info chips ─────────────────────────────────────
          Row(
            children: [
              _InfoChip(
                icon: Icons.calendar_month_rounded,
                label: '${follower.sessionsThisMonth ?? 0} جلسة',
                color: Colors.blue,
              ),
              SizedBox(width: 8.w),
              _InfoChip(
                icon: Icons.timer_rounded,
                label: '${follower.dependentAvailableMinutes ?? 0} دقيقة',
                color: AppColors.accentColor,
              ),
            ],
          ),

          SizedBox(height: 16.h),
          
          // Progress Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'مستوى الإنجاز',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: const Color(0xFF6B7280),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFFF3F4F6),
              color: AppColors.primaryColor,
              minHeight: 8.h,
            ),
          ),
          
          SizedBox(height: 24.h),
          // Buttons
          _ActionBtn(
            icon: Icons.assignment_turned_in_rounded,
            label: 'تقرير الأداء',
            color: const Color(0xFF10B981),
            bgColor: const Color(0xFFECFDF5),
            onTap: () {
              Navigator.pushNamed(
                context,
                RoutesName.followerReportScreen,
                arguments: follower,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18.sp),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Info Chip ────────────────────────────────────────────────────────────────
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 13.sp),
          SizedBox(width: 5.w),
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Bottom Sheet ─────────────────────────────────────────────────────────────
class _FollowerActionsSheet extends StatefulWidget {
  final FollowerModel follower;
  final String avatarChar;

  int get followerId => follower.id ?? 0;
  String get name => follower.name ?? 'بدون اسم';

  const _FollowerActionsSheet({
    required this.follower,
    required this.avatarChar,
  });

  @override
  State<_FollowerActionsSheet> createState() => _FollowerActionsSheetState();
}

class _FollowerActionsSheetState extends State<_FollowerActionsSheet> {
  @override
  Widget build(BuildContext context) {
    return BlocListener<FollowerCubit, FollowerState>(
      listenWhen: (_, s) =>
          s is DeleteFollowerSuccess ||
          s is DeleteFollowerFailure ||
          s is DeleteFollowerLoading,
      listener: (context, state) {
        if (state is DeleteFollowerSuccess) {
          Navigator.pop(context); // أغلق الشيت بس
          context.read<FollowerCubit>().getFollowers(isRefresh: true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('تم إلغاء متابعة التابع بنجاح'),
              backgroundColor: AppColors.primaryColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          );
        } else if (state is DeleteFollowerFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error.getErrorMessage()),
              backgroundColor: AppColors.errorColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 32.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.borderColor,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Container(
                  width: 48.w,
                  height: 48.w,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    widget.avatarChar,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.name,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'إدارة الملف الشخصي',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 20.h),
            Divider(color: AppColors.borderColor, height: 1),
            SizedBox(height: 12.h),
            _ActionTile(
              icon: Icons.edit_rounded,
              label: 'تعديل بيانات التابع',
              subtitle: 'تحديث المعلومات الشخصية والتفضيلات',
              iconBgColor: AppColors.lightMint,
              iconColor: AppColors.primaryColor,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(
                  context,
                  RoutesName.editFollowerScreen,
                  arguments: widget.follower,
                );
              },
            ),
            SizedBox(height: 8.h),
            _ActionTile(
              icon: Icons.person_remove_rounded,
              label: 'إلغاء متابعة التابع',
              subtitle: 'إلغاء المتابعة وفك الارتباط بهذا الحساب',
              iconBgColor: const Color(0xFFFFEBEE),
              iconColor: AppColors.errorColor,
              labelColor: AppColors.errorColor,
              onTap: () => _confirmDelete(context),
            ),
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    side: BorderSide(color: AppColors.borderColor),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'إلغاء',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.textSecondaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext sheetContext) {
    showDialog(
      context: sheetContext,
      builder: (ctx) => BlocProvider.value(
        value: sheetContext.read<FollowerCubit>(),
        child: BlocBuilder<FollowerCubit, FollowerState>(
          buildWhen: (_, s) =>
              s is DeleteFollowerLoading ||
              s is DeleteFollowerSuccess ||
              s is DeleteFollowerFailure,
          builder: (ctx2, state) {
            final isLoading = state is DeleteFollowerLoading;
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r)),
              title: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFEBEE),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_remove_rounded,
                      color: AppColors.errorColor,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Text('إلغاء متابعة التابع',
                      style: AppTextStyles.titleSmall),
                ],
              ),
              content: Text(
                'هل أنت متأكد من إلغاء متابعة "${widget.name}"؟',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondaryColor,
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      isLoading ? null : () => Navigator.pop(ctx),
                  child: Text(
                    'تراجع',
                    style:
                        TextStyle(color: AppColors.textSecondaryColor),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.errorColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    padding: EdgeInsets.symmetric(
                        horizontal: 20.w, vertical: 10.h),
                  ),
                  onPressed: isLoading
                      ? null
                      : () {
                          Navigator.pop(ctx);
                          sheetContext
                              .read<FollowerCubit>()
                              .deleteFollower(widget.followerId);
                        },
                  child: isLoading
                      ? SizedBox(
                          width: 18.w,
                          height: 18.w,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('إلغاء المتابعة',
                          style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ─── Action Tile ──────────────────────────────────────────────────────────────
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color iconBgColor;
  final Color iconColor;
  final Color? labelColor;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.iconBgColor,
    required this.iconColor,
    required this.onTap,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20.sp),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTextStyles.labelLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: labelColor ?? AppColors.textPrimaryColor,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondaryColor,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14.sp,
                color: AppColors.textSecondaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
