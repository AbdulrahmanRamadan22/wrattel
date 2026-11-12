import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/auth/data/profile_data.dart';
import 'package:wrattel/features/profile/data/models/profile_response.dart';
import 'package:wrattel/features/profile/logic/profile_cubit.dart';
import 'package:wrattel/features/profile/logic/profile_state.dart';
import 'package:wrattel/features/profile/ui/edit_account_info_screen.dart';
import 'package:wrattel/features/profile/ui/edit_learning_preferences_screen.dart';
import 'package:wrattel/features/profile/ui/edit_session_preferences_screen.dart';
import 'package:wrattel/features/profile/ui/widgets/edit_field_sheet.dart';
import 'package:wrattel/features/profile/ui/widgets/photo_view_screen.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'dart:io';

import '../../../core/cache/shared_pref.dart';
import '../../../core/di/dependency_injection.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/show_loading_dialog.dart';
import '../../../core/widgets/delete_account_bottom_sheet.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/auth_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profileCubit = getIt<ProfileCubit>()
      ..getTracks()
      ..initNotifications();
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: profileCubit),
        BlocProvider.value(value: getIt<AuthCubit>()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: MultiBlocListener(
          listeners: [
            BlocListener<ProfileCubit, ProfileState>(
              listenWhen: (previous, current) =>
                  current is UpdateProfileLoading ||
                  current is UpdateProfileSuccess ||
                  current is UpdateProfileFailure,
              listener: (context, state) {
                if (state is UpdateProfileLoading) {
                  // Just show a small subtle indicator or nothing, as image will have its own or we can show a snackbar
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            'جاري تحديث البيانات...',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 14.sp),
                          ),
                        ],
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } else if (state is UpdateProfileSuccess) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'تم تحديث البيانات بنجاح',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 14.sp),
                      ),
                      backgroundColor: AppColors.primaryColor,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } else if (state is UpdateProfileFailure) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.error.message ?? 'حدث خطأ',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 14.sp),
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
            BlocListener<AuthCubit, AuthState>(
              listener: (context, state) {
                if (state is DeleteAccountLoading) {
                  showLoadingDialog(context);
                } else if (state is DeleteAccountSuccess) {
                  Navigator.of(context, rootNavigator: true).pop();
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    RoutesName.loginScreen,
                    (route) => false,
                  );
                } else if (state is DeleteAccountFailure) {
                  Navigator.of(context, rootNavigator: true).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.error.message ?? 'فشل حذف الحساب',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 14.sp),
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
          ],
          child: BlocBuilder<ProfileCubit, ProfileState>(
          buildWhen: (previous, current) =>
              current is ProfileInitial ||
              current is ProfileLoading ||
              current is ProfileSuccess ||
              current is ProfileFailure ||
              current is UpdateProfileSuccess ||
              current is GetTracksLoading,
          builder: (context, state) {
            final profile = context.read<ProfileCubit>().currentProfile;

            if (state is ProfileLoading ||
                (state is ProfileInitial && profile == null) ||
                (state is GetTracksLoading && profile == null)) {
              return _buildLoadingSkeleton(context);
            } else if (state is ProfileFailure && profile == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.error.message ?? 'حدث خطأ ما'),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<ProfileCubit>().getProfile(),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            }

            if (profile != null) {
              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Header with Avatar
                  _buildHeader(context, profile),

                  // Content
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        children: [
                          // SizedBox(height: 24.h),

                          // Statistics Section
                          _buildStatisticsSection(profile.statistics),

                          SizedBox(height: 24.h),

                          // Account Info Section
                          _buildInfoSection(
                            title: 'بيانات الحساب',
                            onEditSection: () {
                              final profileCubit = context.read<ProfileCubit>();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BlocProvider.value(
                                    value: profileCubit,
                                    child: const EditAccountInfoScreen(),
                                  ),
                                ),
                              );
                            },
                            items: [
                              _InfoItem(
                                icon: Icons.flag_rounded,
                                label: 'الدولة',
                                value:
                                    profile.student.country?.name ?? 'غير محدد',
                                isEditable: false,
                              ),
                              _InfoItem(
                                icon: Icons.person_rounded,
                                label: 'الاسم',
                                value: profile.name,
                                onTap: () => _showEditField(
                                  context,
                                  title: 'الاسم',
                                  currentValue: profile.name,
                                  icon: Icons.person_rounded,
                                  onSave: (val) => context
                                      .read<ProfileCubit>()
                                      .updateProfile(name: val),
                                ),
                              ),
                              _InfoItem(
                                icon: Icons.email_rounded,
                                label: 'البريد الإلكتروني',
                                value: profile.email,
                                isEditable: false,
                              ),
                              _InfoItem(
                                icon: Icons.phone_rounded,
                                label: 'رقم الهاتف',
                                value: profile.student.phone,
                                onTap: () => _showEditField(
                                  context,
                                  title: 'رقم الهاتف',
                                  currentValue: profile.student.phone,
                                  icon: Icons.phone_rounded,
                                  onSave: (val) => context
                                      .read<ProfileCubit>()
                                      .updateProfile(phone: val),
                                ),
                              ),
                              _InfoItem(
                                icon: Icons.location_on_rounded,
                                label: 'العنوان',
                                value: profile.student.address ?? 'غير محدد',
                                onTap: () => _showEditField(
                                  context,
                                  title: 'العنوان',
                                  currentValue: profile.student.address ?? '',
                                  icon: Icons.location_on_rounded,
                                  onSave: (val) => context
                                      .read<ProfileCubit>()
                                      .updateProfile(address: val),
                                ),
                              ),
                              _InfoItem(
                                icon: Icons.school_rounded,
                                label: 'المؤهل',
                                value:
                                    profile.student.qualification ?? 'غير محدد',
                                onTap: () => _showEditField(
                                  context,
                                  title: 'المؤهل',
                                  currentValue:
                                      profile.student.qualification ?? '',
                                  icon: Icons.school_rounded,
                                  options: ProfileConstants.qualifications,
                                  onSave: (val) => context
                                      .read<ProfileCubit>()
                                      .updateProfile(qualification: val),
                                ),
                              ),
                              _InfoItem(
                                icon: Icons.work_rounded,
                                label: 'الحالة المهنية',
                                value:
                                    profile.student.professionalStatus ??
                                    'غير محدد',
                                onTap: () => _showEditField(
                                  context,
                                  title: 'الحالة المهنية',
                                  currentValue:
                                      profile.student.professionalStatus ?? '',
                                  icon: Icons.work_rounded,
                                  options: ProfileConstants.professions,
                                  onSave: (val) => context
                                      .read<ProfileCubit>()
                                      .updateProfile(professionalStatus: val),
                                ),
                              ),
                              _InfoItem(
                                icon: Icons.male_rounded,
                                label: 'الجنس',
                                value: profile.student.gender == 'male'
                                    ? 'ذكر'
                                    : 'أنثى',
                                onTap: () => _showEditField(
                                  context,
                                  title: 'الجنس',
                                  currentValue: profile.student.gender == 'male'
                                      ? 'ذكر'
                                      : 'أنثى',
                                  icon: Icons.male_rounded,
                                  options: ProfileConstants.genders,
                                  onSave: (val) => context
                                      .read<ProfileCubit>()
                                      .updateProfile(
                                        gender:
                                            ProfileConstants.genderApiMap[val],
                                      ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 24.h),

                          // Learning Preferences
                          _buildInfoSection(
                            title: 'تفضيلاتي التعليمية',
                            onEditSection: () {
                              final profileCubit = context.read<ProfileCubit>();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BlocProvider.value(
                                    value: profileCubit,
                                    child:
                                        const EditLearningPreferencesScreen(),
                                  ),
                                ),
                              );
                            },
                            items: [
                              _InfoItem(
                                icon: Icons.cake_rounded,
                                label: 'العمر',
                                value: _calculateAge(
                                      profile.student.birthDate ??
                                          profile.birthDate,
                                    ) ??
                                    (profile.student.age != null &&
                                            profile.student.age!.isNotEmpty
                                        ? (profile.student.age!.contains('سنة')
                                            ? profile.student.age!
                                            : '${profile.student.age!} سنة')
                                        : 'غير محدد'),
                                isEditable: false,
                              ),
                              _InfoItem(
                                icon: Icons.menu_book_rounded,
                                label: 'مستوى القراءة',
                                value:
                                    profile.student.readingLevel ?? 'غير محدد',
                                onTap: () => _showEditField(
                                  context,
                                  title: 'مستوى القراءة',
                                  currentValue:
                                      profile.student.readingLevel ?? '',
                                  icon: Icons.menu_book_rounded,
                                  options: ProfileConstants.readingLevels,
                                  onSave: (val) => context
                                      .read<ProfileCubit>()
                                      .updateProfile(readingLevel: val),
                                ),
                              ),
                              _InfoItem(
                                icon: Icons.language_rounded,
                                label: 'لغة المعلم المفضلة',
                                value:
                                    profile.student.preferredTeacherLanguage ??
                                    'غير محدد',
                                onTap: () => _showEditField(
                                  context,
                                  title: 'لغة المعلم المفضلة',
                                  currentValue:
                                      profile
                                          .student
                                          .preferredTeacherLanguage ??
                                      '',
                                  icon: Icons.language_rounded,
                                  options: ProfileConstants.teacherLanguages,
                                  onSave: (val) => context
                                      .read<ProfileCubit>()
                                      .updateProfile(
                                        preferredTeacherLanguage: val,
                                      ),
                                ),
                              ),
                              _InfoItem(
                                icon: Icons.route_rounded,
                                label: 'المسار التعليمي',
                                value:
                                    profile.student.readingTrack ?? 'غير محدد',
                                onTap: () => _showEditField(
                                  context,
                                  title: "المسار التعليمي",
                                  currentValue:
                                      profile.student.readingTrack ?? '',
                                  icon: Icons.route_rounded,
                                  options:
                                      context
                                          .read<ProfileCubit>()
                                          .tracks
                                          .map((e) => e.name ?? '')
                                          .where((n) => n.isNotEmpty)
                                          .toList()
                                          .isNotEmpty
                                      ? context
                                            .read<ProfileCubit>()
                                            .tracks
                                            .map((e) => e.name ?? '')
                                            .where((n) => n.isNotEmpty)
                                            .toList()
                                      : ProfileConstants.readingTracks,
                                  onSave: (val) => context
                                      .read<ProfileCubit>()
                                      .updateProfile(readingTrack: val),
                                ),
                              ),
                              _InfoItem(
                                icon: Icons.bookmark_rounded,
                                label: 'مقدار المحفوظ',
                                value:
                                    profile.student.memorizedAmount ??
                                    'غير محدد',
                                onTap: () => _showEditField(
                                  context,
                                  title: 'مقدار المحفوظ',
                                  currentValue:
                                      profile.student.memorizedAmount ?? '',
                                  icon: Icons.bookmark_rounded,
                                  options: ProfileConstants.memorizedAmounts,
                                  onSave: (val) => context
                                      .read<ProfileCubit>()
                                      .updateProfile(memorizedAmount: val),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 24.h),

                          // Session Preferences
                          _buildInfoSection(
                            title: 'تفضيلات الجلسة',
                            onEditSection: () {
                              final profileCubit = context.read<ProfileCubit>();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BlocProvider.value(
                                    value: profileCubit,
                                    child: const EditSessionPreferencesScreen(),
                                  ),
                                ),
                              );
                            },
                            items: [
                              _InfoItem(
                                icon: Icons.assignment_rounded,
                                label: 'اسم الخطة',
                                value: profile.student.planName ?? 'غير محدد',
                                onTap: () => _showEditField(
                                  context,
                                  title: 'اسم الخطة',
                                  currentValue: profile.student.planName ?? '',
                                  icon: Icons.assignment_rounded,
                                  onSave: (val) => context
                                      .read<ProfileCubit>()
                                      .updateProfile(planName: val),
                                ),
                              ),
                              _InfoItem(
                                icon: Icons.mic_rounded,
                                label: 'نوع القراءة',
                                value:
                                    profile.student.readingType ?? 'غير محدد',
                                onTap: () => _showEditField(
                                  context,
                                  title: 'نوع القراءة',
                                  currentValue:
                                      profile.student.readingType ?? '',
                                  icon: Icons.mic_rounded,
                                  options: ProfileConstants.readingTypes,
                                  onSave: (val) => context
                                      .read<ProfileCubit>()
                                      .updateProfile(readingType: val),
                                ),
                              ),
                              _InfoItem(
                                icon: Icons.speed_rounded,
                                label: 'سرعة الرد من المعلم',
                                value:
                                    profile.student.teacherResponseSpeed ??
                                    'غير محدد',
                                onTap: () => _showEditField(
                                  context,
                                  title: 'سرعة الرد من المعلم',
                                  currentValue:
                                      profile.student.teacherResponseSpeed ??
                                      '',
                                  icon: Icons.speed_rounded,
                                  options: ProfileConstants.responseSpeeds,
                                  onSave: (val) => context
                                      .read<ProfileCubit>()
                                      .updateProfile(teacherResponseSpeed: val),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 32.h),

                          // Wallet & Gifts Section
                          _buildSectionTitle('المحفظة والهدايا'),
                          SizedBox(height: 16.h),
                          _buildWalletGrid(context),

                          SizedBox(height: 32.h),

                          // Settings Section
                          _buildSectionTitle('الإعدادات'),
                          SizedBox(height: 16.h),

                          _buildSettingsGrid(context),

                          SizedBox(height:60.h),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }
            return _buildLoadingSkeleton(context);
          },
        ),
      ),
    ),
  );
}

  Widget _buildStatisticsSection(Statistics stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('إحصائياتي'),
        SizedBox(height: 12.h),
        Container(
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryColor,
                AppColors.primaryColor.withValues(alpha: 0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryColor.withValues(alpha: 0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildCompactStat(
                icon: Icons.call_rounded,
                value: stats.callsCount.toString(),
                label: 'مكالمة',
              ),
              _buildStatDivider(),
              _buildCompactStat(
                icon: Icons.history_rounded,
                value: stats.sessionsCount.toString(),
                label: 'جلسة',
              ),
              _buildStatDivider(),
              _buildCompactStat(
                icon: Icons.timer_rounded,
                value: _formatLearningTime(stats.learningStats),
                label: 'وقت التعلم',
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatLearningTime(LearningStats stats) {
    if (stats.hours == 0) {
      return '${stats.minutes} دق';
    } else if (stats.minutes == 0) {
      return '${stats.hours} س';
    } else {
      return '${stats.hours} س و ${stats.minutes} دق';
    }
  }

  String? _calculateAge(String? birthDateString) {
    if (birthDateString == null || birthDateString.trim().isEmpty) {
      return null;
    }
    try {
      final birthDate = DateTime.parse(birthDateString.trim());
      final today = DateTime.now();
      int age = today.year - birthDate.year;
      if (today.month < birthDate.month ||
          (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }
      if (age < 0) return '0 سنة';
      return '$age سنة';
    } catch (_) {
      return null;
    }
  }

  Widget _buildCompactStat({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 20.sp),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(
      height: 30.h,
      width: 1,
      color: Colors.white.withValues(alpha: 0.2),
    );
  }

  Widget _buildHeader(BuildContext context, ProfileData profile) {
    return SliverAppBar(
      expandedHeight: 280.h,
      pinned: true,
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          color: AppColors.primaryColor,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'الملف الشخصي',
        style: TextStyle(
          color: AppColors.primaryColor,
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          color: Colors.white,
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 40.h),

                // Avatar
                Stack(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (profile.student.profilePhotoUrl != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PhotoViewScreen(
                                imageUrl: profile.student.profilePhotoUrl!,
                                heroTag: 'profile_photo_${profile.id}',
                              ),
                            ),
                          );
                        }
                      },
                      child: Hero(
                        tag: 'profile_photo_${profile.id}',
                        child: Container(
                          width: 120.w,
                          height: 120.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primaryColor,
                              width: 4,
                            ),
                            image: DecorationImage(
                              image: CachedNetworkImageProvider(
                                profile.student.profilePhotoUrl ??
                                    'https://ui-avatars.com/api/?name=${profile.name}&background=random',
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: InkWell(
                        onTap: () async {
                          try {
                            final picker = ImagePicker();
                            final XFile? pickedFile = await picker.pickImage(
                              source: ImageSource.gallery,
                              imageQuality: 80,
                            );

                            if (pickedFile != null && context.mounted) {
                              context.read<ProfileCubit>().updateProfile(
                                profilePhoto: File(pickedFile.path),
                              );
                            }
                          } catch (e) {
                            debugPrint('Image picker error: $e');
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primaryColor,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.camera_alt_rounded,
                            color: AppColors.primaryColor,
                            size: 18.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 16.h),

                Text(
                  profile.name,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor,
                  ),
                ),

                SizedBox(height: 4.h),

                Text(
                  profile.role == 'student' ? 'طالب' : 'معلم',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.textSecondaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, {VoidCallback? onEdit}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryColor,
            ),
          ),
        ),
        if (onEdit != null)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryColor.withValues(alpha: 0.1),
                  AppColors.greenLight.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: IconButton(
              onPressed: onEdit,
              icon: Icon(
                Icons.edit_rounded,
                color: AppColors.primaryColor,
                size: 20.sp,
              ),
              padding: EdgeInsets.all(8.w),
              constraints: const BoxConstraints(),
            ),
          ),
      ],
    );
  }

  Widget _buildInfoSection({
    required String title,
    required List<_InfoItem> items,
    VoidCallback? onEditSection,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(title, onEdit: onEditSection),
        SizedBox(height: 12.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
          ),
          child: Column(
            children: List.generate(items.length, (index) {
              final item = items[index];
              return Column(
                children: [
                  _buildInfoRow(
                    icon: item.icon,
                    label: item.label,
                    value: item.value,
                    onTap: item.isEditable ? item.onTap : null,
                    showArrow: item.isEditable,
                  ),
                  if (index < items.length - 1)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.greenExtraLight,
                      indent: 70.w,
                      endIndent: 20.w,
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
    bool showArrow = true,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          children: [
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryColor.withValues(alpha: 0.1),
                    AppColors.greenLight.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: AppColors.primaryColor, size: 22.sp),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.textSecondaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: AppColors.textPrimaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            if (showArrow)
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16.sp,
                color: AppColors.textSecondaryColor.withValues(alpha: 0.5),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletGrid(BuildContext context) {
    return Column(
      children: [
        _buildSettingCard(
          icon: Icons.account_balance_wallet_rounded,
          title: 'رصيدي',
          subtitle: 'عرض تفاصيل الرصيد',
          color: AppColors.primaryColor,
          onTap: () => Navigator.pushNamed(context, RoutesName.balanceScreen),
        ),
        SizedBox(height: 12.h),
        _buildSettingCard(
          icon: Icons.history_rounded,
          title: 'سجل الحجوزات',
          subtitle: 'عرض جميع حجوزاتك السابقة والقادمة',
          color: AppColors.greenLight,
          onTap: () =>
              Navigator.pushNamed(context, RoutesName.bookingHistoryScreen),
        ),
        SizedBox(height: 12.h),
        _buildSettingCard(
          icon: Icons.card_giftcard_rounded,
          title: 'إرسال هدية',
          subtitle: 'أهدِ باقة لمن تحب',
          color: const Color(0xFFD4AF37), // Gold color for gifts
          onTap: () =>
              Navigator.pushNamed(context, RoutesName.createGiftCardScreen),
        ),
      ],
    );
  }

  Widget _buildSettingsGrid(BuildContext context) {
    return Column(
      children: [
        _buildSettingCard(
          icon: Icons.notifications_rounded,
          title: 'الإشعارات',
          color: AppColors.primaryColor,
          trailing: BlocBuilder<ProfileCubit, ProfileState>(
            buildWhen: (previous, current) => current is NotificationsState,
            builder: (context, state) {
              return Switch(
                value: context.read<ProfileCubit>().isNotificationsEnabled,
                onChanged: (val) => context.read<ProfileCubit>().toggleNotifications(val),
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.primaryColor,
              );
            },
          ),
        ),
        // SizedBox(height: 12.h),
        // _buildSettingCard(
        //   icon: Icons.language_rounded,
        //   title: 'اللغة',
        //   color: AppColors.primaryColor,
        //   subtitle: 'العربية',
        // ),
        SizedBox(height: 12.h),
        _buildSettingCard(
          icon: Icons.support_agent_rounded,
          title: 'تواصل معنا',
          color: AppColors.primaryColor,
          onTap: () => Navigator.pushNamed(context, RoutesName.contactUsScreen),
        ),
        SizedBox(height: 12.h),
        _buildSettingCard(
          icon: Icons.logout_rounded,
          title: 'تسجيل الخروج',
          color: AppColors.errorColor,
          isDestructive: true,
          onTap: () async {
            await SharedPrefHelper.logout();
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                RoutesName.loginScreen,
                (route) => false,
              );
            }
          },
        ),
        SizedBox(height: 12.h),
        DeleteAccountButton(
          onTap: () {
            showDeleteAccountBottomSheet(
              context,
              onConfirm: () => context.read<AuthCubit>().deleteAccount(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required Color color,
    String? subtitle,
    Widget? trailing,
    bool isDestructive = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isDestructive
                ? AppColors.errorColor.withValues(alpha: 0.2)
                : Colors.grey.withValues(alpha: 0.1),
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            children: [
              // Icon
              Container(
                width: 50.w,
                height: 50.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: 0.15),
                      color.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, color: color, size: 26.sp),
              ),

              SizedBox(width: 14.w),

              // Title and Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: isDestructive
                            ? AppColors.errorColor
                            : AppColors.textPrimaryColor,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 4.h),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.textSecondaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Trailing
              if (trailing != null)
                trailing
              else
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16.sp,
                  color: AppColors.textSecondaryColor.withValues(alpha: 0.5),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static void _showEditField(
    BuildContext context, {
    required String title,
    required String currentValue,
    required IconData icon,
    TextInputType? keyboardType,
    List<String>? options,
    required Function(String) onSave,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MultiBlocProvider(
        providers: [BlocProvider.value(value: context.read<ProfileCubit>())],
        child: EditFieldSheet(
          title: title,
          currentValue: currentValue,
          icon: icon,
          keyboardType: keyboardType,
          options: options,
          onSave: (val) async => onSave(val),
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton(BuildContext context) {
    // Create a mock profile for skeletonizer
    final mockProfile = ProfileData(
      id: 0,
      name: 'اسم المستخدم',
      email: 'user@example.com',
      role: 'student',
      createdAt: '',
      updatedAt: '',
      statistics: const Statistics(
        callsCount: 0,
        slotsCount: 0,
        sessionsCount: 0,
        learningStats: LearningStats(
          totalMinutes: 0,
          hours: 0,
          minutes: 0,
          formatted: '00:00:00',
        ),
      ),
      student: const StudentProfile(
        id: 0,
        userId: 0,
        phone: '0123456789',
        createdAt: '',
        updatedAt: '',
      ),
    );

    return Skeletonizer(
      enabled: true,
      child: CustomScrollView(
        physics: const NeverScrollableScrollPhysics(),
        slivers: [
          _buildHeader(context, mockProfile),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                children: [
                  SizedBox(height: 24.h),
                  _buildStatisticsSection(mockProfile.statistics),
                  SizedBox(height: 24.h),
                  _buildInfoSection(
                    title: 'بيانات الحساب',
                    items: List.generate(
                      4,
                      (index) => _InfoItem(
                        icon: Icons.person_rounded,
                        label: 'المؤهل',
                        value: 'قيمة تجريبية طويلة نوعا ما',
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  _buildInfoSection(
                    title: 'تفضيلات التعلم',
                    items: List.generate(
                      3,
                      (index) => _InfoItem(
                        icon: Icons.school_rounded,
                        label: 'المستوى',
                        value: 'مستوى القراءة المفضل',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool isEditable;

  _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.isEditable = true,
  });
}
