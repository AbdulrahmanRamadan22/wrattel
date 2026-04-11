import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../logic/notifications_cubit.dart';
import '../logic/notifications_state.dart';
import '../data/models/notifications_response.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<NotificationsCubit>().getNotifications(isRefresh: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      context.read<NotificationsCubit>().loadMore();
    }
  }

  Map<String, List<NotificationModel>> _groupNotifications(
    List<NotificationModel> notifications,
  ) {
    Map<String, List<NotificationModel>> groups = {
      'اليوم': [],
      'أمس': [],
      'سابقاً': [],
    };

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (var notification in notifications) {
      DateTime? notificationDate;
      if (notification.date != null) {
        try {
          notificationDate = DateFormat('yyyy-MM-dd').parse(notification.date!);
        } catch (_) {}
      }

      if (notificationDate == null) {
        groups['سابقاً']!.add(notification);
        continue;
      }

      final compareDate = DateTime(
        notificationDate.year,
        notificationDate.month,
        notificationDate.day,
      );

      if (compareDate == today) {
        groups['اليوم']!.add(notification);
      } else if (compareDate == yesterday) {
        groups['أمس']!.add(notification);
      } else {
        groups['سابقاً']!.add(notification);
      }
    }

    groups.removeWhere((key, value) => value.isEmpty);
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F9),
      appBar: AppBar(
        title: Text(
          'الإشعارات',
          style: TextStyle(
            color: AppColors.textPrimaryColor,
            fontWeight: FontWeight.w900,
            fontSize: 22.sp,
            fontFamily: 'Cairo',
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 75.h,
        leadingWidth: 70.w,
        leading: Center(
          child: Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(15.r),
              child: Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: AppColors.borderColor.withValues(alpha: 0.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.textPrimaryColor,
                  size: 18.sp,
                ),
              ),
            ),
          ),
        ),
        actions: [
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder:
                context.read<NotificationsCubit>().state is NotificationsSuccess
                ? (context, state) {
                    final unreadCount =
                        (state as NotificationsSuccess).unreadCount;
                    if (unreadCount == 0) return const SizedBox.shrink();

                    return Center(
                      child: Padding(
                        padding: EdgeInsets.only(left: 16.w),
                        child: TextButton(
                          onPressed: () => context
                              .read<NotificationsCubit>()
                              .markAllAsRead(),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 8.h,
                            ),
                            backgroundColor: AppColors.primaryColor.withValues(
                              alpha: 0.08,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: Text(
                            'تحديد كـل المقروء',
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w900,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                : (context, state) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          final bool isLoading = state is NotificationsLoading;
          List<NotificationModel> notifications = [];

          if (state is NotificationsSuccess) {
            notifications = state.notifications;
          } else if (isLoading) {
            notifications = List.generate(
              6,
              (index) => NotificationModel(
                id: index.toString(),
                title: 'جاري جلب الإشعارات...',
                message: 'تحميل البيانات بصورة آمنة وفائقة السرعة...',
                createdAt: 'لحظات',
                isRead: false,
                type: 'test',
                date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
              ),
            );
          }

          if (state is NotificationsError) {
            return _buildErrorState(state.error.message ?? 'حدث خطأ ما');
          }

          if (notifications.isEmpty && !isLoading) {
            return _buildEmptyState();
          }

          final groupedNotifications = _groupNotifications(notifications);
          final groupKeys = groupedNotifications.keys.toList();

          return Skeletonizer(
            enabled: isLoading,
            child: RefreshIndicator(
              onRefresh: () => context
                  .read<NotificationsCubit>()
                  .getNotifications(isRefresh: true),
              color: AppColors.primaryColor,
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.only(
                  top: 10.h,
                  left: 16.w,
                  right: 16.w,
                  bottom: 60.h,
                ),
                itemCount:
                    groupKeys.length +
                    (state is NotificationsSuccess && state.hasMore ? 1 : 0),
                itemBuilder: (context, groupIndex) {
                  if (groupIndex >= groupKeys.length) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 30.h),
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }

                  final String groupName = groupKeys[groupIndex];
                  final List<NotificationModel> groupItems =
                      groupedNotifications[groupName]!;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          top: 25.h,
                          bottom: 15.h,
                          right: 4.w,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 3.5.w,
                              height: 16.h,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primaryColor,
                                    AppColors.primaryColor.withValues(
                                      alpha: 0.3,
                                    ),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              groupName,
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimaryColor,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...groupItems.map(
                        (notification) => _buildNotificationCard(notification),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel notification) {
    final bool isRead = notification.isRead ?? false;
    final color = _getNotificationColor(notification.type);

    return Container(
      margin: EdgeInsets.only(bottom: 18.h),
      decoration: BoxDecoration(
        color: isRead ? Colors.white : const Color(0xFFF3FAF8),
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: isRead ? 0.02 : 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          if (!isRead)
            BoxShadow(
              color: AppColors.primaryColor.withValues(alpha: 0.03),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
        ],
        border: Border.all(
          color: isRead
              ? AppColors.borderColor.withValues(alpha: 0.5)
              : color.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22.r),
        child: InkWell(
          onTap: () {
            if (!isRead && notification.id != null) {
              context.read<NotificationsCubit>().markAsRead(notification.id!);
            }
          },
          child: Padding(
            padding: EdgeInsets.all(18.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Glassmorphism Icon Container
                Container(
                  width: 56.w,
                  height: 56.w,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withValues(alpha: 0.2),
                        color.withValues(alpha: 0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(color: color.withValues(alpha: 0.1)),
                  ),
                  child: Center(
                    child: Icon(
                      _getNotificationIcon(notification.type),
                      color: color,
                      size: 26.sp,
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              notification.title ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.5.sp,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimaryColor,
                                fontFamily: 'Cairo',
                                height: 1.2,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          if (!isRead)
                            Container(
                              width: 10.w,
                              height: 10.w,
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  colors: [color, color.withValues(alpha: 0.5)],
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.4),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        notification.message ?? '',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          color: isRead
                              ? AppColors.textSecondaryColor
                              : AppColors.textPrimaryColor,
                          height: 1.5,
                          fontFamily: 'Cairo',
                          fontWeight: isRead
                              ? FontWeight.w500
                              : FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Row(
                          children: [
                            _buildTimeTag(
                              Icons.calendar_today_rounded,
                              notification.date ?? '',
                            ),
                            SizedBox(width: 10.w),
                            _buildTimeTag(
                              Icons.access_time_filled_rounded,
                              notification.time ?? '',
                            ),
                            SizedBox(width: 20.w),
                            Text(
                              notification.createdAt ?? '',
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: color.withValues(alpha: 0.7),
                                fontWeight: FontWeight.w900,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeTag(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10.sp, color: Colors.grey.shade500),
          SizedBox(width: 4.w),
          Text(
            text,
            style: TextStyle(
              fontSize: 10.sp,
              color: Colors.grey.shade600,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 180.w,
              height: 180.w,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryColor.withValues(alpha: 0.1),
                    AppColors.primaryColor.withValues(alpha: 0.0),
                  ],
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.notifications_none_outlined,
                  size: 80.sp,
                  color: AppColors.primaryColor.withValues(alpha: 0.3),
                ),
              ),
            ),
            SizedBox(height: 30.h),
            Text(
              'لا توجد تنبيهات جديدة',
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimaryColor,
                fontFamily: 'Cairo',
              ),
            ),
            SizedBox(height: 15.h),
            Text(
              'صندوق الوارد الخاص بك فارغ تماماً في الوقت الحالي. سنقوم بإعلامك فور وصول أي تحديث مهم.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5.sp,
                color: AppColors.textSecondaryColor,
                fontFamily: 'Cairo',
                height: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(25.w),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 55.sp,
                color: Colors.red.shade400,
              ),
            ),
            SizedBox(height: 25.h),
            Text(
              'حدث خطأ في الاتصال',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimaryColor,
                fontFamily: 'Cairo',
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textSecondaryColor,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 35.h),
            InkWell(
              onTap: () => context.read<NotificationsCubit>().getNotifications(
                isRefresh: true,
              ),
              borderRadius: BorderRadius.circular(18.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 15.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(18.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Text(
                  'إعادة المحاولة',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String? type) {
    switch (type) {
      case 'teacher_cancelled_slot':
        return Icons.event_busy_rounded;
      case 'teacher_started_session':
        return Icons.videocam_rounded;
      case 'session_reminder':
        return Icons.auto_awesome_rounded;
      case 'payment_success':
        return Icons.verified_user_rounded;
      case 'admin_broadcast':
        return Icons.campaign_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  Color _getNotificationColor(String? type) {
    switch (type) {
      case 'teacher_cancelled_slot':
        return const Color(0xFFF43F5E); // Modern Rose
      case 'teacher_started_session':
        return AppColors.primaryColor;
      case 'session_reminder':
        return const Color(0xFFF59E0B); // Amber
      case 'payment_success':
        return const Color(0xFF10B981); // Emerald
      case 'admin_broadcast':
        return const Color(0xFF6366F1); // Indigo
      default:
        return AppColors.primaryColor;
    }
  }
}
