import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import 'package:wrattel/features/Followers/data/models/add_follower_request.dart';
import 'package:wrattel/features/Followers/logic/follower_cubit.dart';
import 'package:wrattel/features/Followers/logic/follower_state.dart';
import '../../../../core/routing/routes_name.dart';
import '../widgets/age_group_selector.dart';
import '../widgets/avatar_selection_section.dart';
import '../widgets/form_label.dart';
import '../widgets/gender_toggle_group.dart';
import '../widgets/language_toggle_group.dart';
import '../widgets/quran_level_selector.dart';
import '../widgets/section_header.dart';

class AddFollowerScreen extends StatelessWidget {
  final String email;

  const AddFollowerScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<FollowerCubit>(),
      child: _AddFollowerView(email: email),
    );
  }
}

class _AddFollowerView extends StatefulWidget {
  final String email;
  const _AddFollowerView({required this.email});

  @override
  State<_AddFollowerView> createState() => _AddFollowerViewState();
}

class _AddFollowerViewState extends State<_AddFollowerView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late final TextEditingController _emailController;
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();
  final _birthDateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.email);
  }

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String _selectedGender = 'ذكر';
  String? _selectedAgeGroup;
  String _selectedLanguage = 'العربية';
  String? _selectedQuranLevel;

  final List<String> _ageGroups = [
    '3-9 سنوات',
    '10-12 سنة',
    '15-19 سنة',
    '20-39 سنة',
    '40-59 سنة',
    '+60 سنة',
  ];

  final List<String> _quranLevels = [
    'مبتدئ (تأسيس)',
    'جزء عم',
    'جزء تبارك',
    '5 أجزاء',
    '10 أجزاء',
    'نصف القرآن',
    'القرآن كاملاً',
  ];

  /// Maps Arabic UI label to API-expected English value
  String _mapGender(String arabicGender) {
    return arabicGender == 'ذكر' ? 'male' : 'female';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final request = AddFollowerRequest(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      address: 'egypt',
      gender: _mapGender(_selectedGender),
      password: _passwordController.text,
      passwordConfirmation: _passwordConfirmController.text,
      privacyAgree: 1,
      birthDate: _birthDateController.text.trim(),
    );

    context.read<FollowerCubit>().addFollower(request);
  }

  /// Shows a bottom date picker and fills the birth date field (yyyy-MM-dd)
  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      helpText: 'اختر تاريخ الميلاد',
    );
    if (picked != null) {
      final formatted =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      _birthDateController.text = formatted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FollowerCubit, FollowerState>(
      listener: (context, state) {
        if (state is AddFollowerSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.response.message ?? 'تمت إضافة التابع بنجاح',
                textDirection: TextDirection.rtl,
              ),
              backgroundColor: Colors.green,
            ),
          );
          // Stack: LayoutScreen → confirmEmail → addFollower
          // (checkOtp used pushReplacementNamed, so it's not in the stack)
          final nav = Navigator.of(context);
          nav.pop(); // pop addFollower
          nav.pop(); // pop confirmEmail → back to LayoutScreen (FollowersScreen tab)
        } else if (state is AddFollowerFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.error.getErrorMessage(),
                textDirection: TextDirection.rtl,
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: Text(
            'إضافة تابع جديد',
            style:
                AppTextStyles.titleMedium.copyWith(color: AppColors.primaryColor),
          ),
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back_ios_rounded,
                color: AppColors.primaryColor, size: 20.sp),
          ),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(AppDimensions.paddingM.w),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const AvatarSelectionSection(),
                SizedBox(height: AppDimensions.spaceL.h),

                // ── Personal Data ──────────────────────────────────────────
                const SectionHeader(
                    title: 'البيانات الشخصية', icon: Icons.person_rounded),
                AppCard(
                  padding: EdgeInsets.all(AppDimensions.paddingM.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextFormField(
                        controller: _nameController,
                        labelText: 'الاسم الكامل',
                        hintText: 'أدخل الاسم الثلاثي للتابع',
                        validator: (value) =>
                            value == null || value.isEmpty ? 'الاسم مطلوب' : null,
                      ),
                      SizedBox(height: AppDimensions.spaceM.h),
                      AppTextFormField(
                        controller: _phoneController,
                        labelText: 'رقم الهاتف',
                        hintText: '01xxxxxxxxx',
                        prefixIcon: const Icon(Icons.phone_rounded),
                        keyboardType: TextInputType.phone,
                        validator: (value) =>
                            value == null || value.isEmpty
                                ? 'رقم الهاتف مطلوب'
                                : null,
                      ),
                      SizedBox(height: AppDimensions.spaceM.h),
                      // Birth date picker field
                      AppTextFormField(
                        controller: _birthDateController,
                        labelText: 'تاريخ الميلاد',
                        hintText: 'YYYY-MM-DD',
                        prefixIcon: const Icon(Icons.calendar_today_rounded),
                        readOnly: true,
                        onTap: _pickBirthDate,
                        validator: (value) =>
                            value == null || value.isEmpty
                                ? 'تاريخ الميلاد مطلوب'
                                : null,
                      ),
                      SizedBox(height: AppDimensions.spaceM.h),
                      const FormLabel(text: 'الجنس'),
                      GenderToggleGroup(
                        selectedGender: _selectedGender,
                        onChanged: (val) =>
                            setState(() => _selectedGender = val),
                      ),
                      SizedBox(height: AppDimensions.spaceM.h),
                      const FormLabel(text: 'الفئة العمرية'),
                      AgeGroupSelector(
                        ageGroups: _ageGroups,
                        selectedAgeGroup: _selectedAgeGroup,
                        onChanged: (val) =>
                            setState(() => _selectedAgeGroup = val),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: AppDimensions.spaceL.h),

                // ── Account Data ───────────────────────────────────────────
                const SectionHeader(
                    title: 'بيانات الحساب', icon: Icons.lock_person_rounded),
                AppCard(
                  padding: EdgeInsets.all(AppDimensions.paddingM.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextFormField(
                        controller: _emailController,
                        labelText: 'البريد الإلكتروني',
                        hintText: 'example@mail.com',
                        prefixIcon: const Icon(Icons.alternate_email_rounded),
                        keyboardType: TextInputType.emailAddress,
                        readOnly: true, // Email is verified via OTP
                        validator: (value) =>
                            value == null || value.isEmpty
                                ? 'البريد الإلكتروني مطلوب'
                                : null,
                      ),
                      SizedBox(height: AppDimensions.spaceM.h),
                      AppTextFormField(
                        controller: _passwordController,
                        labelText: 'كلمة المرور',
                        hintText: '••••••••',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        isObscureText: !_isPasswordVisible,
                        suffixIcon: IconButton(
                          icon: Icon(_isPasswordVisible
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded),
                          onPressed: () => setState(
                              () => _isPasswordVisible = !_isPasswordVisible),
                        ),
                        validator: (value) =>
                            value == null || value.isEmpty
                                ? 'كلمة المرور مطلوبة'
                                : null,
                      ),
                      SizedBox(height: AppDimensions.spaceM.h),
                      AppTextFormField(
                        controller: _passwordConfirmController,
                        labelText: 'تأكيد كلمة المرور',
                        hintText: '••••••••',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        isObscureText: !_isConfirmPasswordVisible,
                        suffixIcon: IconButton(
                          icon: Icon(_isConfirmPasswordVisible
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded),
                          onPressed: () => setState(() =>
                              _isConfirmPasswordVisible =
                                  !_isConfirmPasswordVisible),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'تأكيد كلمة المرور مطلوب';
                          }
                          if (value != _passwordController.text) {
                            return 'كلمتا المرور غير متطابقتين';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                SizedBox(height: AppDimensions.spaceL.h),

                // ── Learning Preferences ───────────────────────────────────
                const SectionHeader(
                    title: 'تفضيلات التعلم', icon: Icons.auto_stories_rounded),
                AppCard(
                  padding: EdgeInsets.all(AppDimensions.paddingM.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const FormLabel(text: 'لغة المعلم المفضلة'),
                      LanguageToggleGroup(
                        selectedLanguage: _selectedLanguage,
                        onChanged: (val) =>
                            setState(() => _selectedLanguage = val),
                      ),
                      SizedBox(height: AppDimensions.spaceM.h),
                      const FormLabel(text: 'مقدار حفظ القرآن الكريم'),
                      QuranLevelSelector(
                        quranLevels: _quranLevels,
                        selectedQuranLevel: _selectedQuranLevel,
                        onChanged: (val) =>
                            setState(() => _selectedQuranLevel = val),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: AppDimensions.spaceXL.h),

                // ── Submit Button ──────────────────────────────────────────
                BlocBuilder<FollowerCubit, FollowerState>(
                  builder: (context, state) {
                    final isLoading = state is AddFollowerLoading;
                    return AppButton(
                      buttonText: isLoading ? 'جارٍ الإضافة...' : 'تأكيد الإضافة',
                      onPressed: isLoading ? null : _submit,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
