import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/widgets/profile_form_fields.dart';
import 'package:wrattel/features/auth/data/profile_data.dart';
import 'package:wrattel/features/profile/logic/profile_cubit.dart';
import 'package:wrattel/features/profile/logic/profile_state.dart';
import '../../../core/theme/app_colors.dart';

class EditAccountInfoScreen extends StatefulWidget {
  const EditAccountInfoScreen({super.key});

  @override
  State<EditAccountInfoScreen> createState() => _EditAccountInfoScreenState();
}

class _EditAccountInfoScreenState extends State<EditAccountInfoScreen> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _educationController;
  late TextEditingController _occupationController;
  String _selectedGender = 'male';

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileCubit>().currentProfile;
    _nameController = TextEditingController(text: profile?.name ?? '');
    _phoneController = TextEditingController(
      text: profile?.student.phone ?? '',
    );
    _addressController = TextEditingController(
      text: profile?.student.address ?? '',
    );
    _educationController = TextEditingController(
      text: profile?.student.qualification ?? '',
    );
    _occupationController = TextEditingController(
      text: profile?.student.professionalStatus ?? '',
    );
    _selectedGender = (profile?.student.gender == 'female') ? 'female' : 'male';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _educationController.dispose();
    _occupationController.dispose();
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
              content: Text(state.error.message ?? 'فشل في تحديث البيانات'),
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(
              'تعديل بيانات الحساب',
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
                  value: _educationController.text,
                  icon: Icons.school_rounded,
                  items: ProfileConstants.qualifications,
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _educationController.text = val);
                    }
                  },
                ),
                SizedBox(height: 16.h),
                ProfileDropdown(
                  label: 'الحالة المهنية',
                  value: _occupationController.text,
                  icon: Icons.work_rounded,
                  items: ProfileConstants.professions,
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _occupationController.text = val);
                    }
                  },
                ),
                SizedBox(height: 16.h),
                ProfileDropdown(
                  label: 'الجنس',
                  value: _selectedGender == 'male' ? 'ذكر' : 'أنثى',
                  icon: Icons.male_rounded,
                  items: ProfileConstants.genders,
                  onChanged: (val) {
                    if (val != null) {
                      setState(
                        () =>
                            _selectedGender = val == 'ذكر' ? 'male' : 'female',
                      );
                    }
                  },
                ),
                SizedBox(height: 40.h),
                if (state is UpdateProfileLoading)
                  const CircularProgressIndicator()
                else
                  ProfileSaveButton(
                    onTap: () {
                      context.read<ProfileCubit>().updateProfile(
                        name: _nameController.text,
                        phone: _phoneController.text,
                        address: _addressController.text,
                        qualification: _educationController.text,
                        professionalStatus: _occupationController.text,
                        gender: _selectedGender,
                      );
                    },
                  ),

                SizedBox(height: 60.h),
              ],
            ),
          ),
        );
      },
    );
  }
}
