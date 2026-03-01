import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_dimensions.dart';
import 'package:wrattel/features/home/logic/home_state.dart';
import 'package:wrattel/features/home/ui/widgets/educational_tracks_list.dart';
import 'package:wrattel/features/home/ui/widgets/elite_teachers_list.dart';
import 'package:wrattel/features/home/ui/widgets/promo_banner_page_view.dart';
import 'package:wrattel/features/home/ui/widgets/section_header.dart';
import '../../../core/theme/app_colors.dart';
import 'widgets/live_maqra_card.dart';
import 'widgets/next_session_card.dart';
import 'widgets/page_indicator.dart';
import 'widgets/student_stats.dart';
import '../logic/home_cubit.dart';
import 'widgets/home_shimmer.dart';
import '../data/models/available_sessions_response.dart';
import '../../../core/di/dependancy_ingection.dart';
import '../../../core/routing/routes_name.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _bannerCount = 3;
  static const Duration _autoScrollInterval = Duration(seconds: 10);
  static const Duration _pageAnimationDuration = Duration(milliseconds: 400);

  late final PageController _promoPageController;
  Timer? _autoScrollTimer;
  int _currentPromoPage = 0;
  late final HomeCubit _homeCubit;

  @override
  void initState() {
    super.initState();
    _homeCubit = getIt<HomeCubit>()
      ..getAvailableSessions()
      ..getAds()
      ..getTracks();
    _promoPageController = PageController(
      viewportFraction: 1.0,
      initialPage: 300,
    );
    _startAutoScroll();
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _promoPageController.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(_autoScrollInterval, (_) {
      if (!_promoPageController.hasClients) return;
      // Animate to next page in the infinite scroll
      _promoPageController.nextPage(
        duration: _pageAnimationDuration,
        curve: Curves.easeInOut,
      );
    });
  }

  void _onPromoPageChanged(int index) =>
      setState(() => _currentPromoPage = index % _bannerCount);

  Future<void> _handleRefresh() async {
    await Future.wait([
      _homeCubit.getAvailableSessions(),
      _homeCubit.getAds(),
      _homeCubit.getTracks(),
    ]);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _homeCubit,
      child: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          color: AppColors.primaryColor,
          backgroundColor: Colors.white,
          child: BlocListener<HomeCubit, HomeState>(
            listener: (context, state) {
              if (state is JoinSessionLoading) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryColor,
                    ),
                  ),
                );
              } else if (state is JoinSessionSuccess) {
                Navigator.of(context).pop(); // Close loading dialog
                Navigator.pushNamed(
                  context,
                  RoutesName.voiceSessionScreen,
                  arguments: {
                    'joinResponse': state.response,
                    'sessionId': _homeCubit.lastJoinedSessionId ?? 0,
                    'teacherName': state.sessions.firstWhere((s) => s.id == _homeCubit.lastJoinedSessionId).teacherName,
                    'teacherAvatar': state.sessions.firstWhere((s) => s.id == _homeCubit.lastJoinedSessionId).teacherAvatar,
                  },
                );
              } else if (state is JoinSessionFailure) {
                Navigator.of(context).pop(); // Close loading dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.error.getErrorMessage())),
                );
              }
            },
            child: BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                // Show shimmer during initial loading or if any core data is still being fetched for the first time
                final bool isInitialLoad = state is HomeInitial || 
                                          state is GetAvailableSessionsLoading || 
                                          state is GetAdsLoading || 
                                          state is GetTracksLoading;
                                          
                if (isInitialLoad) {
                  return const HomeShimmer();
                }

                return switch (state) {
                  GetAvailableSessionsSuccess(sessions: final sessions) =>
                    _buildHomeScreenContent(sessions),
                  JoinSessionSuccess(sessions: final sessions) =>
                    _buildHomeScreenContent(sessions),
                  LeaveSessionLoading() => 
                    _buildHomeScreenContent(_homeCubit.sessions),
                  LeaveSessionSuccess(sessions: final sessions) =>
                    _buildHomeScreenContent(sessions),
                  GetAdsSuccess() || GetTracksSuccess() =>
                    _buildHomeScreenContent(_homeCubit.sessions),
                  _ => _buildHomeScreenContent(_homeCubit.sessions),
                };
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeScreenContent(List<SessionModel> sessions) {
    return CustomScrollView(
      key: const PageStorageKey<String>('home_scroll'),
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        // Top Section: Stats & Session (with 16 padding)
        SliverList.list(
          children: [
            const StudentStats(),

            const NextSessionCard(
              sheikhName: 'الشيخ منصور علي',
              sessionTime: '12:30 م',
            ),
          ],
        ),

        // Banner Section: Full width to permit professional "peek" carousel
        SliverToBoxAdapter(
          child: _homeCubit.ads.isNotEmpty
            ? PromoBannerPageView(
                controller: _promoPageController,
                onPageChanged: _onPromoPageChanged,
                ads: _homeCubit.ads,
              )
            : SizedBox(height: 120.h), // Placeholder if empty to avoid layout jump
        ),

        // Bottom Section: Indicators & Rest of page (with 16 padding)
        SliverPadding(
          padding: EdgeInsets.symmetric(vertical: AppDimensions.paddingS.h),
          sliver: SliverList.list(
            children: [
              Center(child: PageIndicator(currentPromoPage: _currentPromoPage)),
              if (sessions.isNotEmpty) ...[
                SizedBox(height: 16.h),
                LiveMaqraCard(session: sessions.first),
              ],
              SizedBox(height: 8.h),
              SectionHeader(
                title: 'المسارات التعليمية',
                actionText: 'عرض الكل',
                onActionTap: () {},
              ),
              const EducationalTracksList(),
              SectionHeader(
                title: 'المعلمون المتميزون',
                actionText: 'عرض الكل',
                onActionTap: () {},
              ),
              const EliteTeachersList(),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ],
    );
  }
}
