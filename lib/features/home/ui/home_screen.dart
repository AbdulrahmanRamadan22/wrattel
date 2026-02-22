import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_dimensions.dart';
import 'package:wrattel/features/home/ui/widgets/educational_tracks_list.dart'
    show EducationalTracksList;
import 'package:wrattel/features/home/ui/widgets/elite_teachers_list.dart';
import 'package:wrattel/features/home/ui/widgets/promo_banner_page_view.dart';
import 'package:wrattel/features/home/ui/widgets/section_header.dart';
import '../../../core/theme/app_colors.dart';
import 'widgets/live_maqra_card.dart';
import 'widgets/next_session_card.dart';
import 'widgets/page_indicator.dart';
import 'widgets/student_stats.dart';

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

  @override
  void initState() {
    super.initState();
    _promoPageController = PageController();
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
      final nextPage = (_currentPromoPage + 1) % _bannerCount;
      _promoPageController.animateToPage(
        nextPage,
        duration: _pageAnimationDuration,
        curve: Curves.easeInOut,
      );
    });
  }

  void _onPromoPageChanged(int index) =>
      setState(() => _currentPromoPage = index);

  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: AppColors.primaryColor,
        backgroundColor: Colors.white,
        child: CustomScrollView(
          key: const PageStorageKey<String>('home_scroll'),
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingM.w,
                vertical: AppDimensions.paddingS.h,
              ),
              sliver: SliverList.list(
                children: [
                  const StudentStats(),
                  SizedBox(height: 12.h),
                  const NextSessionCard(
                    sheikhName: 'الشيخ منصور علي',
                    sessionTime: '12:30 م',
                  ),
                  SizedBox(height: 14.h),
                  PromoBannerPageView(
                    controller: _promoPageController,
                    onPageChanged: _onPromoPageChanged,
                  ),
                  SizedBox(height: 12.h),
                  Center(
                    child: PageIndicator(currentPromoPage: _currentPromoPage),
                  ),
                  SizedBox(height: 12.h),
                  const LiveMaqraCard(),
                  SizedBox(height: 14.h),
                  SectionHeader(
                    title: 'المسارات التعليمية',
                    actionText: 'عرض الكل',
                    onActionTap: () {},
                  ),
                  SizedBox(height: 12.h),
                  const EducationalTracksList(),
                  SizedBox(height: 14.h),
                  SectionHeader(
                    title: 'المعلمون المتميزون',
                    actionText: 'عرض الكل',
                    onActionTap: () {},
                  ),
                  SizedBox(height: 12.h),
                  const EliteTeachersList(),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Promo Banner ─────────────────────────────────────────────────────────────
