import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/auth/ui/widgets/step_indicator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/avatar_picker.dart';
import '../widgets/auth_hero.dart';
import '../widgets/register/additional_info_section.dart';
import '../widgets/register/basic_info_section.dart';
import '../widgets/register/password_section.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key, required this.email});

  final String email;

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _selectedCountry;
  String? _selectedGender;
  String? _selectedQualification;
  String? _selectedProfession;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;
  String _passwordValue = '';

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ── Handler ────────────────────────────────────────────────────────────────

  Future<void> _onCompletePressed() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    // TODO: BLoC dispatch
    // widget.email
    // _nameController.text
    // _phoneController.text
    // _addressController.text
    // _passwordController.text
    // _selectedCountry
    // _selectedGender
    // _selectedQualification
    // _selectedProfession

    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _isLoading = false);
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.primaryColor,
        body: Form(
          key: _formKey,
          child: CustomScrollView(
            slivers: [
              // ── SliverAppBar ───────────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 260.h,
                floating: false,
                pinned: true,
                toolbarHeight: kToolbarHeight,
                backgroundColor: AppColors.primaryColor,
                elevation: 0,
                automaticallyImplyLeading: false,
                flexibleSpace: LayoutBuilder(
                  builder: (context, constraints) {
                    final isCollapsed =
                        constraints.maxHeight <=
                        kToolbarHeight +
                            MediaQuery.of(context).padding.top +
                            10;

                    return FlexibleSpaceBar(
                      collapseMode: CollapseMode.pin,
                      title: isCollapsed
                          ? Text(
                              'أكمل ملفك الشخصي',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                fontFamily: 'Cairo',
                              ),
                            )
                          : const SizedBox.shrink(),
                      centerTitle: true,
                      expandedTitleScale: 1.0,
                      background: SafeArea(
                        child: AuthHero(
                          greeting: 'خطوة أخيرة',
                          title: 'أكمل ملفك الشخصي',
                          subtitle: 'أدخل بياناتك لإتمام إنشاء الحساب',
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ── Form Card ──────────────────────────────────────────────────
              SliverFillRemaining(
                hasScrollBody: false,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(30.r),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 36.h, 24.w, 24.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const StepIndicator(currentStep: 3, totalSteps: 3),
                        SizedBox(height: 20.h),
                        // ── Avatar ─────────────────────────────────────────
                        const AvatarPicker(),
                        SizedBox(height: 28.h),

                        // ── Basic Info ─────────────────────────────────────
                        BasicInfoSection(
                          nameController: _nameController,
                          phoneController: _phoneController,
                          addressController: _addressController,
                          selectedCountry: _selectedCountry,
                          onCountryChanged: (v) =>
                              setState(() => _selectedCountry = v),
                        ),
                        SizedBox(height: 28.h),

                        // ── Additional Info ────────────────────────────────
                        AdditionalInfoSection(
                          selectedGender: _selectedGender,
                          selectedQualification: _selectedQualification,
                          selectedProfession: _selectedProfession,
                          onGenderChanged: (v) =>
                              setState(() => _selectedGender = v),
                          onQualificationChanged: (v) =>
                              setState(() => _selectedQualification = v),
                          onProfessionChanged: (v) =>
                              setState(() => _selectedProfession = v),
                        ),
                        SizedBox(height: 28.h),

                        // ── Password ───────────────────────────────────────
                        PasswordSection(
                          passwordController: _passwordController,
                          confirmPasswordController: _confirmPasswordController,
                          isPasswordVisible: _isPasswordVisible,
                          isConfirmPasswordVisible: _isConfirmPasswordVisible,
                          passwordValue: _passwordValue,
                          onTogglePassword: () => setState(
                            () => _isPasswordVisible = !_isPasswordVisible,
                          ),
                          onToggleConfirmPassword: () => setState(
                            () => _isConfirmPasswordVisible =
                                !_isConfirmPasswordVisible,
                          ),
                          onPasswordChanged: (v) =>
                              setState(() => _passwordValue = v ?? ''),
                        ),
                        SizedBox(height: 32.h),

                        // ── Submit ─────────────────────────────────────────
                        AppButton(
                          buttonText: 'إنشاء الحساب',
                          onPressed: _onCompletePressed,
                          isLoading: _isLoading,
                        ),
                        SizedBox(height: 16.h),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
