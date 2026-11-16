import 'dart:io';
import 'package:dio/dio.dart';
import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/theme/app_colors.dart';
import '../../../core/routing/routes_name.dart';
import '../../reports/ui/call_report_screen.dart';
import '../logic/calls_cubit.dart';
import '../logic/calls_state.dart';
import '../data/models/unified_session.dart';

class MySessionsScreen extends StatefulWidget {
  const MySessionsScreen({super.key});

  @override
  State<MySessionsScreen> createState() => _MySessionsScreenState();
}

class _MySessionsScreenState extends State<MySessionsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  final Set<String> _downloadingIds = {};

  Future<void> _downloadRecording(String? url, String sessionId) async {
    if (url == null || url.isEmpty) return;

    if (_downloadingIds.contains(sessionId)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('جارٍ التنزيل، يرجى الانتظار...', style: TextStyle(fontFamily: 'Cairo'))),
      );
      return;
    }

    setState(() => _downloadingIds.add(sessionId));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('جاري فحص الملف والبدء بالتحميل...', style: TextStyle(fontFamily: 'Cairo'))),
    );

    try {
      final dio = Dio();
      
      // 1. Detect Content-Type and Extension
      String extension = p.extension(Uri.parse(url).path).toLowerCase();
      String? contentType;
      
      // Handle HLS (.m3u8) specifically
      if (extension == '.m3u8') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('جلسات البث المباشر (HLS) متوفرة للمشاهدة فقط ولا يمكن تحميلها للاستوديو حالياً', 
                      style: TextStyle(fontFamily: 'Cairo')),
              backgroundColor: Colors.orange,
            ),
          );
        }
        setState(() => _downloadingIds.remove(sessionId));
        return;
      }

      try {
        final headRes = await dio.head(url);
        contentType = headRes.headers.value('content-type');
      } catch (e) {
        debugPrint('Head request failed: $e');
      }

      bool isVideo = contentType?.contains('video') == true || 
                     ['.mp4', '.mov', '.avi', '.mkv'].contains(extension);
      
      if (extension.isEmpty) {
        if (contentType?.contains('video') == true) extension = '.mp4';
        else if (contentType?.contains('audio/mpeg') == true) extension = '.mp3';
        else if (contentType?.contains('audio') == true) extension = '.m4a';
        else extension = '.mp4'; // Default to mp4
      }
      
      // 2. Download to temporary path
      final tempDir = await getTemporaryDirectory();
      final String fileName = 'Wrattel_Session_$sessionId$extension';
      final String tempPath = p.join(tempDir.path, fileName);

      await dio.download(url, tempPath);

      final downloadedFile = File(tempPath);
      if (!await downloadedFile.exists() || await downloadedFile.length() == 0) {
        throw Exception('File download failed or empty');
      }

      // 3. Save based on type
      if (isVideo) {
        // Videos go to Gallery/Studio
        bool hasPermission = await Gal.hasAccess();
        if (!hasPermission) hasPermission = await Gal.requestAccess();
        
        if (hasPermission) {
          await Gal.putVideo(tempPath);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('تم حفظ الفيديو في الاستوديو بنجاح', style: TextStyle(fontFamily: 'Cairo')),
                backgroundColor: AppColors.primaryColor,
              ),
            );
          }
        } else {
          throw Exception('Permission denied for Gallery');
        }
      } else {
        // Audio/Others go to Downloads / storage for better compatibility
        Directory? downloadDir;
        if (Platform.isAndroid) {
          downloadDir = await getExternalStorageDirectory();
        } else {
          downloadDir = await getApplicationDocumentsDirectory();
        }

        if (downloadDir != null) {
          final String finalPath = p.join(downloadDir.path, fileName);
          await downloadedFile.copy(finalPath);
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تم حفظ الملف الصوتي في المجلد: ${p.basename(downloadDir.path)}', 
                        style: const TextStyle(fontFamily: 'Cairo')),
                backgroundColor: AppColors.primaryColor,
              ),
            );
          }
        }
      }

      // Clean up temp
      if (await downloadedFile.exists()) {
        await downloadedFile.delete();
      }
    } catch (e) {
      debugPrint('Download error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: ${e.toString().contains('Permission') ? 'يرجى منح صلاحيات التخزين' : 'تعذر تحميل الملف'}', 
                  style: const TextStyle(fontFamily: 'Cairo')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _downloadingIds.remove(sessionId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CallsCubit, CallsState>(
      builder: (context, state) {
        final bool isLoading = state is CallsLoading;
        List<UnifiedSession> sessions = [];
        
        if (state is CallsSuccess) {
          sessions = state.calls;
        } else if (isLoading) {
          sessions = List.generate(
            5,
            (index) => UnifiedSession(
              id: 'skeleton_$index',
              title: 'اسم الجلسة يظهر هنا',
              teacherName: 'اسم المعلم يظهر هنا',
              date: DateTime.now().toString(),
              type: SessionType.private,
            ),
          );
        }

        final int totalSessions = sessions.length;
        final ratedSessions = sessions.where((s) => s.isRated == true).toList();
        final double avgRating = ratedSessions.isEmpty
            ? 0.0
            : ratedSessions.map((s) => (s.rating ?? 0).toDouble()).reduce((a, b) => a + b) / ratedSessions.length;

        final bool isStandalone = ModalRoute.of(context)?.canPop ?? false;

        final Widget content = Column(
          children: [
            // Tab Bar Area
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              color: Colors.white,
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  color: AppColors.primaryColor,
                ),
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textSecondaryColor,
                labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp, fontFamily: 'Cairo'),
                onTap: (index) => setState(() {}),
                tabs: const [
                  Tab(text: 'الكل'),
                  Tab(text: 'حجوزات'),
                  Tab(text: 'خاص'),
                ],
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: () => context.read<CallsCubit>().getCalls(isRefresh: true),
                color: AppColors.primaryColor,
                child: Skeletonizer(
                  enabled: isLoading,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Stats Header Section
                        Row(
                          children: [
                            _buildStatCard(
                              title: 'إنجازك الكلي',
                              value: '$totalSessions جلسة',
                              isPrimary: true,
                            ),
                            SizedBox(width: 12.w),
                            _buildStatCard(
                              title: 'التقييم العام',
                              value: avgRating > 0 ? avgRating.toStringAsFixed(1) : '–',
                              icon: Icons.star_rounded,
                              iconColor: Colors.amber,
                            ),
                          ],
                        ),
                        SizedBox(height: 24.h),

                        Text(
                          'سجل الجلسات',
                          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppColors.textPrimaryColor),
                        ),
                        SizedBox(height: 12.h),

                        // Filtered List
                        _buildSessionsList(sessions, state is CallsSuccess ? state.isLoadingMore : false),
                        
                        // Load more
                        if (state is CallsSuccess && state.hasMore && !state.isLoadingMore)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 24.h),
                            child: Center(
                              child: OutlinedButton(
                                onPressed: () => context.read<CallsCubit>().loadMore(),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: AppColors.primaryColor),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                                  padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 10.h),
                                ),
                                child: Text('عرض المزيد', style: TextStyle(color: AppColors.primaryColor, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );

        if (isStandalone) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87),
                onPressed: () => Navigator.of(context).pop(),
              ),
              centerTitle: true,
              title: Text(
                'سجل الجلسات',
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
            body: SafeArea(child: content),
          );
        }

        return Material(
          color: const Color(0xFFF8FAFC),
          child: content,
        );
      },
    );
  }

  Widget _buildSessionsList(List<UnifiedSession> sessions, bool isLoadingMore) {
    // Filter sessions based on tab index
    final List<UnifiedSession> filtered;
    if (_tabController.index == 0) {
      filtered = sessions;
    } else if (_tabController.index == 1) {
      filtered = sessions.where((s) => s.type == SessionType.booked).toList();
    } else {
      filtered = sessions.where((s) => s.type == SessionType.private).toList();
    }

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 60.h),
          child: Column(
            children: [
              Icon(Icons.history_rounded, size: 64.sp, color: Colors.grey[300]),
              SizedBox(height: 16.h),
              Text('لا يوجد جلسات في هذا التصنيف', style: TextStyle(color: Colors.grey, fontSize: 14.sp)),
            ],
          ),
        ),
      );
    }

    int itemCount = filtered.length;
    if (isLoadingMore) {
      itemCount += 2; // Add 2 shimmer items
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (context, index) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        if (index >= filtered.length) {
          // Shimmer item
          return Skeletonizer(
            enabled: true,
            child: _buildSessionLogCard(
              context: context,
              session: UnifiedSession(
                id: 'shimmer_$index',
                title: 'شحن رصيدك',
                teacherName: 'اسم المعلم يظهر هنا',
                date: DateTime.now().toString(),
                duration: 30,
                recordingUrl: 'shimmer',
                type: SessionType.private,
              ),
            ),
          );
        }
        return _buildSessionLogCard(context: context, session: filtered[index]);
      },
    );
  }

  Widget _buildStatCard({required String title, required String value, bool isPrimary = false, IconData? icon, Color? iconColor}) {
    return Expanded(
      child: Container(
        height: 95.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: (isPrimary ? AppColors.primaryColor : Colors.grey).withValues(alpha: 0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
          border: isPrimary ? null : Border.all(color: Colors.grey.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                color: isPrimary ? Colors.white.withValues(alpha: 0.8) : AppColors.textSecondaryColor,
                fontSize: 11.sp,
                fontFamily: 'Cairo',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 4.h),
            Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      color: isPrimary ? Colors.white : AppColors.primaryColor,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (icon != null) ...[
                  SizedBox(width: 4.w),
                  Icon(icon, color: iconColor, size: 24.sp),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionLogCard({required BuildContext context, required UnifiedSession session}) {
    String formattedDate = '';
    if (session.date != null) {
      try {
        final date = DateTime.parse(session.date!);
        formattedDate = intl.DateFormat('EEEE d MMMM', 'ar').format(date);
      } catch (_) {
        formattedDate = session.date!;
      }
    }

    String typeLabel = '';
    Color typeColor = Colors.grey;
    switch (session.type) {
      case SessionType.private:
        typeLabel = 'خاصة';
        typeColor = Colors.blue;
        break;
      case SessionType.booked:
        typeLabel = 'موعد محجوز';
        typeColor = AppColors.primaryColor;
        break;
      case SessionType.maqra:
        typeLabel = 'مقراة';
        typeColor = Colors.orange;
        break;
    }

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(color: Colors.grey.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, 10)),
        ],
        border: Border.all(color: Colors.grey.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar or Icon
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: session.teacherPhoto != null 
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: CachedNetworkImage(
                        imageUrl: session.teacherPhoto!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: typeColor.withValues(alpha: 0.1),
                        ),
                        errorWidget: (context, url, error) => Icon(
                          Icons.person_rounded,
                          color: typeColor,
                          size: 24.sp,
                        ),
                      ),
                    )
                  : Icon(Icons.videocam_rounded, color: typeColor, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.teacherName ?? session.title,
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1F2937)),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '$formattedDate • ${session.duration?.toStringAsFixed(0) ?? 0} دقيقة',
                      style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondaryColor),
                    ),
                  ],
                ),
              ),
              // Type Badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  typeLabel,
                  style: TextStyle(color: typeColor, fontSize: 9.sp, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          if (session.recordingUrl != null) ...[
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        RoutesName.videoPlayerScreen,
                        arguments: {
                          'videoUrl': session.recordingUrl!,
                          'title': session.title,
                        },
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.play_circle_fill_rounded, size: 18.sp),
                        SizedBox(width: 4.w),
                        Text('تشغيل', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  flex: 2,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _downloadingIds.contains(session.id) ? null : () => _downloadRecording(session.recordingUrl, session.id),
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
                          if (_downloadingIds.contains(session.id))
                            SizedBox(
                              width: 16.sp,
                              height: 16.sp,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
                              ),
                            )
                          else ...[
                            Icon(Icons.cloud_download_rounded, color: AppColors.primaryColor, size: 16.sp),
                            SizedBox(width: 4.w),
                            Text('تحميل', style: TextStyle(color: AppColors.primaryColor, fontSize: 11.sp, fontWeight: FontWeight.w600)),
                          ]
                        ],
                      ),
                    ),
                  ),
                  ),
                ),
                if (session.isRated) ...[
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.star_rounded, color: Colors.amber, size: 14.sp),
                        SizedBox(width: 2.w),
                        Text('${session.rating}', style: TextStyle(color: Colors.amber[800], fontSize: 11.sp, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (session.isReported && session.rawId != null) ...[
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              height: 40.h,
              child: ElevatedButton.icon(
                onPressed: () {
                  final reportType = session.type == SessionType.booked
                      ? ReportType.booking
                      : ReportType.call;
                  Navigator.pushNamed(
                    context,
                    RoutesName.callReportScreen,
                    arguments: {
                      'id': session.rawId!,
                      'type': reportType,
                      'teacherName': session.teacherName,
                      'teacherPhoto': session.teacherPhoto,
                      'sessionDate': session.date,
                    },
                  );
                },
                icon: Icon(
                  Icons.assignment_turned_in_rounded,
                  size: 16.sp,
                  color: Colors.white,
                ),
                label: Text(
                  session.type == SessionType.booked
                      ? 'عرض تقرير الحجز'
                      : 'عرض تقرير الجلسة',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D9488),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

