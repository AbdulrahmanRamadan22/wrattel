import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/di/dependancy_ingection.dart';
import 'package:wrattel/features/auth/logic/auth_cubit.dart';
import 'package:wrattel/features/booking/ui/booking_screen.dart';
import 'package:wrattel/features/layout/ui/widgets/bottom_nav_bar.dart';
import 'package:wrattel/features/layout/ui/widgets/message_fab.dart';
import 'package:wrattel/features/teacher/ui/teachers_screen.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../home/ui/home_screen.dart';
import '../data/nav_item_model.dart';
import 'widgets/drawer/student_drawer.dart';

class LayoutScreen extends StatefulWidget {
  const LayoutScreen({super.key});

  @override
  State<LayoutScreen> createState() => _LayoutScreenState();
}

class _LayoutScreenState extends State<LayoutScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;

  // Tracks which tabs have been visited (lazy loading)
  final Set<int> _visitedTabs = {0};

  static const List<Widget> _screens = [
    HomeScreen(),
    TeachersScreen(),
    BookingScreen(),
  ];

  // ─── Nav Items ───────────────────────────────────────────
  static const List<NavItemModel> _navItems = [
    NavItemModel(icon: Icons.home_rounded,           label: 'الرئيسية'),
    NavItemModel(icon: Icons.person_search_rounded,  label: 'المعلمون'),
    NavItemModel(icon: Icons.book_online_rounded,   label: 'الحجوزات'),
    NavItemModel(icon: Icons.mic_external_on_rounded,label: 'المقرأة'),
    NavItemModel(icon: Icons.video_call_rounded,     label: 'جلساتي'),
    // NavItemModel(icon: Icons.group_rounded,          label: 'التابعين'),
  ];

  void _onItemTapped(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<AuthCubit>(),
      child: Scaffold(
      key: _scaffoldKey,
      drawer: const StudentDrawer(),
      appBar: CustomAppBar(
        title: _selectedIndex == 0 ? null : _navItems[_selectedIndex].label,
        isHome: _selectedIndex == 0,
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      backgroundColor: AppColors.backgroundColor,
      extendBody: false,
      floatingActionButton: MessageFab(),
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        items: _navItems,
        onItemTapped: _onItemTapped,
      ),
    ));
  }
}

