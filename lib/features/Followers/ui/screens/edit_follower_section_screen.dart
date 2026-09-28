import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/widgets/profile_form_fields.dart';
import 'package:wrattel/features/Followers/data/models/followers_response.dart';
import 'package:wrattel/features/Followers/logic/follower_cubit.dart';
import 'package:wrattel/features/Followers/logic/follower_state.dart';
import 'package:wrattel/features/auth/data/profile_data.dart';

enum EditFollowerSection { personalInfo, learningPreferences, sessionPreferences }

class EditFollowerSectionScreen extends StatefulWidget {
  final FollowerModel follower;
  final EditFollowerSection section;

  const EditFollowerSectionScreen({
    super.key,
    required this.follower,
    required this.section,
  });

  @override
  State<EditFollowerSectionScreen> createState() =>
      _EditFollowerSectionScreenState();
}

class _EditFollowerSectionScreenState
    extends State<EditFollowerSectionScreen> {
  // Personal Info
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late String _selectedQualification;
  late String _selectedProfession;
  late String _selectedGender;

  // Learning Preferences
  late String _selectedReadingLevel;
  late String _selectedTeacherLanguage;
  late String _selectedReadingTrack;
  late String _selectedMemorizedAmount;

  // Session Preferences
  late TextEditingController _planNameController;
  late String _selectedReadingType;
  late String _selectedResponseSpeed;

  @override
  void initState() {
    super.initState();
    final f = widget.follower;

    // Personal Info
    _nameController = TextEditingController(text: f.name ?? '');
    _phoneController = TextEditingController(text: f.phone ?? '');
    _addressController = TextEditingController(text: f.address ?? '');
    _selectedQualification = _pickOrFirst(
        f.qualification, ProfileConstants.qualifications);
    _selectedProfession = _pickOrFirst(
        f.professionalStatus, ProfileConstants.professions);
    _selectedGender =
        (f.gender == 'female' || f.gender == 'أنثى') ? 'أنثى' : 'ذكر';

    // Learning Preferences
    _selectedReadingLevel =
        _pickOrFirst(f.readingLevel, ProfileConstants.readingLevels);
    _selectedTeacherLanguage = _pickOrFirst(
        f.preferredTeacherLanguage, ProfileConstants.teacherLanguages);
    _selectedReadingTrack =
        _pickOrFirst(f.track, ProfileConstants.readingTracks);
    _selectedMemorizedAmount =
        _pickOrFirst(f.memorizedAmount, ProfileConstants.memorizedAmounts);

    // Session Preferences
    _planNameController = TextEditingController(text: f.planName ?? '');
    _selectedReadingType =
        _pickOrFirst(f.readingType, ProfileConstants.readingTypes);
    _selectedResponseSpeed =
        _pickOrFirst(f.teacherResponseSpeed, ProfileConstants.responseSpeeds);
  }

  String _pickOrFirst(String? value, List<String> list) {
    if (value != null && list.contains(value)) return value;
    return list.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _planNameController.dispose();
    super.dispose();
  }

  String get _title {
    switch (widget.section) {
      case EditFollowerSection.personalInfo:
        return 'تعديل البيانات الشخصية';
      case EditFollowerSection.learningPreferences:
        return 'تعديل التفضيلات التعليمية';
      case EditFollowerSection.sessionPreferences:
        return 'تعديل تفضيلات الجلسة';
    }
  }

  void _save(BuildContext context) {
    final id = widget.follower.id!;
    final cubit = context.read<FollowerCubit>();

    switch (widget.section) {
      case EditFollowerSection.personalInfo:
        cubit.updateFollower(
          id: id,
          name: _nameController.text,
          phone: _phoneController.text,
          address: _addressController.text,
          qualification: _selectedQualification,
          professionalStatus: _selectedProfession,
          gender: ProfileConstants.genderApiMap[_selectedGender] ??
              (_selectedGender == 'ذكر' ? 'male' : 'female'),
        );
        break;
      case EditFollowerSection.learningPreferences:
        cubit.updateFollower(
          id: id,
          readingLevel: _selectedReadingLevel,
          preferredTeacherLanguage: _selectedTeacherLanguage,
          readingTrack: _selectedReadingTrack,
          memorizedAmount: _selectedMemorizedAmount,
        );
        break;
      case EditFollowerSection.sessionPreferences:
        cubit.updateFollower(
          id: id,
          planName: _planNameController.text,
          readingType: _selectedReadingType,
          teacherResponseSpeed: _selectedResponseSpeed,
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FollowerCubit, FollowerState>(
      listenWhen: (p, c) =>
          c is UpdateFollowerSuccess || c is UpdateFollowerFailure,
      listener: (context, state) {
        if (state is UpdateFollowerSuccess) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'تم حفظ التغييرات بنجاح',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 14.sp),
              ),
              backgroundColor: AppColors.primaryColor,
            ),
          );
        } else if (state is UpdateFollowerFailure) {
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
      builder: (context, state) {
        final isLoading = state is UpdateFollowerLoading;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(
              _title,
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
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                ..._buildFields(),
                SizedBox(height: 40.h),
                // Save Button
                if (isLoading)
                  Container(
                    width: double.infinity,
                    height: 54.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primaryColor, AppColors.greenLight],
                      ),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    ),
                  )
                else
                  ProfileSaveButton(onTap: () => _save(context)),
                SizedBox(height: 60.h),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildFields() {
    switch (widget.section) {
      case EditFollowerSection.personalInfo:
        return [
          ProfileTextField(
            controller: _nameController,
            label: 'الاسم',
            icon: Icons.person_rounded,
          ),
          SizedBox(height: 16.h),
          ProfileTextField(
            controller: _phoneController,
            label: 'رقم الهاتف',
            icon: Icons.phone_rounded,
            keyboardType: TextInputType.phone,
          ),
          SizedBox(height: 16.h),
          ProfileTextField(
            controller: _addressController,
            label: 'العنوان',
            icon: Icons.location_on_rounded,
          ),
          SizedBox(height: 16.h),
          ProfileDropdown(
            label: 'المؤهل',
            value: _selectedQualification,
            icon: Icons.school_rounded,
            items: ProfileConstants.qualifications,
            onChanged: (val) {
              if (val != null) setState(() => _selectedQualification = val);
            },
          ),
          SizedBox(height: 16.h),
          ProfileDropdown(
            label: 'الحالة المهنية',
            value: _selectedProfession,
            icon: Icons.work_rounded,
            items: ProfileConstants.professions,
            onChanged: (val) {
              if (val != null) setState(() => _selectedProfession = val);
            },
          ),
          SizedBox(height: 16.h),
          ProfileDropdown(
            label: 'الجنس',
            value: _selectedGender,
            icon: Icons.male_rounded,
            items: ProfileConstants.genders,
            onChanged: (val) {
              if (val != null) setState(() => _selectedGender = val);
            },
          ),
        ];

      case EditFollowerSection.learningPreferences:
        return [
          ProfileDropdown(
            label: 'مستوى القراءة',
            value: _selectedReadingLevel,
            icon: Icons.auto_stories_rounded,
            items: ProfileConstants.readingLevels,
            onChanged: (val) {
              if (val != null) setState(() => _selectedReadingLevel = val);
            },
          ),
          SizedBox(height: 16.h),
          ProfileDropdown(
            label: 'لغة المعلم المفضلة',
            value: _selectedTeacherLanguage,
            icon: Icons.language_rounded,
            items: ProfileConstants.teacherLanguages,
            onChanged: (val) {
              if (val != null) setState(() => _selectedTeacherLanguage = val);
            },
          ),
          SizedBox(height: 16.h),
          ProfileDropdown(
            label: 'المسار التعليمي',
            value: _selectedReadingTrack,
            icon: Icons.route_rounded,
            items: ProfileConstants.readingTracks,
            onChanged: (val) {
              if (val != null) setState(() => _selectedReadingTrack = val);
            },
          ),
          SizedBox(height: 16.h),
          ProfileDropdown(
            label: 'مقدار المحفوظ',
            value: _selectedMemorizedAmount,
            icon: Icons.bookmark_rounded,
            items: ProfileConstants.memorizedAmounts,
            onChanged: (val) {
              if (val != null) setState(() => _selectedMemorizedAmount = val);
            },
          ),
        ];

      case EditFollowerSection.sessionPreferences:
        return [
          ProfileTextField(
            controller: _planNameController,
            label: 'اسم الخطة',
            icon: Icons.assignment_rounded,
          ),
          SizedBox(height: 16.h),
          ProfileDropdown(
            label: 'نوع القراءة',
            value: _selectedReadingType,
            icon: Icons.mic_rounded,
            items: ProfileConstants.readingTypes,
            onChanged: (val) {
              if (val != null) setState(() => _selectedReadingType = val);
            },
          ),
          SizedBox(height: 16.h),
          ProfileDropdown(
            label: 'سرعة الرد من المعلم',
            value: _selectedResponseSpeed,
            icon: Icons.speed_rounded,
            items: ProfileConstants.responseSpeeds,
            onChanged: (val) {
              if (val != null) setState(() => _selectedResponseSpeed = val);
            },
          ),
        ];
    }
  }
}
