import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/features/auth/logic/auth_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';
import 'package:wrattel/features/booking/ui/booking_screen.dart';
import 'package:wrattel/features/home/logic/home_cubit.dart';
import 'package:wrattel/features/layout/ui/widgets/bottom_nav_bar.dart';
import 'package:wrattel/features/layout/ui/widgets/message_fab.dart';
import 'package:wrattel/features/quran_recitation/logic/quran_recitation_state.dart';
import 'package:wrattel/features/quran_recitation/ui/live_maqra_screen.dart';
import 'package:wrattel/features/teacher/logic/teacher_cubit.dart';
import 'package:wrattel/features/teacher/ui/teachers_screen.dart';
import 'package:wrattel/features/quran_recitation/logic/quran_recitation_cubit.dart';
import 'package:wrattel/features/home/logic/home_state.dart';
import '../../../core/routing/routes_name.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../home/ui/home_screen.dart';
import '../data/nav_item_model.dart';
import 'widgets/drawer/student_drawer.dart';
import 'package:wrattel/features/home/data/models/available_sessions_response.dart';

class LayoutScreen extends StatefulWidget {
  final int initialIndex;
  const LayoutScreen({super.key, this.initialIndex = 0});

  @override
  State<LayoutScreen> createState() => _LayoutScreenState();
}

class _LayoutScreenState extends State<LayoutScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _visitedTabs.add(_selectedIndex);
    
    // Initial data load for specific tabs
    getIt<TeacherCubit>(); // Trigger initialization (Pusher connection)
    
    if (_selectedIndex == 0) {
      getIt<HomeCubit>().initHomeData();
      getIt<QuranRecitationCubit>().getSessions();
    } else if (_selectedIndex == 1) {
      getIt<TeacherCubit>().getTeachers();
    } else if (_selectedIndex == 2) {
      getIt<BookingCubit>().getBookings(isRefresh: true);
    } else if (_selectedIndex == 3) {
      getIt<QuranRecitationCubit>().getSessions();
    }
  }

  // Tracks which tabs have been visited (lazy loading)
  final Set<int> _visitedTabs = {};

  static const List<Widget> _screens = [
    HomeScreen(key: PageStorageKey('home')),
    TeachersScreen(key: PageStorageKey('teachers')),
    BookingScreen(key: PageStorageKey('bookings')),
    QuranRecitationScreen(key: PageStorageKey('quran_recitation')),
    // SessionsScreen(key: PageStorageKey('sessions')),

    // جلساتي
    
    
    
    // MessagesScreen(),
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

  void _onItemTapped(int index, BuildContext context) {
    setState(() {
      _selectedIndex = index;
      _visitedTabs.add(index);
    });

    // Lazy load data for the selected tab
    if (index == 0) {
      final homeCubit = context.read<HomeCubit>();
      if (!homeCubit.isHomeDataLoaded) {
        homeCubit.initHomeData();
      }
    } else if (index == 1) {
      final teacherCubit = context.read<TeacherCubit>();
      if (!teacherCubit.isLoaded) {
        teacherCubit.getTeachers();
      }
      } else if (index == 2) {
        final bookingCubit = context.read<BookingCubit>();
        if (!bookingCubit.isLoaded) {
          bookingCubit.getBookings(isRefresh: true);
        }
      } else if (index == 3) {
        final quranCubit = context.read<QuranRecitationCubit>();
        if (!quranCubit.isLoaded) {
          quranCubit.getSessions();
        }
      }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<AuthCubit>()),
        BlocProvider.value(value: getIt<HomeCubit>()),
        BlocProvider.value(value: getIt<TeacherCubit>()),
        BlocProvider.value(value: getIt<BookingCubit>()),
        BlocProvider.value(value: getIt<QuranRecitationCubit>()),
      ],
      child: Builder( // Added Builder to get context with providers
        builder: (context) => Scaffold(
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
          body: MultiBlocListener(
            listeners: [
              BlocListener<HomeCubit, HomeState>(
                listener: (context, state) {
                  if (state is StartCallSuccess) {
                    Navigator.pushNamed(
                      context,
                      RoutesName.voiceSessionScreen,
                      arguments: {
                        'joinResponse': state.response.toJoinSessionResponse(),
                        'sessionId': state.response.data?.callId ?? 0,
                        'teacherId': state.teacherId,
                        'teacherName': state.teacherName,
                        'teacherAvatar': state.teacherPhoto,
                        'targetType': 'call',
                        'isVideo': state.isVideo,
                        'isPrivateCall': true,
                      },
                    );
                  } else if (state is StartCallFailure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          state.error.getErrorMessage(),
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: AppColors.errorColor,
                      ),
                    );
                  }
                },
              ),
              BlocListener<QuranRecitationCubit, QuranRecitationState>(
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
                        'sessionId': context.read<QuranRecitationCubit>().lastJoinedSessionId ?? 0,
                        'teacherId': state.sessions
                            .firstWhere((s) => s.id == context.read<QuranRecitationCubit>().lastJoinedSessionId, orElse: () => SessionModel())
                            .teacherId,
                        'teacherName': state.response.data?.teacherName ?? state.sessions
                            .firstWhere((s) => s.id == context.read<QuranRecitationCubit>().lastJoinedSessionId, orElse: () => SessionModel())
                            .teacherName,
                        'teacherAvatar': state.response.data?.teacherImage ?? state.sessions
                            .firstWhere((s) => s.id == context.read<QuranRecitationCubit>().lastJoinedSessionId, orElse: () => SessionModel())
                            .teacherAvatar,
                        'targetType': 'session',
                        'isVideo': false,
                        'isPrivateCall': false,
                      },
                    );
                  } else if (state is JoinSessionFailure) {
                    Navigator.of(context).pop(); // Close loading dialog
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded, color: Colors.white),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                state.error.message ?? 'حدث خطأ ما',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo',
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: Colors.redAccent.withValues(alpha: 0.9),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        margin: EdgeInsets.all(16.w),
                        elevation: 8,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                },
              ),
            ],
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeIn,
              switchOutCurve: Curves.easeOut,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: child,
                );
              },
              child: KeyedSubtree(
                key: ValueKey<int>(_selectedIndex),
                child: _screens[_selectedIndex],
              ),
            ),
          ),
          bottomNavigationBar: BottomNavBar(
            selectedIndex: _selectedIndex,
            items: _navItems,
            onItemTapped: (index) {
              if (_selectedIndex == index) return;
              _onItemTapped(index, context);
            },
          ),
        ),
      ),
    );
  }
}

