import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/widgets/app_button.dart';
import 'package:wrattel/core/widgets/otp/app_otp_pinput.dart';
import 'package:wrattel/core/widgets/otp/otp_email_sent_card.dart';
import 'package:wrattel/features/Followers/logic/follower_cubit.dart';
import 'package:wrattel/features/Followers/logic/follower_state.dart';
import 'package:wrattel/features/auth/ui/widgets/auth_hero.dart';

class CheckOtpFollowersScreen extends StatelessWidget {
  final String email;

  const CheckOtpFollowersScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<FollowerCubit>(),
      child: _CheckOtpFollowersView(email: email),
    );
  }
}

class _CheckOtpFollowersView extends StatefulWidget {
  final String email;

  const _CheckOtpFollowersView({required this.email});

  @override
  State<_CheckOtpFollowersView> createState() => _CheckOtpFollowersViewState();
}

class _CheckOtpFollowersViewState extends State<_CheckOtpFollowersView> {
  final _pinController = TextEditingController();
  bool _isComplete = false;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_isComplete) return;
    context.read<FollowerCubit>().checkFollowerOtp(widget.email, _pinController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FollowerCubit, FollowerState>(
      listener: (context, state) {
        if (state is CheckFollowerOtpSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم التحقق بنجاح', textDirection: TextDirection.rtl),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushReplacementNamed(
            context,
            RoutesName.addFollowerScreen,
            arguments: widget.email,
          );
        } else if (state is CheckFollowerOtpFailure) {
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
                greeting: 'تحقق من بريدك',
                title: 'رمز التحقق',
                subtitle: 'أدخل الرمز المكوّن من 4 أرقام',
              ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(24.w, 36.h, 24.w, 24.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OtpEmailSentCard(email: widget.email),
                        SizedBox(height: 40.h),
                        AppOtpPinput(
                          controller: _pinController,
                          onChanged: (pin) => setState(() => _isComplete = pin.length == 4),
                        ),
                        SizedBox(height: 40.h),
                        BlocBuilder<FollowerCubit, FollowerState>(
                          builder: (context, state) {
                            final isLoading = state is CheckFollowerOtpLoading;
                            return AppButton(
                              buttonText: 'تأكيد الرمز',
                              onPressed: _isComplete ? _submit : null,
                              isLoading: isLoading,
                            );
                          },
                        ),
                        SizedBox(height: 24.h),
                        // To resend OTP, user can just go back, or we could add a simple text button
                        Center(
                          child: TextButton(
                            onPressed: () {
                              Navigator.pop(context); // Best simple fallback to avoid timer complexities
                            },
                            child: Text(
                              'تعديل البريد الإلكتروني أو إعادة الإرسال',
                              style: TextStyle(
                                color: AppColors.primaryColor,
                                fontSize: 14.sp,
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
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
