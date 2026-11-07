import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/features/Followers/data/models/followers_response.dart';
import 'package:wrattel/features/Followers/logic/follower_cubit.dart';
import 'package:wrattel/features/Followers/logic/follower_state.dart';
import 'package:wrattel/features/Followers/ui/screens/edit_follower_section_screen.dart';
import 'package:wrattel/features/auth/data/profile_data.dart';
import 'package:wrattel/features/profile/ui/widgets/edit_field_sheet.dart';

class EditFollowerScreen extends StatefulWidget {
  final FollowerModel follower;

  const EditFollowerScreen({super.key, required this.follower});

  @override
  State<EditFollowerScreen> createState() => _EditFollowerScreenState();
}

class _EditFollowerScreenState extends State<EditFollowerScreen> {
  late FollowerModel _currentFollower;
  File? _selectedImageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _currentFollower = widget.follower;
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image != null) {
      setState(() {
        _selectedImageFile = File(image.path);
      });
      if (mounted) {
        context.read<FollowerCubit>().updateFollower(
              id: _currentFollower.id!,
              profilePhoto: _selectedImageFile,
            );
      }
    }
  }

  void _showEditField({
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
        providers: [BlocProvider.value(value: context.read<FollowerCubit>())],
        child: EditFieldSheet(
          title: title,
          currentValue: currentValue,
          icon: icon,
          keyboardType: keyboardType,
          options: options,
          onSave: (val) async {
            onSave(val);
          },
        ),
      ),
    );
  }

  void _navigateToSectionEdit(EditFollowerSection section) {
    final cubit = context.read<FollowerCubit>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: EditFollowerSectionScreen(
            follower: _currentFollower,
            section: section,
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarWidget() {
    if (_selectedImageFile != null) {
      return Image.file(
        _selectedImageFile!,
        fit: BoxFit.cover,
        width: 110.w,
        height: 110.w,
      );
    }
    final avatar = _currentFollower.avatar;
    final initial = (_currentFollower.name?.isNotEmpty == true)
        ? _currentFollower.name![0].toUpperCase()
        : 'ت';

    if (avatar != null && avatar.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: avatar,
        fit: BoxFit.cover,
        width: 110.w,
        height: 110.w,
        placeholder: (_, __) => _buildInitialWidget(initial),
        errorWidget: (_, __, ___) => _buildInitialWidget(initial),
      );
    }
    return _buildInitialWidget(initial);
  }

  Widget _buildInitialWidget(String initial) {
    return Container(
      color: const Color(0xFFE2F0EC),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: 32.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryColor,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Text(
          'تعديل بيانات التابع',
          style: TextStyle(
            color: AppColors.primaryColor,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.primaryColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<FollowerCubit, FollowerState>(
        listenWhen: (previous, current) =>
            current is UpdateFollowerLoading ||
            current is UpdateFollowerSuccess ||
            current is UpdateFollowerFailure ||
            current is GetFollowersSuccess,
        listener: (context, state) {
          if (state is UpdateFollowerLoading) {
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
          } else if (state is UpdateFollowerSuccess) {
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
            context.read<FollowerCubit>().getFollowers(isRefresh: true);
          } else if (state is UpdateFollowerFailure) {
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
          } else if (state is GetFollowersSuccess) {
            final updatedFollower = state.response.data?.dependents?.firstWhere(
              (f) => f.id == _currentFollower.id,
              orElse: () => _currentFollower,
            );
            if (updatedFollower != null) {
              setState(() {
                _currentFollower = updatedFollower;
              });
            }
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // ── Header ──────────────────────────────────────────────
                Container(
                  width: double.infinity,
                  color: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 28.h),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 110.w,
                            height: 110.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primaryColor,
                                width: 3,
                              ),
                            ),
                            child: ClipOval(child: _buildAvatarWidget()),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _pickImage,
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
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Text(
                          _currentFollower.name ?? 'تابع جديد',
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'تابع',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.textSecondaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Sections ─────────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: [
                      SizedBox(height: 20.h),

                      // Section 1: Personal Data
                      _buildInfoSection(
                        title: 'بيانات الحساب الشخصي',
                        onEditSection: () => _navigateToSectionEdit(
                            EditFollowerSection.personalInfo),
                        items: [
                          _InfoItem(
                            icon: Icons.person_rounded,
                            label: 'الاسم',
                            value: _currentFollower.name ?? 'غير محدد',
                            onTap: () => _showEditField(
                              title: 'الاسم',
                              currentValue: _currentFollower.name ?? '',
                              icon: Icons.person_rounded,
                              onSave: (val) => context
                                  .read<FollowerCubit>()
                                  .updateFollower(
                                      id: _currentFollower.id!, name: val),
                            ),
                          ),
                          _InfoItem(
                            icon: Icons.phone_rounded,
                            label: 'رقم الهاتف',
                            value: _currentFollower.phone ?? 'غير محدد',
                            onTap: () => _showEditField(
                              title: 'رقم الهاتف',
                              currentValue: _currentFollower.phone ?? '',
                              icon: Icons.phone_rounded,
                              keyboardType: TextInputType.phone,
                              onSave: (val) => context
                                  .read<FollowerCubit>()
                                  .updateFollower(
                                      id: _currentFollower.id!, phone: val),
                            ),
                          ),
                          _InfoItem(
                            icon: Icons.location_on_rounded,
                            label: 'العنوان',
                            value: _currentFollower.address ?? 'غير محدد',
                            onTap: () => _showEditField(
                              title: 'العنوان',
                              currentValue: _currentFollower.address ?? '',
                              icon: Icons.location_on_rounded,
                              onSave: (val) => context
                                  .read<FollowerCubit>()
                                  .updateFollower(
                                      id: _currentFollower.id!, address: val),
                            ),
                          ),
                          _InfoItem(
                            icon: Icons.school_rounded,
                            label: 'المؤهل',
                            value: _currentFollower.qualification ?? 'غير محدد',
                            onTap: () => _showEditField(
                              title: 'المؤهل',
                              currentValue:
                                  _currentFollower.qualification ?? '',
                              icon: Icons.school_rounded,
                              options: ProfileConstants.qualifications,
                              onSave: (val) => context
                                  .read<FollowerCubit>()
                                  .updateFollower(
                                      id: _currentFollower.id!,
                                      qualification: val),
                            ),
                          ),
                          _InfoItem(
                            icon: Icons.work_rounded,
                            label: 'الحالة المهنية',
                            value: _currentFollower.professionalStatus ??
                                'غير محدد',
                            onTap: () => _showEditField(
                              title: 'الحالة المهنية',
                              currentValue:
                                  _currentFollower.professionalStatus ?? '',
                              icon: Icons.work_rounded,
                              options: ProfileConstants.professions,
                              onSave: (val) => context
                                  .read<FollowerCubit>()
                                  .updateFollower(
                                      id: _currentFollower.id!,
                                      professionalStatus: val),
                            ),
                          ),
                          _InfoItem(
                            icon: Icons.male_rounded,
                            label: 'الجنس',
                            value: (_currentFollower.gender == 'female' ||
                                    _currentFollower.gender == 'أنثى')
                                ? 'أنثى'
                                : 'ذكر',
                            onTap: () => _showEditField(
                              title: 'الجنس',
                              currentValue: (_currentFollower.gender ==
                                          'female' ||
                                      _currentFollower.gender == 'أنثى')
                                  ? 'أنثى'
                                  : 'ذكر',
                              icon: Icons.male_rounded,
                              options: ProfileConstants.genders,
                              onSave: (val) =>
                                  context.read<FollowerCubit>().updateFollower(
                                        id: _currentFollower.id!,
                                        gender: ProfileConstants
                                                .genderApiMap[val] ??
                                            (val == 'ذكر' ? 'male' : 'female'),
                                      ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 24.h),

                      // Section 2: Learning Preferences
                      _buildInfoSection(
                        title: 'التفضيلات التعليمية',
                        onEditSection: () => _navigateToSectionEdit(
                            EditFollowerSection.learningPreferences),
                        items: [
                          _InfoItem(
                            icon: Icons.auto_stories_rounded,
                            label: 'مستوى القراءة',
                            value: _currentFollower.readingLevel ?? 'غير محدد',
                            onTap: () => _showEditField(
                              title: 'مستوى القراءة',
                              currentValue: _currentFollower.readingLevel ?? '',
                              icon: Icons.auto_stories_rounded,
                              options: ProfileConstants.readingLevels,
                              onSave: (val) => context
                                  .read<FollowerCubit>()
                                  .updateFollower(
                                      id: _currentFollower.id!,
                                      readingLevel: val),
                            ),
                          ),
                          _InfoItem(
                            icon: Icons.language_rounded,
                            label: 'لغة المعلم المفضلة',
                            value: _currentFollower.preferredTeacherLanguage ??
                                'غير محدد',
                            onTap: () => _showEditField(
                              title: 'لغة المعلم المفضلة',
                              currentValue:
                                  _currentFollower.preferredTeacherLanguage ??
                                      '',
                              icon: Icons.language_rounded,
                              options: ProfileConstants.teacherLanguages,
                              onSave: (val) => context
                                  .read<FollowerCubit>()
                                  .updateFollower(
                                      id: _currentFollower.id!,
                                      preferredTeacherLanguage: val),
                            ),
                          ),
                          _InfoItem(
                            icon: Icons.route_rounded,
                            label: 'المسار التعليمي',
                            value: _currentFollower.track ?? 'غير محدد',
                            onTap: () => _showEditField(
                              title: 'المسار التعليمي',
                              currentValue: _currentFollower.track ?? '',
                              icon: Icons.route_rounded,
                              options: ProfileConstants.readingTracks,
                              onSave: (val) => context
                                  .read<FollowerCubit>()
                                  .updateFollower(
                                      id: _currentFollower.id!,
                                      readingTrack: val),
                            ),
                          ),
                          _InfoItem(
                            icon: Icons.bookmark_rounded,
                            label: 'مقدار المحفوظ',
                            value:
                                _currentFollower.memorizedAmount ?? 'غير محدد',
                            onTap: () => _showEditField(
                              title: 'مقدار المحفوظ',
                              currentValue:
                                  _currentFollower.memorizedAmount ?? '',
                              icon: Icons.bookmark_rounded,
                              options: ProfileConstants.memorizedAmounts,
                              onSave: (val) => context
                                  .read<FollowerCubit>()
                                  .updateFollower(
                                      id: _currentFollower.id!,
                                      memorizedAmount: val),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 24.h),

                      // Section 3: Session Preferences
                      _buildInfoSection(
                        title: 'تفضيلات الجلسة',
                        onEditSection: () => _navigateToSectionEdit(
                            EditFollowerSection.sessionPreferences),
                        items: [
                          _InfoItem(
                            icon: Icons.assignment_rounded,
                            label: 'اسم الخطة',
                            value: _currentFollower.planName ?? 'غير محدد',
                            onTap: () => _showEditField(
                              title: 'اسم الخطة',
                              currentValue: _currentFollower.planName ?? '',
                              icon: Icons.assignment_rounded,
                              onSave: (val) => context
                                  .read<FollowerCubit>()
                                  .updateFollower(
                                      id: _currentFollower.id!, planName: val),
                            ),
                          ),
                          _InfoItem(
                            icon: Icons.mic_rounded,
                            label: 'نوع القراءة',
                            value: _currentFollower.readingType ?? 'غير محدد',
                            onTap: () => _showEditField(
                              title: 'نوع القراءة',
                              currentValue: _currentFollower.readingType ?? '',
                              icon: Icons.mic_rounded,
                              options: ProfileConstants.readingTypes,
                              onSave: (val) => context
                                  .read<FollowerCubit>()
                                  .updateFollower(
                                      id: _currentFollower.id!,
                                      readingType: val),
                            ),
                          ),
                          _InfoItem(
                            icon: Icons.speed_rounded,
                            label: 'سرعة الرد من المعلم',
                            value: _currentFollower.teacherResponseSpeed ??
                                'غير محدد',
                            onTap: () => _showEditField(
                              title: 'سرعة الرد من المعلم',
                              currentValue:
                                  _currentFollower.teacherResponseSpeed ?? '',
                              icon: Icons.speed_rounded,
                              options: ProfileConstants.responseSpeeds,
                              onSave: (val) => context
                                  .read<FollowerCubit>()
                                  .updateFollower(
                                      id: _currentFollower.id!,
                                      teacherResponseSpeed: val),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 60.h),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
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
        Row(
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
            if (onEditSection != null)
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
                  onPressed: onEditSection,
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
        ),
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
                  InkWell(
                    onTap: item.onTap,
                    borderRadius: BorderRadius.circular(12.r),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42.w,
                            height: 42.w,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.primaryColor
                                      .withValues(alpha: 0.12),
                                  AppColors.greenLight.withValues(alpha: 0.06),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(
                              item.icon,
                              color: AppColors.primaryColor,
                              size: 20.sp,
                            ),
                          ),
                          SizedBox(width: 14.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: AppColors.textSecondaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  item.value,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: AppColors.textPrimaryColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ],
                            ),
                          ),
                          if (item.onTap != null)
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14.sp,
                              color: AppColors.textSecondaryColor
                                  .withValues(alpha: 0.4),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (index < items.length - 1)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.greenExtraLight,
                      indent: 72.w,
                      endIndent: 16.w,
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });
}
