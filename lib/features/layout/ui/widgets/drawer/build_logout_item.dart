import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/features/auth/logic/auth_cubit.dart';
import 'package:wrattel/features/auth/logic/auth_state.dart';

class BuildLogoutItem extends StatelessWidget {
  const BuildLogoutItem({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (_, state) =>
          state is LogoutSuccess || state is LogoutFailure,
      listener: (context, state) {
        if (state is LogoutSuccess) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            RoutesName.loginScreen,
            (_) => false,
          );
        } else if (state is LogoutFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error.message ?? 'حدث خطأ، حاول مجدداً'),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      buildWhen: (_, state) =>
          state is LogoutLoading ||
          state is LogoutSuccess ||
          state is LogoutFailure,
      builder: (context, state) {
        final isLoading = state is LogoutLoading;

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
          child: InkWell(
            onTap: isLoading
                ? null
                : () => context.read<AuthCubit>().logout(),
            borderRadius: BorderRadius.circular(14.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 4.w),
              child: Row(
                children: [
                  Container(
                    width: 42.w,
                    height: 42.w,
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: isLoading
                        ? const Padding(
                            padding: EdgeInsets.all(10),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.redAccent,
                            ),
                          )
                        : const Icon(
                            Icons.power_settings_new_rounded,
                            color: Colors.redAccent,
                            size: 22,
                          ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Text(
                      'تسجيل الخروج',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
