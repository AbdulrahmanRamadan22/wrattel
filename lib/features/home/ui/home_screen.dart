import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/home/ui/widgets/next_session_card.dart';
import 'package:wrattel/features/home/ui/widgets/section_header.dart';
import 'package:wrattel/features/home/ui/widgets/student_stats.dart';
import 'package:wrattel/features/layout/data/promo_banner_data.dart';
import 'dart:async';
import '../../../core/theme/app_colors.dart';
import '../../educational_tracks/ui/educational_tracks_screen.dart';
import 'widgets/educational_tracks_list.dart';
import 'widgets/elite_teachers_list.dart';
import 'widgets/live_maqra_card.dart';
import 'widgets/page_indicator.dart';

/// Home screen displays student dashboard with sessions, banners, and educational content
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ==================== Constants ====================
  static const int _bannerCount = 3;
  static const Duration _autoScrollInterval = Duration(seconds: 4);
  static const Duration _pageAnimationDuration = Duration(milliseconds: 400);

  // ==================== State ====================
  late final PageController _promoPageController;
  int _currentPromoPage = 0;
  Timer? _autoScrollTimer;

  // ==================== Lifecycle ====================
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

      final nextPage = (_currentPromoPage + 1) % _bannerCount;
      _promoPageController.animateToPage(
        nextPage,
        duration: _pageAnimationDuration,
        curve: Curves.easeInOut,
      );
    });
  }

  /// Handles promotional page changes
  void _onPromoPageChanged(int index) {
    setState(() => _currentPromoPage = index);
  }

  /// Handles pull-to-refresh action
  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() {});
  }

  /// Navigates to all educational tracks screen
  void _navigateToAllTracks() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EducationalTracksScreen()),
    );
  }

  /// Navigates to all elite teachers screen
  void _navigateToAllTeachers() {
    // TODO: Implement navigation
  }
}
