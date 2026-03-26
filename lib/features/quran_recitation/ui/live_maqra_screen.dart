import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/features/quran_recitation/logic/quran_recitation_cubit.dart';
import 'package:wrattel/features/quran_recitation/logic/quran_recitation_state.dart';
import 'package:wrattel/features/home/data/models/available_sessions_response.dart';
import 'package:wrattel/features/quran_recitation/ui/widgets/recitation_shimmer.dart';
import '../../../core/routing/routes_name.dart';
import '../../../core/theme/app_colors.dart';

class QuranRecitationScreen extends StatefulWidget {
  const QuranRecitationScreen({super.key});

  @override
  State<QuranRecitationScreen> createState() => _QuranRecitationScreenState();
}

class _QuranRecitationScreenState extends State<QuranRecitationScreen>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  bool get wantKeepAlive => true;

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

  @override
  Widget build(BuildContext context) {
    super.build(context); // required by AutomaticKeepAliveClientMixin
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المقرأة الجماعية',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D5C4D),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'حلقات ذكر وتلاوة جماعية أونلاين، انضم لطلاب العلم من كل مكان.',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.textSecondaryColor,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          // Custom Tab Bar
          Container(
            margin: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 0),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey[200]!, width: 1),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              indicatorColor: AppColors.primaryColor,
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: AppColors.primaryColor,
              unselectedLabelColor: AppColors.textSecondaryColor,
              labelStyle: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
                fontFamily: 'Cairo',
              ),
              unselectedLabelStyle: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14.sp,
                fontFamily: 'Cairo',
              ),
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'الجارية الآن'),
                Tab(text: 'القادمة'),
                Tab(text: 'المسجلة'),
              ],
            ),
          ),

          // Tab Views
          Expanded(
            child: BlocBuilder<QuranRecitationCubit, QuranRecitationState>(
              buildWhen: (previous, current) =>
                  current is GetSessionsLoading ||
                  current is GetSessionsSuccess ||
                  current is GetSessionsFailure ||
                  current is QuranRecitationInitial,
              builder: (context, state) {
                if (state is GetSessionsLoading || (state is QuranRecitationInitial && !context.read<QuranRecitationCubit>().isLoaded)) {
                  return const RecitationShimmer();
                } else if (state is GetSessionsFailure) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.error.message ?? 'حدث خطأ ما'),
                        SizedBox(height: 16.h),
                        ElevatedButton(
                          onPressed: () => context.read<QuranRecitationCubit>().getSessions(isRefresh: true),
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  );
                }

                final sessions = (state is GetSessionsSuccess) 
                    ? state.sessions 
                    : context.read<QuranRecitationCubit>().sessions;
                
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOngoingTab(context, sessions),
                    _buildUpcomingTab(context, sessions),
                    _buildRecordedTab(context),
                  ],
                );
              },
            ),
          ),
        ],
      );
  }

  Widget _buildOngoingTab(BuildContext context, List<SessionModel> sessions) {
    final ongoing = sessions.where((s) => s.status == 'ongoing' || s.status == 'live').toList();
    
    if (ongoing.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<QuranRecitationCubit>().getSessions(isRefresh: true),
        color: AppColors.primaryColor,
        child: _buildEmptyState(
          icon: Icons.mic_off_rounded,
          title: 'لا يوجد حلقات جارية الآن',
          subtitle: 'سيتم إشعارك فور بدء أي حلقة جديدة.',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<QuranRecitationCubit>().getSessions(isRefresh: true),
      color: AppColors.primaryColor,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 100.h),
        itemCount: ongoing.length,
        itemBuilder: (context, index) {
          final session = ongoing[index];
          return Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: _buildMaqraCard(
              context: context,
              session: session,
              icon: Icons.headset_mic_rounded,
              iconBg: AppColors.lightMint,
              iconColor: AppColors.primaryColor,
            ),
          );
        },
      ),
    );
  }

  Widget _buildUpcomingTab(BuildContext context, List<SessionModel> sessions) {
    final upcoming = sessions.where((s) => s.status == 'upcoming' || s.status == 'scheduled').toList();
    
    if (upcoming.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<QuranRecitationCubit>().getSessions(isRefresh: true),
        color: AppColors.primaryColor,
        child: _buildEmptyState(
          icon: Icons.event_note_rounded,
          title: 'لا توجد حلقات قادمة حالياً',
          subtitle: 'ترقب الحلقات القادمة من معلميك المفضلين.',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<QuranRecitationCubit>().getSessions(isRefresh: true),
      color: AppColors.primaryColor,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 100.h),
        itemCount: upcoming.length,
        itemBuilder: (context, index) {
          final session = upcoming[index];
          return Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: _buildMaqraCard(
              context: context,
              session: session,
              icon: Icons.auto_stories_rounded,
              iconBg: AppColors.lightBlue,
              iconColor: Colors.blue,
              buttonText: 'تذكير',
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecordedTab(BuildContext context) {
    return BlocBuilder<QuranRecitationCubit, QuranRecitationState>(
      buildWhen: (previous, current) =>
          current is GetSessionHistoryLoading ||
          current is GetSessionHistorySuccess ||
          current is GetSessionHistoryFailure,
      builder: (context, state) {
        final cubit = context.read<QuranRecitationCubit>();
        if (state is GetSessionHistoryLoading || (cubit.sessionHistory.isEmpty && !cubit.isHistoryLoaded)) {
          if (!cubit.isHistoryLoaded) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              cubit.getSessionHistory();
            });
          }
          return const RecitationShimmer();
        } else if (state is GetSessionHistoryFailure && cubit.sessionHistory.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(state.error.message ?? 'حدث خطأ ما'),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () => cubit.getSessionHistory(isRefresh: true),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        }

        final history = cubit.sessionHistory;
        
        if (history.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => cubit.getSessionHistory(isRefresh: true),
            color: AppColors.primaryColor,
            child: _buildEmptyState(
              icon: Icons.video_library_rounded,
              title: 'لا توجد حلقات مسجلة',
              subtitle: 'ستظهر هنا تسجيلات الحلقات السابقة.',
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => cubit.getSessionHistory(isRefresh: true),
          color: AppColors.primaryColor,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 100.h),
            itemCount: history.length,
            itemBuilder: (context, index) {
              final model = history[index];
              final hasRecording = model.recordingUrl != null && model.recordingUrl!.isNotEmpty;
              return Padding(
                padding: EdgeInsets.only(bottom: 16.h),
                child: _buildMaqraCard(
                  context: context,
                  title: model.title ?? 'تلاوة',
                  teacher: model.teacherName,
                  participants: model.myAttendance?.durationMinutes != null 
                      ? 'حضرت ${model.myAttendance!.durationMinutes!.toStringAsFixed(1)} دقيقة'
                      : null,
                  startDate: model.startAt?.formatToDate,
                  startTime: model.startAt?.formatToTime,
                  endTime: model.endAt?.formatToTime,
                  icon: Icons.videocam_rounded,
                  iconBg: AppColors.lightPink,
                  iconColor: Colors.redAccent,
                  buttonText: hasRecording ? 'مشاهدة' : 'لا يوجد تسجيل',
                  onButtonTap: hasRecording ? () {
                    Navigator.pushNamed(
                      context,
                      RoutesName.videoPlayerScreen,
                      arguments: {
                        'videoUrl': model.recordingUrl!,
                        'title': model.title ?? 'تلاوة',
                      },
                    );
                  } : null,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildMaqraCard({
    required BuildContext context,
    SessionModel? session,
    String? title,
    String? teacher,
    String? participants,
    String? startDate,
    String? startTime,
    String? endTime,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    String buttonText = 'دخول',
    VoidCallback? onButtonTap,
  }) {
    final displayStartDate = session?.startAt?.formatToDate ?? startDate ?? '';
    final displayStartTime = session?.startAt?.formatToTime ?? startTime ?? '';
    final displayEndTime = session?.endAt?.formatToTime ?? endTime ?? '';

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: 2,
          ),
        ],
        border: Border.all(color: Colors.grey.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Icon
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Icon(icon, color: iconColor, size: 24.sp),
              ),

              SizedBox(width: 12.w),

              // Title & Teacher
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session?.title ?? title ?? '',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                      textAlign: TextAlign.start,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      session?.teacherName ?? teacher ?? '',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.textSecondaryColor,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ],
                ),
              ),

              Spacer(),

              // Action Button
              ElevatedButton(
                onPressed: onButtonTap ?? () {
                  if (session?.id != null) {
                    context.read<QuranRecitationCubit>().joinSession(session!.id!);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: onButtonTap == null && session == null
                      ? Colors.grey[300]
                      : AppColors.primaryColor,
                  foregroundColor: onButtonTap == null && session == null
                      ? Colors.grey[600]
                      : Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  minimumSize: Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  buttonText,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),
          Divider(color: Colors.grey[100]),
          SizedBox(height: 12.h),

          // Bottom Info Row: two columns
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Participants / duration
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.group_outlined, color: Colors.grey, size: 16.sp),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        session != null 
                            ? '${session.participantsCount ?? 0} مشارك'
                            : participants ?? '0 مشارك',
                        style: TextStyle(color: Colors.grey, fontSize: 11.sp),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              // Right: Date + Time stacked vertically
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (displayStartDate.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_today_rounded, color: AppColors.primaryColor, size: 12.sp),
                        SizedBox(width: 3.w),
                        Text(
                          displayStartDate,
                          style: TextStyle(
                            color: AppColors.primaryColor,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  if (displayStartDate.isNotEmpty && displayStartTime.isNotEmpty)
                    SizedBox(height: 4.h),
                  if (displayStartTime.isNotEmpty)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        displayEndTime.isNotEmpty
                            ? '$displayStartTime - $displayEndTime'
                            : displayStartTime,
                        style: TextStyle(
                          color: Colors.orange[800],
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: 0.6.sh,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 64.sp,
                  color: AppColors.primaryColor.withValues(alpha: 0.2),
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryColor,
                ),
              ),
              SizedBox(height: 8.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.textSecondaryColor,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
