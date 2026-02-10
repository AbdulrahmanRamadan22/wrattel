import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/layout/ui/widgets/student_drawer.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../home/ui/home_screen.dart';

class LayoutScreen extends StatefulWidget {
  const LayoutScreen({super.key});

  @override
  State<LayoutScreen> createState() => _LayoutScreenState();
}

class _LayoutScreenState extends State<LayoutScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    // TeachersScreen(),
    // ScheduleScreen(),
    // QuranScreen(),
    // MySessionsScreen(),
    // FollowersScreen(),
  ];

  final List<String> _titles = [
    'الرئيسية',
    'المعلمون',
    'جدولي',
    'المقرأة',
    'جلساتي',
    'التابعين',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const StudentDrawer(),
      appBar: CustomAppBar(
        title: _selectedIndex == 0 ? null : _titles[_selectedIndex],
        isHome: _selectedIndex == 0,
        onMenuPressed: () {
          _scaffoldKey.currentState?.openDrawer();
        },
      ),
      backgroundColor: AppColors.backgroundColor,
      floatingActionButton: FloatingActionButton(
        heroTag: "message",
        mini: true,

        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        child: const Icon(Icons.message, color: Colors.white),
        onPressed: () {
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(builder: (context) => const ProfileScreen()),
          // );
        },
      ),
      extendBody: false,
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.1))),
        ),
        child: SafeArea(
          child: Container(
            height: 60.h,
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Flexible(
                  child: _buildNavItem(0, Icons.home_rounded, 'الرئيسية'),
                ),
                Flexible(
                  child: _buildNavItem(
                    1,
                    Icons.person_search_rounded,
                    'المعلمون',
                  ),
                ),
                Flexible(
                  child: _buildNavItem(
                    2,
                    Icons.calendar_today_rounded,
                    'جدولي',
                  ),
                ),
                Flexible(
                  child: _buildNavItem(
                    3,
                    Icons.mic_external_on_rounded,
                    'المقرأة',
                  ),
                ),
                Flexible(
                  child: _buildNavItem(4, Icons.video_call_rounded, 'جلساتي'),
                ),
                Flexible(
                  child: _buildNavItem(5, Icons.group_rounded, 'التابعين'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
        decoration: isSelected
            ? BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12.r),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18.sp,
              color: isSelected ? AppColors.primaryColor : Colors.grey[400],
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 9.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.primaryColor : Colors.grey[400],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
