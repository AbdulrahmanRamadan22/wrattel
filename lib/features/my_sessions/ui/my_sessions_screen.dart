import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:intl/intl.dart' as intl;
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/routing/routes_name.dart';
import '../logic/calls_cubit.dart';
import '../logic/calls_state.dart';
import '../data/models/calls_response.dart';

class MySessionsScreen extends StatelessWidget {
  const MySessionsScreen({super.key});

  Future<void> _downloadRecording(String? url) async {
    if (url == null || url.isEmpty) return;
    try {
      final Uri uri = Uri.parse(url);
      // Try launching in external application directly
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      
      if (!launched) {
        // Fallback to platform default if external app fails
        await launchUrl(uri);
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CallsCubit, CallsState>(
      builder: (context, state) {
        final bool isLoading = state is CallsLoading;
        List<CallModel> calls = [];
        if (state is CallsSuccess) {
          // Only show ended sessions as requested
          calls = state.calls.where((c) => c.status == 'ended').toList();
        } else if (isLoading) {
          // Provide dummy data for a better shimmer experience
          calls = List.generate(
            5,
            (index) => CallModel(
              id: index,
              teacherName: 'اسم المعلم يظهر هنا',
              status: 'ended',
              durationMinutes: 30,
              startedAt: DateTime.now().toString(),
              recordingUrl: 'https://example.com',
              isRated: false,
            ),
          );
        }

        // Calculate stats using only the filtered (completed) sessions
        final int totalSessions = calls.length;
        final double avgRating = calls.where((c) => c.isRated == true).isEmpty
            ? 0.0
            : calls.where((c) => c.isRated == true).map((c) => (c.ratingStars ?? 0).toDouble()).reduce((a, b) => a + b) /
                calls.where((c) => c.isRated == true).length;

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: () => context.read<CallsCubit>().getCalls(isRefresh: true),
              color: AppColors.primaryColor,
              child: Skeletonizer(
                enabled: isLoading,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Text(
                        'سجل الجلسات',
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0D5C4D),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'أرشيف تعليمي متكامل لرحلتك مع القرآن.',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.textSecondaryColor,
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // Achievement Cards
                      Row(
                        children: [
                          // Total Sessions
                          Expanded(
                            child: Container(
                              height: 82.h,
                              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topRight,
                                  end: Alignment.bottomLeft,
                                  colors: [
                                    AppColors.primaryColor,
                                    AppColors.primaryColor.withOpacity(0.8),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(24.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primaryColor.withOpacity(0.25),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    top: -10,
                                    right: -10,
                                    child: CircleAvatar(
                                      radius: 30,
                                      backgroundColor: Colors.white.withOpacity(0.05),
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'إنجازك الكلي',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.85),
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        '$totalSessions جلسة',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          // Rating
                          Expanded(
                            child: Container(
                              height: 82.h,
                              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.08),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                                border: Border.all(color: Colors.grey.withOpacity(0.05)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'التقييم العام',
                                          style: TextStyle(
                                            color: AppColors.textSecondaryColor,
                                            fontSize: 10.sp,
                                          ),
                                        ),
                                        Text(
                                          avgRating > 0 ? avgRating.toStringAsFixed(1) : '–',
                                          style: TextStyle(
                                            color: AppColors.primaryColor,
                                            fontSize: 18.sp,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.star_rounded,
                                    color: Colors.amber,
                                    size: 28.sp,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),

                      // List Title
                      Text(
                        'الجلسات السابقة',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryColor,
                        ),
                      ),
                      SizedBox(height: 12.h),

                      if (calls.isEmpty && !isLoading)
                        Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.h),
                            child: Text(
                              'لا يوجد جلسات سابقة',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ),
                        ),

                      // Past Sessions List
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: calls.length,
                        separatorBuilder: (context, index) => SizedBox(height: 12.h),
                        itemBuilder: (context, index) {
                          final call = calls[index];
                          return _buildSessionLogCard(
                            context: context,
                            call: call,
                          );
                        },
                      ),
                      
                      // Load more indicator
                      if (state is CallsSuccess && state.hasMore)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: Center(
                            child: ElevatedButton(
                              onPressed: () => context.read<CallsCubit>().loadMore(),
                              child: Text('عرض المزيد'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primaryColor,
                                side: BorderSide(color: AppColors.primaryColor),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSessionLogCard({
    required BuildContext context,
    required CallModel call,
  }) {
    String formattedDate = '';
    if (call.startedAt != null) {
      try {
        final date = DateTime.parse(call.startedAt!);
        formattedDate = intl.DateFormat('EEEE d MMMM', 'ar').format(date);
      } catch (e) {
        formattedDate = call.startedAt!;
      }
    } else {
      try {
        final date = DateTime.parse(call.createdAt!);
        formattedDate = intl.DateFormat('EEEE d MMMM', 'ar').format(date);
      } catch (_) {
        formattedDate = call.createdAt ?? '';
      }
    }

    final String subtitle = '$formattedDate • ${call.durationMinutes ?? 0} دقيقة';
    
    // Status localization
    String ArabicStatus = 'مكتملة';
    if (call.status == 'initiated') ArabicStatus = 'قيد الانتظار';
    if (call.status == 'ongoing') ArabicStatus = 'جارية';
    if (call.status == 'ended') ArabicStatus = 'مكتملة';
    if (call.status == 'cancelled') ArabicStatus = 'ملغاة';

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
            spreadRadius: 2,
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Icon(
                  Icons.videocam_rounded,
                  color: AppColors.primaryColor,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      call.teacherName ?? 'معلم ورتل',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1F2937),
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: AppColors.primaryColor.withOpacity(0.15)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified_rounded, color: AppColors.primaryColor, size: 12.sp),
                    SizedBox(width: 4.w),
                    Text(
                      ArabicStatus,
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (call.recordingUrl != null) ...[
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          RoutesName.videoPlayerScreen,
                          arguments: {
                            'videoUrl': call.recordingUrl!,
                            'title': 'جلسة مع ${call.teacherName}',
                          },
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_circle_fill_rounded, size: 18.sp),
                          SizedBox(width: 4.w),
                          Text(
                            'تشغيل',
                            style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                // Download Button
                Expanded(
                  flex: 2,
                  child: _buildActionButton(
                    icon: Icons.cloud_download_rounded,
                    label: 'تحميل',
                    onTap: () => _downloadRecording(call.recordingUrl),
                  ),
                ),
                if (call.isRated == true) ...[
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: Colors.amber.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_rounded, color: Colors.amber, size: 16.sp),
                        SizedBox(width: 4.w),
                        Text(
                          '${call.ratingStars}',
                          style: TextStyle(
                            color: Colors.amber[800],
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey[100]!),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primaryColor, size: 16.sp),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                color: AppColors.primaryColor,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  }

