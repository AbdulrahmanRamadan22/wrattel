import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/auth/data/profile_data.dart';
import 'package:wrattel/features/profile/logic/profile_cubit.dart';
import 'package:wrattel/features/profile/logic/profile_state.dart';
import '../../../core/theme/app_colors.dart';

class EditSessionPreferencesScreen extends StatefulWidget {
  const EditSessionPreferencesScreen({super.key});

  @override
  State<EditSessionPreferencesScreen> createState() =>
      _EditSessionPreferencesScreenState();
}

class _EditSessionPreferencesScreenState
    extends State<EditSessionPreferencesScreen> {
  late TextEditingController _planNameController;
  String _selectedReadingType = ProfileConstants.readingTypes[0];
  String _selectedResponseSpeed = ProfileConstants.responseSpeeds[0];


  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileCubit>().currentProfile;
    _planNameController =
        TextEditingController(text: profile?.student.planName ?? '');
    _selectedReadingType = profile?.student.readingType ?? ProfileConstants.readingTypes[0];
    final speed = profile?.student.teacherResponseSpeed?.trim();
    _selectedResponseSpeed = (speed != null && ProfileConstants.responseSpeeds.contains(speed))
        ? speed
        : ProfileConstants.responseSpeeds[0];
  }

  @override
  void dispose() {
    _planNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is UpdateProfileSuccess) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم حفظ التغييرات بنجاح')),
          );
        } else if (state is UpdateProfileFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(state.error.message ?? 'فشل في تحديث البيانات')),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(
              'تعديل تفضيلات الجلسة',
              style: TextStyle(
                color: AppColors.primaryColor,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppColors.primaryColor),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                _buildTextField(
                  controller: _planNameController,
                  label: 'اسم الخطة',
                  icon: Icons.assignment_rounded,
                ),
                SizedBox(height: 16.h),
                _buildDropdown(
                  label: 'نوع القراءة',
                  value: _selectedReadingType,
                  icon: Icons.mic_rounded,
                  items: ProfileConstants.readingTypes,
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedReadingType = val);
                  },
                ),
                SizedBox(height: 16.h),
                _buildDropdown(
                  label: 'سرعة الرد من المعلم',
                  value: _selectedResponseSpeed,
                  icon: Icons.speed_rounded,
                  items: ProfileConstants.responseSpeeds,
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedResponseSpeed = val);
                  },
                ),
                SizedBox(height: 40.h),
                if (state is UpdateProfileLoading)
                  const CircularProgressIndicator()
                else
                  _buildSaveButton(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimaryColor,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppColors.primaryColor.withValues(alpha: 0.2),
            ),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryColor,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppColors.primaryColor),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 14.h,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required IconData icon,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    // Robust value selection to prevent AssertionErrors
    final trimmedValue = value.trim();
    final safeValue = items.any((item) => item.trim() == trimmedValue)
        ? items.firstWhere((item) => item.trim() == trimmedValue)
        : (items.isNotEmpty ? items.first : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimaryColor,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppColors.primaryColor.withValues(alpha: 0.2),
            ),
          ),
          child: DropdownButtonFormField<String>(
            initialValue: safeValue,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppColors.primaryColor),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 14.h,
              ),
            ),
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            items: items.map((item) {
              return DropdownMenuItem(
                value: item,
                child: Text(
                  item,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryColor,
                  ),
                ),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      height: 52.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primaryColor,
            AppColors.greenLight,
          ],
        ),
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            context.read<ProfileCubit>().updateProfile(
                  planName: _planNameController.text,
                  readingType: _selectedReadingType,
                  teacherResponseSpeed: _selectedResponseSpeed,
                );
          },
          borderRadius: BorderRadius.circular(14.r),
          child: Center(
            child: Text(
              'حفظ التغييرات',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
