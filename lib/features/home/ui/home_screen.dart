import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/home/ui/widgets/next_session_card.dart';
import 'package:wrattel/features/home/ui/widgets/section_header.dart';
import 'package:wrattel/features/home/ui/widgets/student_stats.dart';
import 'package:wrattel/features/layout/data/promo_banner_data.dart';
import 'dart:async';
import '../../../core/theme/app_colors.dart';
import '../../educational_tracks/ui/educational_tracks_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/theme/app_dimensions.dart';
import 'package:wrattel/core/widgets/app_shimmer.dart';
import 'package:wrattel/features/quran_recitation/logic/quran_recitation_cubit.dart';
import 'package:wrattel/features/quran_recitation/logic/quran_recitation_state.dart';
import '../../../core/routing/routes_name.dart';
import '../logic/home_cubit.dart';
import '../logic/home_state.dart';
import '../data/models/available_sessions_response.dart';
import 'widgets/educational_tracks_list.dart';
import 'widgets/elite_teachers_list.dart';
import 'widgets/next_session_card.dart';
import 'widgets/promo_banner_page_view.dart';
import 'widgets/section_header.dart';
import 'widgets/live_maqra_card.dart';
import 'widgets/page_indicator.dart';
import 'widgets/student_stats.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Duration _autoScrollInterval = Duration(seconds: 10);
  static const Duration _pageAnimationDuration = Duration(milliseconds: 400);

  late final PageController _promoPageController;
  Timer? _autoScrollTimer;
  int _currentPromoPage = 0;
  late final HomeCubit _homeCubit;
  bool _isRefreshing = false;

  int get _bannerCount => _homeCubit.ads.isEmpty ? 3 : _homeCubit.ads.length;

  @override
  void initState() {
    super.initState();
    _homeCubit = context.read<HomeCubit>();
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

  // ==================== Build ====================
  @override
  Widget build(BuildContext context) {
    return  SafeArea(
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          color: AppColors.primaryColor,
          backgroundColor: Colors.white,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            //scroll position
            key: const PageStorageKey<String>('home_scroll'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StudentStats(),
                SizedBox(height: 12.h),
                const NextSessionCard(),
                SizedBox(height: 16.h),
                _buildPromoBanner(),
                SizedBox(height: 12.h),
                Center(
                  child: PageIndicator(currentPromoPage: _currentPromoPage),
                ),
                SizedBox(height: 12.h),
                const LiveMaqraCard(),
                SizedBox(height: 16.h),
                SectionHeader(
                  title: 'المسارات التعليمية',
                  actionText: 'عرض الكل',
                  onActionTap: _navigateToAllTracks,
                ),
                SizedBox(height: 10.h),
                const EducationalTracksList(),
                SizedBox(height: 14.h),
                SectionHeader(
                  title: 'المعلمون المتميزون',
                  actionText: 'عرض الكل',
                  onActionTap: _navigateToAllTeachers,
                ),
                SizedBox(height: 10.h),
                const EliteTeachersList(),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ),
      
    );
  }

  // ==================== Private Methods ====================

  /// Builds promotional banner with auto-scroll functionality
  Widget _buildPromoBanner() {
    return SizedBox(
      height: 115.h,
      child: PageView(
        controller: _promoPageController,
        onPageChanged: _onPromoPageChanged,
        children: promoBannerData,
      ),
    );
  }

  /// Starts automatic scrolling through promotional banners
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
    setState(() => _isRefreshing = true);
    await Future.wait([
      context.read<QuranRecitationCubit>().getSessions(isRefresh: true),
      _homeCubit.getAds(),
      _homeCubit.getTracks(),
      _homeCubit.getUserPackages(),
      _homeCubit.getFeaturedTeachers(),
    ]);
    if (mounted) setState(() => _isRefreshing = false);
  }

  /// Navigates to all educational tracks screen
  void _navigateToAllTracks() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EducationalTracksScreen()),
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: AppColors.primaryColor,
        backgroundColor: Colors.white,
        child: MultiBlocListener(
          listeners: [
            BlocListener<HomeCubit, HomeState>(
              listener: (context, state) {
                // Home specific listeners if any
              },
            ),
          ],
          child: BlocBuilder<QuranRecitationCubit, QuranRecitationState>(
            builder: (context, quranState) {
              return BlocBuilder<HomeCubit, HomeState>(
                builder: (context, state) {
                  final quranCubit = context.read<QuranRecitationCubit>();
                  final bool isInitialLoading =
                      !_homeCubit.isHomeDataLoaded || !quranCubit.isLoaded;

                  final bool isAnyLoading =
                      state is GetAdsLoading ||
                      state is GetTracksLoading ||
                      state is GetUserPackagesLoading ||
                      state is GetFeaturedTeachersLoading ||
                      quranState is GetSessionsLoading ||
                      _isRefreshing ||
                      isInitialLoading;

                  return AppShimmer(
                    isLoading: isAnyLoading,
                    child: _buildHomeScreenContent(
                      quranCubit.sessions,
                      state,
                      isAnyLoading,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHomeScreenContent(
    List<SessionModel> sessions,
    HomeState state,
    bool isAnyLoading,
  ) {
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

            NextSessionCard(
              session: _homeCubit.nextSession,
              isLoading: isAnyLoading && _homeCubit.nextSession == null,
              onJoin: () {
                if (_homeCubit.nextSession?.callDetails?.id != null) {
                  // Navigate to call session or perform join action
                }
              },
            ),
          ],
        ),

        // Banner Section: Full width to permit professional "peek" carousel
        SliverToBoxAdapter(
          child: PromoBannerPageView(
            controller: _promoPageController,
            onPageChanged: _onPromoPageChanged,
            ads: _homeCubit.ads,
          ),
        ),

        // Bottom Section: Indicators & Rest of page (with 16 padding)
        SliverPadding(
          padding: EdgeInsets.symmetric(vertical: AppDimensions.paddingS.h),
          sliver: SliverList.list(
            children: [
              Center(
                child: PageIndicator(
                  count: _bannerCount,
                  currentPromoPage: _currentPromoPage,
                ),
              ),
              // SizedBox(height: 16.h),
              const LiveMaqraCard(),
              SizedBox(height: 8.h),
              SectionHeader(
                title: 'المسارات التعليمية',
                actionText: 'عرض الكل',
                onActionTap: () => Navigator.pushNamed(
                  context,
                  RoutesName.educationalTracksScreen,
                ),
              ),
              const EducationalTracksList(),
              SectionHeader(
                title: 'المعلمون المتميزون',
                actionText: 'عرض الكل',
                onActionTap: () => Navigator.pushNamed(
                  context,
                  RoutesName.featuredTeachersScreen,
                ),
              ),
              EliteTeachersList(teachers: _homeCubit.featuredTeachers),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ],
    );
  }
}
