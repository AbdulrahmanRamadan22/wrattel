import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/theme/app_text_styles.dart';
import 'package:wrattel/core/widgets/error_state.dart';
import 'package:wrattel/features/teacher/logic/teacher_cubit.dart';
import 'package:wrattel/features/teacher/ui/teachers_screen.dart';
import 'package:wrattel/features/teacher/ui/widgets/teacher_shimmer.dart';

class TrackTeachersScreen extends StatelessWidget {
  final String trackName;

  const TrackTeachersScreen({
    super.key,
    required this.trackName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          trackName,
          style: AppTextStyles.titleSmall.copyWith(
            fontWeight: FontWeight.w900,
            fontSize: 18.sp,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimaryColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<TeacherCubit, TeacherState>(
        builder: (context, state) {
          if (state is TeacherLoading) {
            return const TeacherShimmer();
          } else if (state is TeacherError) {
            return ErrorState(
              message: state.errorHandler.getErrorMessage(),
              onRetry: () => Navigator.pop(context),
            );
          }

          final cubit = context.read<TeacherCubit>();
          final teachers = cubit.allTeachers;

          if (state is TeacherSuccess || teachers.isNotEmpty) {
            final listToShow = state is TeacherSuccess ? state.teachers : teachers;
            return TeacherListView(
              teachers: listToShow,
              emptyTitle: 'لا يوجد معلمون في هذا المسار',
              emptySubtitle: 'سيتم إضافة معلمين قريباً لهذا المسار التعليمي',
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
