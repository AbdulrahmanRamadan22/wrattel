import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/theme/app_text_styles.dart';
import 'package:wrattel/core/widgets/app_search_bar.dart';
import 'package:wrattel/core/widgets/error_state.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';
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

  String? _searchQuery;
  String? _nationality;
  String? _language;
  String? _status;
  String? _riwaya;
  double? _rating;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TeacherModelPublic> _applyLocalFilters(
    List<TeacherModelPublic> source,
  ) {
    var list = List<TeacherModelPublic>.from(source);

    if (_searchQuery != null && _searchQuery!.isNotEmpty) {
      final q = _searchQuery!.toLowerCase();
      list = list
          .where((t) => (t.name?.toLowerCase() ?? '').contains(q))
          .toList();
    }

    if (_nationality != null && _nationality != 'الكل') {
      list = list.where((t) => t.country == _nationality).toList();
    }

    if (_language != null && _language != 'الكل') {
      final lang = _language!.toLowerCase();
      list = list
          .where((t) =>
              (t.languages ?? []).any((l) => l.toLowerCase() == lang))
          .toList();
    }

    if (_status != null && _status != 'الكل') {
      final wantOnline = _status == 'online' || _status == 'متصل الآن';
      list = list.where((t) => (t.isOnline ?? false) == wantOnline).toList();
    }

    if (_riwaya != null && _riwaya != 'الكل') {
      list = list
          .where((t) =>
              (t.specialties ?? [])
                  .any((s) => s.name?.contains(_riwaya!) ?? false))
          .toList();
    }

    if (_rating != null && _rating! > 0) {
      list = list
          .where((t) => (t.rating ?? 0).toDouble() >= _rating!)
          .toList();
    }

    return list;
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
          initialNationality: _nationality,
          initialLanguage: _language,
          initialStatus: _status,
          initialRiwaya: _riwaya,
          initialRating: _rating,
          onResetSearch: () {
            _searchController.clear();
            setState(() => _searchQuery = null);
          },
          onResetFilters: () {
            setState(() {
              _searchQuery = null;
              _nationality = null;
              _language = null;
              _status = null;
              _riwaya = null;
              _rating = null;
            });
          },
          onApplyFilters: ({
            String? nationality,
            String? language,
            String? status,
            String? riwaya,
            double? rating,
          }) {
            setState(() {
              _nationality = nationality;
              _language = language;
              _status = status;
              _riwaya = riwaya;
              _rating = (rating != null && rating > 0) ? rating : null;
            });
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
            onChanged: (val) {
              setState(() {
                _searchQuery = val.trim().isEmpty ? null : val.trim();
              });
            },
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
                final source = state is GetTrackTeachersSuccess
                    ? state.teachers
                    : cubit.trackTeachers;
                final filtered = _applyLocalFilters(source);

                return TeacherListView(
                  teachers: filtered,
                  onRefresh: () => cubit.getTrackTeachers(
                    widget.trackId,
                    trackName: widget.trackName,
                  ),
                  emptyTitle: source.isEmpty
                      ? 'لا يوجد معلمون في هذا المسار'
                      : 'لم يتم العثور على معلمين',
                  emptySubtitle: source.isEmpty
                      ? 'سيتم إضافة معلمين قريباً لهذا المسار التعليمي'
                      : 'حاول تغيير كلمات البحث أو الفلاتر المطبقة',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
