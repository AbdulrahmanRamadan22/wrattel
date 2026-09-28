import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/widgets/app_button.dart';
import 'package:wrattel/core/widgets/app_text_form_field.dart';
import 'package:wrattel/features/Followers/logic/follower_cubit.dart';
import 'package:wrattel/features/Followers/logic/follower_state.dart';
import 'package:wrattel/features/auth/ui/widgets/auth_hero.dart';

class ConfirmFollowersEmailScreen extends StatelessWidget {
  const ConfirmFollowersEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<FollowerCubit>(),
      child: const _ConfirmFollowersEmailView(),
    );
  }
}

class _ConfirmFollowersEmailView extends StatefulWidget {
  const _ConfirmFollowersEmailView();

  @override
  State<_ConfirmFollowersEmailView> createState() => _ConfirmFollowersEmailViewState();
}

class _ConfirmFollowersEmailViewState extends State<_ConfirmFollowersEmailView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<FollowerCubit>().sendFollowerOtp(_emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FollowerCubit, FollowerState>(
      listener: (context, state) {
        if (state is SendFollowerOtpSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم إرسال رمز التحقق بنجاح', textDirection: TextDirection.rtl),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushNamed(
            context,
            RoutesName.checkOtpFollowersScreen,
            arguments: _emailController.text.trim(),
          );
        } else if (state is SendFollowerOtpFailure) {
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
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppColors.primaryColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20.sp),
            ),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthHero(
                greeting: 'إضافة تابع',
                title: 'تأكيد البريد الإلكتروني',
                subtitle: 'الرجاء إدخال البريد الإلكتروني الخاص بالتابع لتأكيده',
              ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(24.w, 36.h, 24.w, 24.h),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppTextFormField(
                            controller: _emailController,
                            labelText: 'البريد الإلكتروني',
                            hintText: 'example@mail.com',
                            prefixIcon: const Icon(Icons.alternate_email_rounded),
                            keyboardType: TextInputType.emailAddress,
                            textDirection: TextDirection.ltr,
                            validator: (value) =>
                                value == null || value.isEmpty ? 'البريد الإلكتروني مطلوب' : null,
                          ),
                          SizedBox(height: 32.h),
                          BlocBuilder<FollowerCubit, FollowerState>(
                            builder: (context, state) {
                              final isLoading = state is SendFollowerOtpLoading;
                              return AppButton(
                                buttonText: 'إرسال رمز التحقق',
                                onPressed: isLoading ? null : _submit,
                                isLoading: isLoading,
                              );
                            },
                          ),
                        ],
                      ),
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
