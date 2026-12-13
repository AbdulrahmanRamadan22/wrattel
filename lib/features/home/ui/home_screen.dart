import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/theme/app_dimensions.dart';
import 'package:wrattel/core/widgets/app_shimmer.dart';
import 'package:wrattel/features/quran_recitation/logic/quran_recitation_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_state.dart';
import '../../../core/cache/shared_pref.dart';
import '../../../core/cache/shared_pref_keys.dart';
import '../../../core/routing/routes_name.dart';
import '../logic/home_cubit.dart';
import '../logic/home_state.dart';
import 'widgets/educational_tracks_list.dart';
import 'widgets/elite_teachers_list.dart';
import 'widgets/next_session_card.dart';
import 'widgets/promo_banner_page_view.dart';
import 'widgets/section_header.dart';
import 'widgets/live_maqra_card.dart';
import 'widgets/page_indicator.dart';
import 'widgets/student_stats.dart';
import 'widgets/welcome_gift_dialog.dart';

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
  bool _isJoiningCall = false;

  int get _bannerCount => _homeCubit.ads.isEmpty ? 3 : _homeCubit.ads.length;

  @override
  void initState() {
    super.initState();
    _homeCubit = context.read<HomeCubit>();
    // Data loading is managed by LayoutScreen._loadDataForTab(0).
    // HomeScreen only sets up its own UI controllers here.
    _promoPageController = PageController(
      viewportFraction: 1.0,
      initialPage: 300,
    );
    _startAutoScroll();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkWelcomeGift());
  }

  Future<void> _checkWelcomeGift() async {
    final bool shouldShow = SharedPrefHelper.getData(
          key: SharedPrefKeys.showWelcomeGift,
        ) ==
        true;
    if (!shouldShow) return;

    await SharedPrefHelper.saveData(
      key: SharedPrefKeys.showWelcomeGift,
      value: false,
    );

    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    await WelcomeGiftDialog.show(context);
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
    setState(() => _isRefreshing = true);
    await Future.wait([
      context.read<QuranRecitationCubit>().getSessions(isRefresh: true),
      _homeCubit.getAds(),
      _homeCubit.getTracks(),
      _homeCubit.getUserPackages(),
      _homeCubit.getFeaturedTeachers(),
      _homeCubit.getNextSession(),
    ]);
    if (mounted) setState(() => _isRefreshing = false);
  }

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
            BlocListener<BookingCubit, BookingState>(
              listener: (context, state) {
                if (state is JoinCallLoading) {
                  setState(() => _isJoiningCall = true);
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 14.w),
                          Expanded(
                            child: Text(
                              'جاري الاتصال وتجهيز الجلسة، يرجى الانتظار...',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: AppColors.primaryColor,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      duration: const Duration(seconds: 15),
                    ),
                  );
                } else if (state is JoinCallSuccess) {
                  setState(() => _isJoiningCall = false);
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  Navigator.pushNamed(
                    context,
                    RoutesName.voiceSessionScreen,
                    arguments: {
                      'joinResponse': state.response.toJoinSessionResponse(),
                      'sessionId': state.bookingId ?? 0,
                      'teacherId': state.teacherId,
                      'teacherName': state.teacherName,
                      'teacherAvatar': state.teacherAvatar,
                      'targetType': 'slot',
                      'isPrivateCall': false,
                    },
                  );
                } else if (state is BookingError) {
                  if (_isJoiningCall) {
                    setState(() => _isJoiningCall = false);
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: Colors.white,
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                state.errorModel.getErrorMessage(),
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: AppColors.errorColor,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        duration: const Duration(seconds: 4),
                      ),
                    );
                  }
                }
              },
            ),
          ],
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              final bool isInitialLoading = !_homeCubit.isHomeDataLoaded;

              final bool isAnyLoading =
                  state is GetAdsLoading ||
                  state is GetTracksLoading ||
                  state is GetUserPackagesLoading ||
                  state is GetFeaturedTeachersLoading ||
                  _isRefreshing ||
                  isInitialLoading;

              return AppShimmer(
                isLoading: isAnyLoading,
                child: _buildHomeScreenContent(
                  state,
                  isAnyLoading,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHomeScreenContent(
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
              isJoining: _isJoiningCall,
              onJoin: () {
                final session = _homeCubit.nextSession;
                if (session?.bookingId != null) {
                  context.read<BookingCubit>().joinScheduledCall(
                        callSessionId: session!.bookingId!,
                        teacherId: session.teacher?.id,
                        teacherName: session.teacher?.name ?? session.teacherName,
                        teacherAvatar: session.teacherImageUrl ?? session.teacherPhoto ?? session.teacher?.photo,
                      );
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
              if (_homeCubit.featuredTeachers.isNotEmpty) ...[
                SectionHeader(
                  title: 'المعلمون المتميزون',
                  actionText: 'عرض الكل',
                  onActionTap: () => Navigator.pushNamed(
                    context,
                    RoutesName.featuredTeachersScreen,
                  ),
                ),
                EliteTeachersList(teachers: _homeCubit.featuredTeachers),
              ],
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ],
    );
  }
}