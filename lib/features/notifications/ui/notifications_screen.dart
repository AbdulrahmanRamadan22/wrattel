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
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.8) {
      context.read<NotificationsCubit>().loadMore();
    }
  }

  Map<String, List<NotificationModel>> _groupNotifications(List<NotificationModel> notifications) {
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

      final compareDate = DateTime(notificationDate.year, notificationDate.month, notificationDate.day);

      if (compareDate == today) {
        groups['اليوم']!.add(notification);
      } else if (compareDate == yesterday) {
        groups['أمس']!.add(notification);
      } else {
        groups['سابقاً']!.add(notification);
      }
    }

    // Remove empty groups
    groups.removeWhere((key, value) => value.isEmpty);
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFA),
      appBar: AppBar(
        title: Text(
          'الإشعارات',
          style: TextStyle(
            color: AppColors.textPrimaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
            fontFamily: 'Cairo',
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimaryColor, size: 20.sp),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              final unreadCount = state is NotificationsSuccess ? state.unreadCount : 0;
              if (unreadCount == 0) return const SizedBox.shrink();
              
              return TextButton(
                onPressed: () => context.read<NotificationsCubit>().markAllAsRead(),
                child: Text(
                  'تحديد الكل كمقروء',
                  style: TextStyle(
                    color: AppColors.primaryColor,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              );
            },
          ),
          SizedBox(width: 8.w),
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
                title: 'جاري تحميل الإشعار...',
                message: 'هذا النص تجريبي لمحتوى الإشعار الذي سيظهر قريباً.',
                createdAt: 'منذ لحظات',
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
              onRefresh: () => context.read<NotificationsCubit>().getNotifications(isRefresh: true),
              color: AppColors.primaryColor,
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                itemCount: groupKeys.length + (state is NotificationsSuccess && state.hasMore ? 1 : 0),
                itemBuilder: (context, groupIndex) {
                  if (groupIndex >= groupKeys.length) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.h),
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }

                  final String groupName = groupKeys[groupIndex];
                  final List<NotificationModel> groupItems = groupedNotifications[groupName]!;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 20.h, bottom: 12.h, right: 4.w),
                        child: Text(
                          groupName,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimaryColor.withOpacity(0.6),
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                      ...groupItems.map((notification) => _buildNotificationCard(notification)),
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
    
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: InkWell(
        onTap: () {
          if (!isRead && notification.id != null) {
            context.read<NotificationsCubit>().markAsRead(notification.id!);
          }
          // Handle specific navigation if needed
        },
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          decoration: BoxDecoration(
            color: isRead ? Colors.white : Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isRead ? Colors.transparent : AppColors.primaryColor.withOpacity(0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isRead ? 0.03 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Status indicator line
                Container(
                  width: 4.w,
                  decoration: BoxDecoration(
                    color: isRead ? Colors.grey.shade300 : color,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(16.r),
                      bottomRight: Radius.circular(16.r),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon
                        Container(
                          width: 44.w,
                          height: 44.w,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            _getNotificationIcon(notification.type),
                            color: color,
                            size: 22.sp,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        // Text Content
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
                                        fontSize: 14.sp,
                                        fontWeight: isRead ? FontWeight.w600 : FontWeight.bold,
                                        color: AppColors.textPrimaryColor,
                                        fontFamily: 'Cairo',
                                      ),
                                    ),
                                  ),
                                  if (!isRead)
                                    Container(
                                      width: 6.w,
                                      height: 6.w,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primaryColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                notification.message ?? '',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: AppColors.textSecondaryColor,
                                  height: 1.4,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                              SizedBox(height: 12.h),
                              Row(
                                children: [
                                  Icon(Icons.access_time_rounded, size: 12.sp, color: Colors.grey.shade400),
                                  SizedBox(width: 4.w),
                                  Text(
                                    '${notification.time ?? ""} ${notification.createdAt ?? ""}',
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      color: Colors.grey.shade500,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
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
              width: 140.w,
              height: 140.w,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 70.sp,
                color: AppColors.primaryColor.withOpacity(0.3),
              ),
            ),
            SizedBox(height: 32.h),
            Text(
              'لا توجد إشعارات حالياً',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryColor,
                fontFamily: 'Cairo',
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'عندما تصلك إشعارات جديدة ستجدها هنا لتذكيرك بكل ما هو مهم.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textSecondaryColor,
                fontFamily: 'Cairo',
                height: 1.5,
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
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 60.sp, color: Colors.red.shade300),
            SizedBox(height: 16.h),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.textPrimaryColor,
                fontFamily: 'Cairo',
              ),
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () => context.read<NotificationsCubit>().getNotifications(isRefresh: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
              child: const Text('إعادة المحاولة', style: TextStyle(color: Colors.white, fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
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
        return Icons.notifications_active_rounded;
      case 'payment_success':
        return Icons.account_balance_wallet_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _getNotificationColor(String? type) {
    switch (type) {
      case 'teacher_cancelled_slot':
        return const Color(0xFFF44336);
      case 'teacher_started_session':
        return AppColors.primaryColor;
      case 'session_reminder':
        return const Color(0xFFFF9800);
      case 'payment_success':
        return const Color(0xFF4CAF50);
      default:
        return AppColors.primaryColor;
    }
  }
}