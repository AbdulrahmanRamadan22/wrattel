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
            builder: (context, state) {
              if (state is! NotificationsSuccess ||
                  state.notifications.isEmpty) {
                return SizedBox(width: 70.w);
              }
              final unreadCount = state.unreadCount;

              return Center(
                child: Padding(
                  padding: EdgeInsets.only(left: 16.w),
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
                    child: PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: AppColors.textPrimaryColor,
                        size: 20.sp,
                      ),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      color: Colors.white,
                      elevation: 8,
                      onSelected: (value) {
                        if (value == 'mark_read') {
                          context.read<NotificationsCubit>().markAllAsRead();
                        } else if (value == 'delete_all') {
                          _showDeleteAllConfirmation(context);
                        }
                      },
                      itemBuilder: (context) => [
                        if (unreadCount > 0)
                          PopupMenuItem(
                            value: 'mark_read',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.done_all_rounded,
                                  color: AppColors.primaryColor,
                                  size: 18.sp,
                                ),
                                SizedBox(width: 10.w),
                                Text(
                                  'تحديد الكل كمقروء',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.sp,
                                    color: AppColors.textPrimaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        PopupMenuItem(
                          value: 'delete_all',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_sweep_rounded,
                                color: AppColors.errorColor,
                                size: 18.sp,
                              ),
                              SizedBox(width: 10.w),
                              Text(
                                'حذف جميع الإشعارات',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.sp,
                                  color: AppColors.errorColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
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
          final bool showHeader =
              state is NotificationsSuccess && state.notifications.isNotEmpty;
          final int headerCount = showHeader ? 1 : 0;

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
                    headerCount +
                    groupKeys.length +
                    (state is NotificationsSuccess && state.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (showHeader && index == 0) {
                    final unreadCount = state.unreadCount;
                    return _buildHeaderActionBar(unreadCount);
                  }

                  final groupIndex = index - headerCount;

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
                        (notification) => _buildNotificationCard(
                          notification,
                          isSkeleton: isLoading,
                        ),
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

  Widget _buildHeaderActionBar(int unreadCount) {
    return Container(
      margin: EdgeInsets.only(top: 6.h, bottom: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.borderColor.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  color: unreadCount > 0
                      ? AppColors.primaryColor
                      : Colors.grey.shade400,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                unreadCount > 0
                    ? '$unreadCount إشعار غير مقروء'
                    : 'كل الإشعارات مقروءة',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: unreadCount > 0
                      ? AppColors.primaryColor
                      : AppColors.textSecondaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          Row(
            children: [
              if (unreadCount > 0) ...[
                InkWell(
                  onTap: () =>
                      context.read<NotificationsCubit>().markAllAsRead(),
                  borderRadius: BorderRadius.circular(8.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 9.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.done_all_rounded,
                          size: 14.sp,
                          color: AppColors.primaryColor,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'تحديد كمقروء',
                          style: TextStyle(
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryColor,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
              ],
              InkWell(
                onTap: () => _showDeleteAllConfirmation(context),
                borderRadius: BorderRadius.circular(8.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 9.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.errorColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.delete_sweep_rounded,
                        size: 14.sp,
                        color: AppColors.errorColor,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'حذف الكل',
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.errorColor,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(
    NotificationModel notification, {
    bool isSkeleton = false,
  }) {
    final bool isRead = notification.isRead ?? false;
    final color = _getNotificationColor(notification.type);

    final cardContent = Container(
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
                        crossAxisAlignment: CrossAxisAlignment.center,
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
                              width: 8.w,
                              height: 8.w,
                              margin: EdgeInsetsDirectional.only(start: 8.w),
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.45),
                                    blurRadius: 6,
                                    spreadRadius: 1,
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
                      SizedBox(height: 14.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildTimeTag(
                                    Icons.calendar_today_rounded,
                                    notification.date ?? '',
                                  ),
                                  SizedBox(width: 8.w),
                                  _buildTimeTag(
                                    Icons.access_time_filled_rounded,
                                    notification.time ?? '',
                                  ),
                                  if (notification.createdAt != null &&
                                      notification.createdAt!.isNotEmpty) ...[
                                    SizedBox(width: 10.w),
                                    Text(
                                      notification.createdAt!,
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        color: color.withValues(alpha: 0.8),
                                        fontWeight: FontWeight.w900,
                                        fontFamily: 'Cairo',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          if (!isSkeleton && notification.id != null)
                            Padding(
                              padding: EdgeInsetsDirectional.only(start: 8.w),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () async {
                                    final confirmed =
                                        await _showDeleteSingleConfirmation(
                                      context,
                                      notification,
                                    );
                                    if (confirmed == true) {
                                      _handleDeleteNotification(notification);
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(8.r),
                                  splashColor: AppColors.errorColor.withValues(
                                    alpha: 0.15,
                                  ),
                                  highlightColor: AppColors.errorColor.withValues(
                                    alpha: 0.08,
                                  ),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.errorColor.withValues(
                                        alpha: 0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(8.r),
                                      border: Border.all(
                                        color: AppColors.errorColor.withValues(
                                          alpha: 0.2,
                                        ),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.delete_outline_rounded,
                                          color: AppColors.errorColor,
                                          size: 14.sp,
                                        ),
                                        SizedBox(width: 4.w),
                                        Text(
                                          'حذف',
                                          style: TextStyle(
                                            color: AppColors.errorColor,
                                            fontSize: 10.5.sp,
                                            fontWeight: FontWeight.w800,
                                            fontFamily: 'Cairo',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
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
      ),
    );

    if (isSkeleton || notification.id == null) {
      return cardContent;
    }

    return Dismissible(
      key: ValueKey('notification_${notification.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        final confirmed =
            await _showDeleteSingleConfirmation(context, notification);
        return confirmed == true;
      },
      onDismissed: (direction) {
        _handleDeleteNotification(notification);
      },
      background: Container(
        margin: EdgeInsets.only(bottom: 18.h),
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        decoration: BoxDecoration(
          color: AppColors.errorColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: AppColors.errorColor.withValues(alpha: 0.25),
            width: 1.5,
          ),
        ),
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: AppColors.errorColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                color: AppColors.errorColor,
                size: 22.sp,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              'حذف',
              style: TextStyle(
                color: AppColors.errorColor,
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w900,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
      child: cardContent,
    );
  }

  Future<void> _handleDeleteNotification(NotificationModel notification) async {
    if (notification.id == null) return;
    final result = await context
        .read<NotificationsCubit>()
        .deleteNotification(notification.id!);
    if (mounted) {
      _showCustomSnackBar(
        context,
        message: result.message,
        isSuccess: result.success,
      );
    }
  }

  void _showCustomSnackBar(
    BuildContext context, {
    required String message,
    bool isSuccess = true,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: 8,
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        backgroundColor:
            isSuccess ? const Color(0xFF0F172A) : AppColors.errorColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: BorderSide(
            color: isSuccess
                ? AppColors.primaryColor.withValues(alpha: 0.3)
                : Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        content: Row(
          children: [
            Container(
              padding: EdgeInsets.all(6.r),
              decoration: BoxDecoration(
                color: isSuccess
                    ? AppColors.primaryColor.withValues(alpha: 0.2)
                    : Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSuccess
                    ? Icons.check_circle_rounded
                    : Icons.error_outline_rounded,
                color: isSuccess ? AppColors.primaryColor : Colors.white,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<bool?> _showDeleteSingleConfirmation(
    BuildContext context,
    NotificationModel notification,
  ) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 28.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 30,
                offset: const Offset(0, -10),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44.w,
                  height: 4.5.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                SizedBox(height: 20.h),
                Container(
                  width: 64.w,
                  height: 64.w,
                  decoration: BoxDecoration(
                    color: AppColors.errorColor.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.errorColor.withValues(alpha: 0.15),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.errorColor,
                      size: 30.sp,
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'حذف الإشعار',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimaryColor,
                    fontFamily: 'Cairo',
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'هل أنت متأكد من رغبتك في حذف هذا الإشعار نهائياً؟',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    color: AppColors.textSecondaryColor,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 24.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(sheetContext, false),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          side: BorderSide(
                            color: AppColors.borderColor.withValues(alpha: 0.8),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        child: Text(
                          'إلغاء',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondaryColor,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(sheetContext, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.errorColor,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        child: Text(
                          'حذف',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteAllConfirmation(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 28.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 30,
                offset: const Offset(0, -10),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44.w,
                  height: 4.5.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                SizedBox(height: 24.h),
                Container(
                  width: 72.w,
                  height: 72.w,
                  decoration: BoxDecoration(
                    color: AppColors.errorColor.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.errorColor.withValues(alpha: 0.15),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.delete_sweep_rounded,
                      color: AppColors.errorColor,
                      size: 34.sp,
                    ),
                  ),
                ),
                SizedBox(height: 18.h),
                Text(
                  'حذف جميع الإشعارات',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimaryColor,
                    fontFamily: 'Cairo',
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  'هل أنت متأكد من رغبتك في حذف كافة الإشعارات؟ لا يمكن التراجع عن هذه العملية بعد تأكيدها.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    color: AppColors.textSecondaryColor,
                    fontFamily: 'Cairo',
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 26.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          side: BorderSide(
                            color: AppColors.borderColor.withValues(alpha: 0.8),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        child: Text(
                          'إلغاء',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondaryColor,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(sheetContext);
                          final result = await context
                              .read<NotificationsCubit>()
                              .deleteAllNotifications();
                          if (context.mounted) {
                            _showCustomSnackBar(
                              context,
                              message: result.message,
                              isSuccess: result.success,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.errorColor,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        child: Text(
                          'تأكيد الحذف',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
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
