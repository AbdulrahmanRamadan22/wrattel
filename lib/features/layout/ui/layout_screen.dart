import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/features/auth/logic/auth_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';
import 'package:wrattel/features/booking/ui/booking_screen.dart';
import 'package:wrattel/features/home/logic/home_cubit.dart';
import 'package:wrattel/features/layout/ui/widgets/bottom_nav_bar.dart';
import 'package:wrattel/features/quran_recitation/logic/quran_recitation_state.dart';
import 'package:wrattel/features/quran_recitation/ui/live_maqra_screen.dart';
import 'package:wrattel/features/teacher/logic/teacher_cubit.dart';
import 'package:wrattel/features/teacher/ui/teachers_screen.dart';
import 'package:wrattel/features/quran_recitation/logic/quran_recitation_cubit.dart';
import 'package:wrattel/features/home/logic/home_state.dart';
import 'package:wrattel/features/my_sessions/ui/my_sessions_screen.dart';
import 'package:wrattel/features/my_sessions/logic/calls_cubit.dart';
import 'package:wrattel/features/notifications/logic/notifications_cubit.dart';
import 'package:wrattel/features/notifications/logic/notifications_state.dart';
import 'package:wrattel/features/auth/logic/user_global_cubit.dart';
import 'package:wrattel/features/profile/logic/profile_cubit.dart';
import 'package:wrattel/features/profile/logic/profile_state.dart' hide NotificationsState;
import '../../../core/networking/pusher_service.dart';
import '../../../core/routing/routes_name.dart';
import '../../../core/services/fcm_service.dart';
import '../../../core/services/notification_navigation_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/call_connecting_dialog.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../Followers/ui/screens/followers_screen.dart';
import '../../Followers/logic/follower_cubit.dart';
import '../../Followers/logic/follower_state.dart';
import '../../home/ui/home_screen.dart';
import '../data/nav_item_model.dart';
import 'widgets/drawer/student_drawer.dart';
import 'package:wrattel/features/home/data/models/available_sessions_response.dart';

class LayoutScreen extends StatefulWidget {
  final int initialIndex;
  const LayoutScreen({super.key, this.initialIndex = 0});

  static void Function(int index)? _tabSwitcher;

  /// Switches the active tab on the mounted [LayoutScreen], if present.
  static void selectTab(int index) {
    _tabSwitcher?.call(index);
  }

  @override
  State<LayoutScreen> createState() => _LayoutScreenState();
}

