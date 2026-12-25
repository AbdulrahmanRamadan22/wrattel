import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/theme/app_text_styles.dart';
import 'package:wrattel/core/widgets/app_search_bar.dart';
import 'package:wrattel/core/widgets/error_state.dart';
import 'package:wrattel/features/teacher/logic/teacher_cubit.dart';
import 'package:wrattel/features/teacher/ui/teachers_screen.dart';
import 'package:wrattel/features/teacher/ui/widgets/teacher_shimmer.dart';

class TrackTeachersScreen extends StatefulWidget {
  final int trackId;
  final String trackName;

  const TrackTeachersScreen({
    super.key,
    required this.trackId,
    required this.trackName,
  });

  @override
  State<TrackTeachersScreen> createState() => _TrackTeachersScreenState();
}

class _TrackTeachersScreenState extends State<TrackTeachersScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterBottomSheet(BuildContext context) {
    final cubit = context.read<TeacherCubit>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: FilterBottomSheet(
          initialNationality: cubit.trackNationality,
          initialLanguage: cubit.trackLanguage,
          initialStatus: cubit.trackStatus,
          initialRiwaya: cubit.trackRiwaya,
          initialRating: cubit.trackRating,
          onResetSearch: () => _searchController.clear(),
          onResetFilters: () => cubit.clearTrackFilters(),
          onApplyFilters: ({
            String? nationality,
            String? language,
            String? status,
            String? riwaya,
            double? rating,
          }) {
            cubit.updateTrackFilters(
              nationality: nationality,
              language: language,
              status: status,
              riwaya: riwaya,
              rating: rating,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          widget.trackName,
          style: AppTextStyles.titleSmall.copyWith(
            fontWeight: FontWeight.w900,
            fontSize: 18.sp,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimaryColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          AppSearchBar(
            hintText: 'ابحث عن معلم...',
            controller: _searchController,
            onChanged: (val) =>
                context.read<TeacherCubit>().updateTrackFilters(name: val),
            onFilterTap: () => _showFilterBottomSheet(context),
          ),
          Expanded(
            child: BlocBuilder<TeacherCubit, TeacherState>(
              builder: (context, state) {
                if (state is GetTrackTeachersLoading) {
                  return const TeacherShimmer();
                } else if (state is GetTrackTeachersError) {
                  return ErrorState(
                    message: state.errorHandler.getErrorMessage(),
                    onRetry: () => context.read<TeacherCubit>().getTrackTeachers(
                          widget.trackId,
                          trackName: widget.trackName,
                        ),
                  );
                }

                final cubit = context.read<TeacherCubit>();
                final teachers = state is GetTrackTeachersSuccess
                    ? state.teachers
                    : cubit.trackTeachers;
                final hasMore = state is GetTrackTeachersSuccess
                    ? state.hasMore
                    : cubit.trackHasMore;
                final isLoadingMore = state is GetTrackTeachersSuccess
                    ? state.isLoadingMore
                    : cubit.isLoadingMoreTrack;

                return TeacherListView(
                  teachers: teachers,
                  hasMore: hasMore,
                  isLoadingMore: isLoadingMore,
                  onLoadMore: () => cubit.loadMoreTrackTeachers(),
                  onRefresh: () => cubit.getTrackTeachers(
                    widget.trackId,
                    trackName: widget.trackName,
                    isRefresh: true,
                    showLoading: true,
                  ),
                  emptyTitle: 'لم يتم العثور على معلمين',
                  emptySubtitle:
                      'حاول تغيير كلمات البحث أو الفلاتر المطبقة',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
