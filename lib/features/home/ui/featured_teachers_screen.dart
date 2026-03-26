import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/theme/app_text_styles.dart';
import 'package:wrattel/features/home/logic/home_cubit.dart';
import 'package:wrattel/features/home/logic/home_state.dart';
import 'package:wrattel/features/home/ui/widgets/elite_teacher_grid_card.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';

class FeaturedTeachersScreen extends StatelessWidget {
  const FeaturedTeachersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FAFB), // Very light gray for premium feel
        body: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            final cubit = context.read<HomeCubit>();
            final teachers = cubit.featuredTeachers;
            final bool isLoading = state is GetFeaturedTeachersLoading;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Premium Sliver App Bar
                SliverAppBar(
                  expandedHeight: 140.h,
                  pinned: true,
                  floating: false,
                  backgroundColor: AppColors.primaryColor,
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    centerTitle: true,
                    title: Text(
                      'المعلمون المتميزون',
                      style: AppTextStyles.titleSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 18.sp,
                      ),
                    ),
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Subtle Pattern / Gradient
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.primaryColor,
                                AppColors.primaryColor.withValues(alpha: 0.8),
                                const Color(0xFF0D9488), // Deep teal
                              ],
                            ),
                          ),
                        ),
                        // Decorative elements
                        Positioned(
                          top: -20,
                          right: -20,
                          child: CircleAvatar(
                            radius: 80,
                            backgroundColor: Colors.white.withValues(alpha: 0.05),
                          ),
                        ),
                        Positioned(
                          bottom: 20,
                          left: 20,
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.white.withValues(alpha: 0.03),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Main Content
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 40.h),
                  sliver: teachers.isEmpty && isLoading
                      ? _buildShimmerGrid()
                      : teachers.isEmpty
                          ? SliverToBoxAdapter(child: _buildEmptyState())
                          : _buildTeachersGrid(teachers, isLoading),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTeachersGrid(List<TeacherModelPublic> teachers, bool isLoading) {
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16.h,
        crossAxisSpacing: 16.w,
        mainAxisExtent: 260.h,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return EliteTeacherGridCard(teacher: teachers[index]);
        },
        childCount: teachers.length,
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16.h,
        crossAxisSpacing: 16.w,
        mainAxisExtent: 260.h,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return Skeletonizer(
            enabled: true,
            child: EliteTeacherGridCard(
              teacher: TeacherModelPublic(
                id: 0,
                name: 'اسم المعلم يظهر هنا',
                photoUrl: '',
                isOnline: false,
                qualification: 'مؤهل المعلم',
              ),
            ),
          );
        },
        childCount: 6,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 100.h),
          Icon(Icons.stars_rounded, size: 80.sp, color: Colors.grey[300]),
          SizedBox(height: 24.h),
          Text(
            'لا يوجد معلمين متميزين حالياً',
            style: AppTextStyles.titleSmall.copyWith(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