class _LayoutScreenState extends State<LayoutScreen> with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  DateTime? _lastBackPressTime;
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _selectedIndex = widget.initialIndex;
    _visitedTabs.add(_selectedIndex);
    LayoutScreen._tabSwitcher = _onItemTapped;

    // Initial essential data: pusher, profile, FCM registration, and notifications
    final userId = getIt<UserGlobalCubit>().state.userId;
    getIt<TeacherCubit>().initPusher(userId);
    FcmService.instance.registerDeviceToken();

    // Load student profile (needed for username, photo, and track)
    getIt<ProfileCubit>().getProfile();

    // Trigger data load only for the currently selected tab
    _loadDataForTab(_selectedIndex);

    // Always fetch notifications for the unread count badge after initial frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        getIt<NotificationsCubit>().getNotifications(isRefresh: true);
        NotificationNavigationService.markLayoutReady();
      }
    });
  }

  @override
  void dispose() {
    if (LayoutScreen._tabSwitcher == _onItemTapped) {
      LayoutScreen._tabSwitcher = null;
    }
    getIt<TeacherCubit>().leaveTeachersScreen();
    NotificationNavigationService.resetLayoutReady();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Reconnect Pusher and refresh notifications when returning to foreground
      PusherService().reconnect();
      getIt<NotificationsCubit>().getNotifications(isRefresh: true);
      FcmService.instance.registerDeviceToken();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      // Disconnect Pusher in background; background delivery uses FCM
      PusherService().disconnectForBackground();
    }
  }

  // Tracks which tabs have been visited (lazy loading)
  final Set<int> _visitedTabs = {};
  final Map<int, Widget> _instantiatedScreens = {};

  Widget _getScreen(int index) {
    return _instantiatedScreens.putIfAbsent(index, () {
      switch (index) {
        case 0:
          return const HomeScreen(key: PageStorageKey('home'));
        case 1:
          return const TeachersScreen(key: PageStorageKey('teachers'));
        case 2:
          return const BookingScreen(key: PageStorageKey('bookings'));
        case 3:
          return const QuranRecitationScreen(key: PageStorageKey('quran_recitation'));
        case 4:
          return BlocProvider.value(
            value: getIt<CallsCubit>(),
            child: const MySessionsScreen(key: PageStorageKey('my_sessions')),
          );
        case 5:
          return const FollowersScreen(key: PageStorageKey('followers'));
        default:
          return const SizedBox.shrink();
      }
    });
  }

  // ─── Nav Items ───────────────────────────────────────────
  static const List<NavItemModel> _navItems = [
    NavItemModel(icon: Icons.home_rounded, label: 'الرئيسية'),
    NavItemModel(icon: Icons.person_search_rounded, label: 'المعلمون'),
    NavItemModel(icon: Icons.book_online_rounded, label: 'الحجوزات'),
    NavItemModel(icon: Icons.mic_external_on_rounded, label: 'المقرأة'),
    NavItemModel(icon: Icons.video_call_rounded, label: 'جلساتي'),
    NavItemModel(icon: Icons.group_rounded, label: 'التابعين'),
    // NavItemModel(icon: Icons.group_rounded,          label: 'التابعين'),
  ];

  void _onItemTapped(int index) {
    final previousIndex = _selectedIndex;
    setState(() {
      _selectedIndex = index;
      _visitedTabs.add(index);
    });

    if (previousIndex == 1 && index != 1) {
      getIt<TeacherCubit>().leaveTeachersScreen();
    } else if (index == 1 && previousIndex != 1) {
      getIt<TeacherCubit>().enterTeachersScreen();
    }

    _loadDataForTab(index);
  }

  void _loadDataForTab(int index) {
    if (index == 0) {
      final homeCubit = getIt<HomeCubit>();
      if (!homeCubit.isHomeDataLoaded) {
        // initHomeData already fetches next session internally — no need to call getNextSession()
        homeCubit.initHomeData();
      } else {
        // Already loaded before: only refresh the next session card
        homeCubit.getNextSession();
      }
      final quranCubit = getIt<QuranRecitationCubit>();
      if (!quranCubit.isLoaded) {
        quranCubit.getSessions();
      }
    } else if (index == 1) {
      final teacherCubit = getIt<TeacherCubit>();
      if (!teacherCubit.isLoaded) {
        teacherCubit.getTeachers();
      }
    } else if (index == 2) {
      final bookingCubit = getIt<BookingCubit>();
      if (!bookingCubit.isLoaded) {
        bookingCubit.getUpcomingBookings();
      }
    } else if (index == 3) {
      final quranCubit = getIt<QuranRecitationCubit>();
      if (!quranCubit.isLoaded) {
        quranCubit.getSessions();
      }
    } else if (index == 4) {
      final callsCubit = getIt<CallsCubit>();
      if (callsCubit.allSessions.isEmpty) {
        callsCubit.getCalls(isRefresh: true);
      }
    } else if (index == 5) {
      final followerCubit = getIt<FollowerCubit>();
      if (!followerCubit.isLoaded) {
        followerCubit.getFollowers();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // ── Always-needed cubits ──────────────────────────────────────────
        BlocProvider.value(value: getIt<AuthCubit>()),
        BlocProvider.value(value: getIt<HomeCubit>()),
        BlocProvider.value(value: getIt<TeacherCubit>()),
        BlocProvider.value(value: getIt<BookingCubit>()),   // used in HomeScreen too
        BlocProvider.value(value: getIt<QuranRecitationCubit>()),
        BlocProvider.value(value: getIt<NotificationsCubit>()),
        BlocProvider.value(value: getIt<FollowerCubit>()),  // BlocListener below needs it
        BlocProvider.value(value: getIt<ProfileCubit>()),
        // CallsCubit is provided lazily inside _getScreen(4) → MySessionsScreen
      ],
      child: Builder(
        // Added Builder to get context with providers
        builder: (context) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
              _scaffoldKey.currentState?.closeDrawer();
              return;
            }
            if (_selectedIndex != 0) {
              _onItemTapped(0);
              return;
            }
            final now = DateTime.now();
            if (_lastBackPressTime != null &&
                now.difference(_lastBackPressTime!) < const Duration(seconds: 5)) {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              SystemNavigator.pop();
              return;
            }
            _lastBackPressTime = now;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.exit_to_app_rounded,
                        color: Colors.white,
                        size: 18.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'اضغط مرة أخرى للخروج من ورتّل',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: const Color(0xFF1F2937).withValues(alpha: 0.94),
                  elevation: 6,
                  duration: const Duration(seconds: 2),
                  margin: EdgeInsets.symmetric(horizontal: 48.w, vertical: 16.h),
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                ),
              );
          },
          child: Scaffold(
          key: _scaffoldKey,
          drawer: const StudentDrawer(),
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(70.h),
            child: BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, notificationState) {
                int count = 0;
                if (notificationState is NotificationsSuccess) {
                  count = notificationState.unreadCount;
                }
                return CustomAppBar(
                  title: _selectedIndex == 0
                      ? null
                      : _navItems[_selectedIndex].label,
                  isHome: _selectedIndex == 0,
                  onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  notificationCount: count,
                  onNotificationTap: () async {
                    await Navigator.pushNamed(
                      context,
                      RoutesName.notificationsScreen,
                    );
                    // Refresh unreadCount upon returning from notifications screen
                    if (context.mounted) {
                      getIt<NotificationsCubit>().getNotifications(isRefresh: true);
                    }
                  },
                );
              },
            ),
          ),
          backgroundColor: AppColors.backgroundColor,
          extendBody: false,
          // floatingActionButton: MessageFab(),
          body: MultiBlocListener(
            listeners: [
              BlocListener<HomeCubit, HomeState>(
                listener: (context, state) {
                  if (state is StartCallLoading) {
                    showCallConnectingDialog(context);
                  } else if (state is StartCallSuccess) {
                    hideCallConnectingDialog(context); // إغلاق ديالوج الاتصال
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
                        'teacher': state.teacherName,
                        'slotDetails': null,
                      },
                    );
                  } else if (state is StartCallFailure) {
                    hideCallConnectingDialog(context); // إغلاق ديالوج الاتصال
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          state.error.getErrorMessage(),
                          style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
                        ),
                        backgroundColor: AppColors.errorColor,
                      ),
                    );
                  } else if (state is EndCallSuccess || state is EndCallFailure) {
                    hideCallConnectingDialog(context);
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
                        'sessionId':
                            context
                                .read<QuranRecitationCubit>()
                                .lastJoinedSessionId ??
                            0,
                        'teacherId': state.sessions
                            .firstWhere(
                              (s) =>
                                  s.id ==
                                  context
                                      .read<QuranRecitationCubit>()
                                      .lastJoinedSessionId,
                              orElse: () => SessionModel(),
                            )
                            .teacherId,
                        'teacherName':
                            state.response.data?.teacherName ??
                            state.sessions
                                .firstWhere(
                                  (s) =>
                                      s.id ==
                                      context
                                          .read<QuranRecitationCubit>()
                                          .lastJoinedSessionId,
                                  orElse: () => SessionModel(),
                                )
                                .teacherName,
                        'teacherAvatar':
                            state.response.data?.teacherImage ??
                            state.sessions
                                .firstWhere(
                                  (s) =>
                                      s.id ==
                                      context
                                          .read<QuranRecitationCubit>()
                                          .lastJoinedSessionId,
                                  orElse: () => SessionModel(),
                                )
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
                            const Icon(
                              Icons.info_outline_rounded,
                              color: Colors.white,
                            ),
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
                        backgroundColor: Colors.redAccent.withValues(
                          alpha: 0.9,
                        ),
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
              BlocListener<ProfileCubit, ProfileState>(
                listener: (context, state) {
                  String? studentTrack;
                  if (state is ProfileSuccess) {
                    // When the student's profile loads, use their readingTrack
                    // to filter the teachers list so only teachers who teach
                    // that track are shown.
                    studentTrack = state.profile.student.readingTrack;
                  } else if (state is UpdateProfileSuccess) {
                    // Re-apply filter if the student updated their reading track.
                    studentTrack = state.profile.student.readingTrack;
                  }
                  if (studentTrack != null || state is ProfileSuccess) {
                    getIt<TeacherCubit>().setStudentTrack(studentTrack);
                    getIt<HomeCubit>().setStudentTrack(studentTrack);
                  }
                  if (state is ProfileSuccess) {
                    // Ensure Pusher & KeepAlive are connected with the actual user ID
                    getIt<TeacherCubit>().initPusher(state.profile.id);
                  }
                },
              ),
              BlocListener<FollowerCubit, FollowerState>(
                listener: (context, state) {
                  if (state is AddFollowerSuccess ||
                      state is DeleteFollowerSuccess) {
                    // After adding or deleting a follower, refresh the list
                    getIt<FollowerCubit>().getFollowers(isRefresh: true);
                  }
                },
              ),
            ],
            child: Stack(
              children: List.generate(6, (i) {
                // Only build/mount a screen once visited; keep it alive via Offstage
                if (!_visitedTabs.contains(i)) return const SizedBox.shrink();
                return Offstage(
                  offstage: _selectedIndex != i,
                  child: _getScreen(i),
                );
              }),
            ),
          ),
          bottomNavigationBar: BottomNavBar(
            selectedIndex: _selectedIndex,
            items: _navItems,
            onItemTapped: (index) {
              if (_selectedIndex == index) return;
              _onItemTapped(index);
            },
          ),
        ),
        ),
      ),
    );
  }
}
