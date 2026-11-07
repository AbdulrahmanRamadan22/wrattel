import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/routing/routes_name.dart';
import '../../logic/follower_cubit.dart';
import '../../logic/follower_state.dart';
import '../../data/models/followers_response.dart';
import 'follower_card.dart';
import 'stat_item.dart';
import 'vertical_divider_widget.dart';

class FollowersBody extends StatelessWidget {
  const FollowersBody({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primaryColor,
      onRefresh: () => context.read<FollowerCubit>().getFollowers(isRefresh: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppDimensions.paddingM.w,
          AppDimensions.paddingM.h,
          AppDimensions.paddingM.w,
          32.h,
        ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'التابعين',
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      'إدارة ومتابعة رحلة أبنائك التعليمية',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => Navigator.pushNamed(
                  context,
                  RoutesName.confirmFollowersEmailScreen,
                ),
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, color: Colors.white, size: 20.sp),
                      SizedBox(width: 6.w),
                      Text(
                        'إضافة تابع',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppDimensions.spaceL.h),

          BlocBuilder<FollowerCubit, FollowerState>(
            buildWhen: (_, current) =>
                current is FollowerInitial ||
                current is GetFollowersLoading ||
                current is GetFollowersSuccess ||
                current is GetFollowersFailure ||
                current is AddFollowerSuccess ||
                current is DeleteFollowerSuccess,
            builder: (context, state) {
              // Show loading while refresh is triggered after add/delete
              if (state is AddFollowerSuccess || state is DeleteFollowerSuccess) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is FollowerInitial) {
                final cubit = context.read<FollowerCubit>();
                if (!cubit.isLoaded) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    cubit.getFollowers();
                  });
                }
                return const Center(child: CircularProgressIndicator());
              } else if (state is GetFollowersLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is GetFollowersFailure) {
                return Center(
                  child: Text(
                    state.error.getErrorMessage(),
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              } else if (state is GetFollowersSuccess) {
                final dependents = state.response.data?.dependents ?? [];
                final stats = state.response.data?.stats;
                
                return Column(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 8.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24.r),
                        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0D000000), // 5% opacity
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          StatItem(
                            value: '${stats?.totalDependents ?? 0}',
                            label: 'عدد الأبناء',
                            icon: Icons.people_alt_rounded,
                            color: Colors.orange,
                            valueColor: Colors.black,
                          ),
                          Container(width: 1, height: 40.h, color: const Color(0xFFE5E7EB)),
                          StatItem(
                            value: '${stats?.totalSessionsThisMonth ?? 0}',
                            label: 'جلسات الشهر',
                            icon: Icons.calendar_today_rounded,
                            color: Colors.blue,
                            valueColor: Colors.black,
                          ),
                          Container(width: 1, height: 40.h, color: const Color(0xFFE5E7EB)),
                          StatItem(
                            value: '${stats?.overallProgress ?? 0}%',
                            label: 'التقدم الكلي',
                            icon: Icons.auto_awesome_rounded,
                            color: Colors.purple,
                            valueColor: AppColors.primaryColor,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppDimensions.spaceXL.h),
                    
                    if (dependents.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Text('لا يوجد تابعين مضافين بعد.'),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: dependents.length,
                        separatorBuilder: (context, index) => SizedBox(height: 16.h),
                        itemBuilder: (context, index) {
                          final follower = dependents[index];
                          return FollowerCard(follower: follower);
                        },
                      ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      ),
    );
  }
}
