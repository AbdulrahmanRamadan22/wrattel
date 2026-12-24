import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gal/gal.dart';
import 'package:intl/intl.dart' as intl;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../core/routing/routes_name.dart';
import '../../../core/theme/app_colors.dart';
import '../../reports/ui/call_report_screen.dart';
import '../data/models/unified_session.dart';
import '../logic/calls_cubit.dart';
import '../logic/calls_state.dart';

class MySessionsScreen extends StatefulWidget {
  const MySessionsScreen({super.key});

  @override
  State<MySessionsScreen> createState() => _MySessionsScreenState();
}

class _MySessionsScreenState extends State<MySessionsScreen>
    with SingleTickerProviderStateMixin {
  static final intl.DateFormat _arabicDateFormat =
      intl.DateFormat('EEEE d MMMM', 'ar');

  late final TabController _tabController;
  final Set<String> _downloadingIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(_handleTabChanged);
  }

  void _handleTabChanged() {
    if (!_tabController.indexIsChanging && mounted) {
      context.read<CallsCubit>().setActiveTab(_tabController.index);
      setState(() {});
    }
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_handleTabChanged)
      ..dispose();
    super.dispose();
  }

  Future<void> _downloadRecording(String? url, String sessionId) async {
    if (url == null || url.isEmpty) return;

    if (_downloadingIds.contains(sessionId)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'جارٍ التنزيل، يرجى الانتظار...',
            style: TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      );
      return;
    }

    setState(() => _downloadingIds.add(sessionId));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'جاري فحص الملف والبدء بالتحميل...',
          style: TextStyle(fontFamily: 'Cairo'),
        ),
      ),
    );

    try {
      final dio = Dio();

      String extension = p.extension(Uri.parse(url).path).toLowerCase();
      String? contentType;

      if (extension == '.m3u8') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'جلسات البث المباشر (HLS) متوفرة للمشاهدة فقط ولا يمكن تحميلها للاستوديو حالياً',
                style: TextStyle(fontFamily: 'Cairo'),
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      try {
        final headRes = await dio.head(url);
        contentType = headRes.headers.value('content-type');
      } catch (e) {
        debugPrint('Head request failed: $e');
      }

      final bool isVideo = contentType?.contains('video') == true ||
          ['.mp4', '.mov', '.avi', '.mkv'].contains(extension);

      if (extension.isEmpty) {
        if (contentType?.contains('video') == true) {
          extension = '.mp4';
        } else if (contentType?.contains('audio/mpeg') == true) {
          extension = '.mp3';
        } else if (contentType?.contains('audio') == true) {
          extension = '.m4a';
        } else {
          extension = '.mp4';
        }
      }

      final tempDir = await getTemporaryDirectory();
      final String fileName = 'Wrattel_Session_$sessionId$extension';
      final String tempPath = p.join(tempDir.path, fileName);

      await dio.download(url, tempPath);

      final downloadedFile = File(tempPath);
      if (!await downloadedFile.exists() || await downloadedFile.length() == 0) {
        throw Exception('File download failed or empty');
      }

      if (isVideo) {
        bool hasPermission = await Gal.hasAccess();
        if (!hasPermission) hasPermission = await Gal.requestAccess();

        if (hasPermission) {
          await Gal.putVideo(tempPath);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'تم حفظ الفيديو في الاستوديو بنجاح',
                  style: TextStyle(fontFamily: 'Cairo'),
                ),
                backgroundColor: AppColors.primaryColor,
              ),
            );
          }
        } else {
          throw Exception('Permission denied for Gallery');
        }
      } else {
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
                content: Text(
                  'تم حفظ الملف الصوتي في المجلد: ${p.basename(downloadDir.path)}',
                  style: const TextStyle(fontFamily: 'Cairo'),
                ),
                backgroundColor: AppColors.primaryColor,
              ),
            );
          }
        }
      }

      if (await downloadedFile.exists()) {
        await downloadedFile.delete();
      }
    } catch (e) {
      debugPrint('Download error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'حدث خطأ: ${e.toString().contains('Permission') ? 'يرجى منح صلاحيات التخزين' : 'تعذر تحميل الملف'}',
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _downloadingIds.remove(sessionId));
    }
  }

  SessionType _placeholderTypeForTab(int tabIndex, int index) {
    if (tabIndex == 1) return SessionType.booked;
    if (tabIndex == 2) return SessionType.private;
    return index.isEven ? SessionType.private : SessionType.booked;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CallsCubit, CallsState>(
      listenWhen: (previous, current) =>
          current is CallsSuccess &&
          current.loadMoreError != null &&
          (previous is! CallsSuccess ||
              previous.loadMoreErrorId != current.loadMoreErrorId),
      listener: (context, state) {
        if (state is CallsSuccess && state.loadMoreError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.loadMoreError!,
                style: const TextStyle(fontFamily: 'Cairo'),
              ),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      },
      builder: (context, state) {
        final int activeTab = _tabController.index;
        final cubit = context.read<CallsCubit>();
        final SessionsTabSnapshot snapshot = state is CallsSuccess
            ? state.snapshotForTab(activeTab)
            : cubit.snapshotForTab(activeTab);

        final bool isLoading = (state is CallsInitial ||
                (state is CallsLoading && state.tabIndex == activeTab)) &&
            snapshot.sessions.isEmpty;

        final List<UnifiedSession> tabSessions = snapshot.sessions;
        final int totalSessions = snapshot.totalSessions;
        final double avgRating = snapshot.averageRating;

        final bool showLoadMoreButton =
            snapshot.hasMore && !snapshot.isLoadingMore && !isLoading;
        final bool showLoadMoreShimmer = snapshot.isLoadingMore;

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
                labelStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13.sp,
                  fontFamily: 'Cairo',
                ),
                onTap: (index) {
                  cubit.setActiveTab(index);
                  setState(() {});
                },
                tabs: const [
                  Tab(text: 'الكل'),
                  Tab(text: 'حجوزات'),
                  Tab(text: 'مكالمة'),
                ],
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    cubit.getCalls(isRefresh: true, tabIndex: activeTab),
                color: AppColors.primaryColor,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 12.h),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Stats Header Section
                            Skeletonizer(
                              enabled: isLoading,
                              child: Row(
                                children: [
                                  _buildStatCard(
                                    title: 'إنجازك الكلي',
                                    value: '$totalSessions جلسة',
                                    isPrimary: true,
                                  ),
                                  SizedBox(width: 12.w),
                                  _buildStatCard(
                                    title: 'التقييم العام',
                                    value: avgRating > 0
                                        ? avgRating.toStringAsFixed(1)
                                        : '–',
                                    icon: Icons.star_rounded,
                                    iconColor: Colors.amber,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 24.h),
                            Text(
                              'سجل الجلسات',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Body Sliver: Loading / Error / Empty / Sessions List
                    if (isLoading)
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        sliver: SliverList.separated(
                          itemCount: 4,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            return Skeletonizer(
                              enabled: true,
                              child: _buildSessionLogCard(
                                context: context,
                                session: UnifiedSession(
                                  id: 'skeleton_$index',
                                  title: 'جلسة تلاوة قرآنية',
                                  teacherName: 'اسم المعلم يظهر هنا',
                                  date: '2026-01-01 10:00:00',
                                  duration: 30,
                                  type: _placeholderTypeForTab(activeTab, index),
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    else if (state is CallsError && tabSessions.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 24.w,
                              vertical: 40.h,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.wifi_off_rounded,
                                  size: 56.sp,
                                  color: Colors.grey[400],
                                ),
                                SizedBox(height: 12.h),
                                Text(
                                  state.errorModel.getErrorMessage(),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondaryColor,
                                    fontSize: 14.sp,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                                SizedBox(height: 16.h),
                                OutlinedButton.icon(
                                  onPressed: () => cubit.getCalls(
                                    isRefresh: true,
                                    tabIndex: activeTab,
                                  ),
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text(
                                    'إعادة المحاولة',
                                    style: TextStyle(fontFamily: 'Cairo'),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primaryColor,
                                    side: BorderSide(
                                      color: AppColors.primaryColor,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else if (tabSessions.isEmpty && !showLoadMoreShimmer)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 60.h),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.history_rounded,
                                  size: 64.sp,
                                  color: Colors.grey[300],
                                ),
                                SizedBox(height: 16.h),
                                Text(
                                  'لا يوجد جلسات في هذا التصنيف',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        sliver: SliverList.separated(
                          itemCount: tabSessions.length +
                              (showLoadMoreShimmer ? 2 : 0),
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            if (index >= tabSessions.length) {
                              return Skeletonizer(
                                enabled: true,
                                child: _buildSessionLogCard(
                                  context: context,
                                  session: UnifiedSession(
                                    id: 'shimmer_$index',
                                    title: 'جلسة تلاوة قرآنية',
                                    teacherName: 'اسم المعلم يظهر هنا',
                                    date: '2026-01-01 10:00:00',
                                    duration: 30,
                                    type: _placeholderTypeForTab(
                                      activeTab,
                                      index,
                                    ),
                                  ),
                                ),
                              );
                            }
                            return _buildSessionLogCard(
                              context: context,
                              session: tabSessions[index],
                            );
                          },
                        ),
                      ),

                    // Load More Button
                    if (showLoadMoreButton)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 20.h),
                          child: Center(
                            child: OutlinedButton(
                              onPressed: () =>
                                  cubit.loadMore(tabIndex: activeTab),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: AppColors.primaryColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 32.w,
                                  vertical: 10.h,
                                ),
                              ),
                              child: Text(
                                'عرض المزيد',
                                style: TextStyle(
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    SliverToBoxAdapter(child: SizedBox(height: 24.h)),
                  ],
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
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.black87,
                ),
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

  Widget _buildStatCard({
    required String title,
    required String value,
    bool isPrimary = false,
    IconData? icon,
    Color? iconColor,
  }) {
    return Expanded(
      child: Container(
        height: 95.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: (isPrimary ? AppColors.primaryColor : Colors.grey)
                  .withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
          border: isPrimary
              ? null
              : Border.all(color: Colors.grey.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                color: isPrimary
                    ? Colors.white.withValues(alpha: 0.8)
                    : AppColors.textSecondaryColor,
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

  Widget _buildSessionLogCard({
    required BuildContext context,
    required UnifiedSession session,
  }) {
    String formattedDate = '';
    final DateTime? parsedDate = session.parsedDate ??
        (session.date != null ? DateTime.tryParse(session.date!.trim()) : null);
    if (parsedDate != null) {
      formattedDate = _arabicDateFormat.format(parsedDate);
    } else if (session.date != null && session.date!.trim().isNotEmpty) {
      formattedDate = session.date!.trim();
    }

    final String durationLabel =
        '${session.duration?.toStringAsFixed(0) ?? 0} دقيقة';
    final String subtitleText = formattedDate.isNotEmpty
        ? '$formattedDate • $durationLabel'
        : durationLabel;

    final (String typeLabel, Color typeColor) = switch (session.type) {
      SessionType.private => ('مكالمة', Colors.blue),
      SessionType.booked => ('موعد محجوز', AppColors.primaryColor),
      SessionType.maqra => ('مقرأة', Colors.orange),
    };

    final bool hasTeacherPhoto =
        session.teacherPhoto != null && session.teacherPhoto!.isNotEmpty;
    final bool hasRecording =
        session.recordingUrl != null && session.recordingUrl!.isNotEmpty;
    final bool hasValidRating = session.isRated && (session.rating ?? 0) > 0;

    return RepaintBoundary(
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(color: Colors.grey.withValues(alpha: 0.06)),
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
                  child: hasTeacherPhoto
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: CachedNetworkImage(
                            imageUrl: session.teacherPhoto!,
                            fit: BoxFit.cover,
                            memCacheWidth: 150,
                            memCacheHeight: 150,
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
                      : Icon(
                          Icons.videocam_rounded,
                          color: typeColor,
                          size: 24.sp,
                        ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.teacherName ?? session.title,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1F2937),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        subtitleText,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.textSecondaryColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                // Type Badge & Rating Badge
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: typeColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        typeLabel,
                        style: TextStyle(
                          color: typeColor,
                          fontSize: 9.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (hasValidRating) ...[
                      SizedBox(height: 6.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              color: Colors.amber,
                              size: 13.sp,
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              '${session.rating}',
                              style: TextStyle(
                                color: Colors.amber[800],
                                fontSize: 10.sp,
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
            ),
            if (hasRecording) ...[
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
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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
                        onTap: _downloadingIds.contains(session.id)
                            ? null
                            : () => _downloadRecording(
                                  session.recordingUrl,
                                  session.id,
                                ),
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
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColors.primaryColor,
                                    ),
                                  ),
                                )
                              else ...[
                                Icon(
                                  Icons.cloud_download_rounded,
                                  color: AppColors.primaryColor,
                                  size: 16.sp,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  'تحميل',
                                  style: TextStyle(
                                    color: AppColors.primaryColor,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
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
      ),
    );
  }
}
