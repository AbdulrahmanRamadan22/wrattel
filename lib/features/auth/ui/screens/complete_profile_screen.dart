import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/features/auth/ui/widgets/register/profile_form_sliver.dart';
import 'package:wrattel/features/auth/ui/widgets/register/profile_sliver_app_bar.dart';

import '../../../../core/networking/api_error_model.dart';
import '../../../../core/routing/routes_name.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/show_error_dialog.dart';
import '../../data/models/complete_register_request.dart';
import '../../data/profile_data.dart';
import '../../logic/auth_cubit.dart';
class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key, required this.email});

  final String email;

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _selectedGender;
  String? _selectedBirthDate;
  String? _selectedQualification;
  String? _selectedProfession;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String _passwordValue = '';
  File? _profilePhoto;

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ── Handler ────────────────────────────────────────────────────────────────

void _onCompletePressed() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'يرجى إكمال جميع الحقول المطلوبة بشكل صحيح',
            style: TextStyle(fontFamily: 'Cairo', color: Colors.white),
          ),
          backgroundColor: AppColors.errorColor,
        ),
      );
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
      return;
    }
    if (_selectedGender == null) {
      setupErrorState(
        context,
        const ApiErrorModel(message: 'يرجى تحديد الجنس'),
      );
      return;
    }
    if (_selectedBirthDate == null || _selectedBirthDate!.trim().isEmpty) {
      setupErrorState(
        context,
        const ApiErrorModel(message: 'يرجى تحديد تاريخ الميلاد'),
      );
      return;
    }

    // ✅ التحويل للـ API بيحصل هنا بس
    final genderApiValue = ProfileConstants.genderApiMap[_selectedGender!]!;

    context.read<AuthCubit>().completeRegister(
          CompleteRegisterRequest(
            name: _nameController.text.trim(),
            email: widget.email,
            phone: _phoneController.text.trim(),
            address: _addressController.text.trim(),
            gender: genderApiValue,          // ✅ 'male' أو 'female'
            birthDate: _selectedBirthDate!,
            qualification: _selectedQualification,
            professionalStatus: _selectedProfession,
            password: _passwordController.text,
            passwordConfirmation: _confirmPasswordController.text,
            profilePhoto: _profilePhoto,
            privacyAgree: true,
          ),
        );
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
            controller: _scrollController,
            slivers: [
              ProfileSliverAppBar(),
              ProfileFormSliver(
                nameController: _nameController,
                phoneController: _phoneController,
                addressController: _addressController,
                passwordController: _passwordController,
                confirmPasswordController: _confirmPasswordController,
                selectedGender: _selectedGender,
                selectedBirthDate: _selectedBirthDate,
                selectedQualification: _selectedQualification,
                selectedProfession: _selectedProfession,
                isPasswordVisible: _isPasswordVisible,
                isConfirmPasswordVisible: _isConfirmPasswordVisible,
                passwordValue: _passwordValue,
                profilePhoto: _profilePhoto,

                onGenderChanged: (v) => setState(() => _selectedGender = v),
                onBirthDateChanged: (v) => setState(() => _selectedBirthDate = v),
                onQualificationChanged: (v) =>
                    setState(() => _selectedQualification = v),
                onProfessionChanged: (v) =>
                    setState(() => _selectedProfession = v),
                onTogglePassword: () =>
                    setState(() => _isPasswordVisible = !_isPasswordVisible),
                onToggleConfirmPassword: () => setState(
                    () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
                onPasswordChanged: (v) =>
                    setState(() => _passwordValue = v ?? ''),
                onImageSelected: (file) =>
                    setState(() => _profilePhoto = file),
                onComplete: _onCompletePressed,
                onSuccess: () =>
                    context.pushReplacementNamed(RoutesName.layoutScreen),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


