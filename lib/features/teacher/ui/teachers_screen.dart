import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/features/teacher/logic/teacher_cubit.dart';
import 'package:wrattel/features/teacher/ui/widgets/teacher_card.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'package:wrattel/core/widgets/app_search_bar.dart';
import '../../../core/widgets/app_tab_bar.dart';
import '../../../core/widgets/error_state.dart';
// import 'widgets/teacher_card.dart';
import 'widgets/teacher_shimmer.dart';
import '../data/models/teachers_response.dart';

// ─── Teacher List ─────────────────────────────────────────────────────────────

class TeacherListView extends StatelessWidget {
  final List<TeacherModelPublic> teachers;
  final String? emptyTitle;
  final String? emptySubtitle;

  const TeacherListView({
    super.key,
    required this.teachers,
    this.emptyTitle,
    this.emptySubtitle,
  });

  @override
  Widget build(BuildContext context) {
    if (teachers.isEmpty) {
      return TeacherEmptyState(title: emptyTitle, subtitle: emptySubtitle);
    }
    return RefreshIndicator(
      onRefresh: () =>
          context.read<TeacherCubit>().getTeachers(isRefresh: true),
      color: AppColors.primaryColor,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(top: 4.h, bottom: 100.h),
        itemCount: teachers.length,
        itemBuilder: (_, index) {
          final t = teachers[index];
          final cubit = context.read<TeacherCubit>();
          return TeacherCard(
            teacher: t,
            isFavorite: cubit.isFavorite(t.id ?? 0),
            onFavoriteToggle: () => cubit.toggleFavorite(t.id ?? 0),
          );
        },
      ),
    );
  }
}

class TeacherEmptyState extends StatelessWidget {
  final String? title;
  final String? subtitle;

  const TeacherEmptyState({super.key, this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () =>
          context.read<TeacherCubit>().getTeachers(isRefresh: true),
      color: AppColors.primaryColor,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: 0.6.sh,
          padding: EdgeInsets.symmetric(horizontal: 40.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: AppColors.lightMint.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_search_rounded,
                  size: 80.sp,
                  color: AppColors.primaryColor,
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                title ?? 'لم يتم العثور على معلمين',
                textAlign: TextAlign.center,
                style: AppTextStyles.titleSmall.copyWith(fontSize: 18.sp),
              ),
              SizedBox(height: 8.h),
              Text(
                subtitle ?? 'حاول تغيير كلمات البحث أو الفلاتر المطبقة',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(fontSize: 13.sp),
              ),
              SizedBox(height: 32.h),
              OutlinedButton(
                onPressed: () =>
                    context.read<TeacherCubit>().getTeachers(isRefresh: true),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 12.h,
                  ),
                ),
                child: Text(
                  'إعادة المحاولة',
                  style: AppTextStyles.buttonSmall.copyWith(
                    color: AppColors.primaryColor,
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

// ─── Screen ───────────────────────────────────────────────────────────────────

class TeachersScreen extends StatelessWidget {
  const TeachersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const AppTabBar(tabs: ['الكل', "المتاحون", "المفضلون"]),
          BlocBuilder<TeacherCubit, TeacherState>(
            builder: (context, state) {
              return Column(
                children: [
                  AppSearchBar(
                    hintText: 'ابحث عن معلم...',
                    onChanged: (val) =>
                        context.read<TeacherCubit>().updateFilters(name: val),
                    onFilterTap: () => _showFilterBottomSheet(context),
                  ),
                ],
              );
            },
          ),
          Expanded(
            child: BlocBuilder<TeacherCubit, TeacherState>(
              builder: (context, state) {
                if (state is TeacherLoading) {
                  return const TeacherShimmer();
                } else if (state is TeacherError) {
                  return ErrorState(
                    message: state.errorHandler.getErrorMessage(),
                    onRetry: () =>
                        context.read<TeacherCubit>().getTeachers(isRefresh: true),
                  );
                }
                
                // Show list if we have teachers in cubit, regardless of specific Success state
                final cubit = context.read<TeacherCubit>();
                final teachers = cubit.allTeachers;
                
                if (teachers.isNotEmpty || state is TeacherSuccess) {
                  final listToShow = state is TeacherSuccess ? state.teachers : teachers;
                  return TabBarView(
                    children: [
                      TeacherListView(teachers: listToShow),
                      TeacherListView(
                        teachers: listToShow
                            .where((t) => t.isOnline ?? false)
                            .toList(),
                        emptyTitle: 'لا يوجد معلمون متاحون حالياً',
                        emptySubtitle:
                            'يرجى المحاولة لاحقاً أو استكشاف جميع المعلمين',
                      ),
                      TeacherListView(
                        teachers: listToShow
                            .where(
                              (t) => cubit.isFavorite(
                                t.id ?? 0,
                              ),
                            )
                            .toList(),
                        emptyTitle: 'قائمة المفضلة فارغة',
                        emptySubtitle:
                            'أضف بعض المعلمين إلى مفضلتك للوصول إليهم بسرعة',
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    final cubit = context.read<TeacherCubit>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const FilterBottomSheet()),
    );
  }
}

// ─── Filter Bottom Sheet ──────────────────────────────────────────────────────

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  String? selectedNationality;
  String? selectedLanguage;
  String? selectedStatus;
  String? selectedRiwaya;
  int? selectedSpecialtyId;
  double? selectedRating;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<TeacherCubit>();
    selectedNationality = cubit.currentNationality;
    selectedLanguage = cubit.currentLanguage;
    selectedStatus = cubit.currentStatus;
    selectedRiwaya = cubit.currentRiwaya;
    selectedSpecialtyId = cubit.currentSpecialtyId;
    selectedRating = cubit.currentRating;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        children: [
          const FilterSheetHeader(),
          Divider(color: AppColors.dividerColor),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              children: [
                _buildSection('الجنسية', [
                  'الكل',
                  'EG',
                  'SA',
                  'SY',
                  'MA',
                ], (val) => selectedNationality = val),
                _buildSection('لغة المعلم', [
                  'الكل',
                  'arabic',
                  'english',
                  'french',
                ], (val) => selectedLanguage = val),
                _buildSection('حالة المعلم', [
                  'الكل',
                  'online',
                  'offline',
                ], (val) => selectedStatus = val),
                _buildSection('الرواية', [
                  'الكل',
                  'حفص',
                  'ورش',
                  'قالون',
                ], (val) => selectedRiwaya = val),
                _buildSection(
                  'التقييم',
                  ['الكل', '4.5', '4.0', '3.0'],
                  (val) => selectedRating = val == 'الكل'
                      ? null
                      : double.tryParse(val),
                ),
              ],
            ),
          ),
          FilterSheetActions(
            onReset: () {
              context.read<TeacherCubit>().clearFilters();
              Navigator.pop(context);
            },
            onApply: () {
              context.read<TeacherCubit>().updateFilters(
                nationality: selectedNationality == 'الكل'
                    ? null
                    : selectedNationality,
                language: selectedLanguage == 'الكل' ? null : selectedLanguage,
                status: selectedStatus == 'الكل' ? null : selectedStatus,
                riwaya: selectedRiwaya == 'الكل' ? null : selectedRiwaya,
                rating: selectedRating,
              );
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    String title,
    List<String> options,
    Function(String) onSelected,
  ) {
    String currentSelection;
    if (title == 'الجنسية') {
      currentSelection = selectedNationality ?? 'الكل';
    } else if (title == 'لغة المعلم') {
      currentSelection = selectedLanguage ?? 'الكل';
    } else if (title == 'حالة المعلم') {
      currentSelection = selectedStatus ?? 'الكل';
    } else if (title == 'الرواية') {
      currentSelection = selectedRiwaya ?? 'الكل';
    } else if (title == 'التقييم') {
      currentSelection = (selectedRating?.toString() ?? 'الكل');
    } else {
      currentSelection = 'الكل';
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.titleSmall.copyWith(fontSize: 16.sp),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: options
                .map(
                  (opt) => FilterChipWidget(
                    label: opt,
                    isSelected: opt == currentSelection,
                    onTap: () => setState(() => onSelected(opt)),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class FilterSheetHeader extends StatelessWidget {
  const FilterSheetHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 12.h),
        Container(
          width: 40.w,
          height: 4.h,
          decoration: BoxDecoration(
            color: AppColors.dividerColor,
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'تصفية البحث',
                style: AppTextStyles.titleSmall.copyWith(fontSize: 18.sp),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('إلغاء', style: AppTextStyles.error),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class FilterChipWidget extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const FilterChipWidget({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor : AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected ? AppColors.primaryColor : AppColors.borderColor,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            fontSize: 12.sp,
            color: isSelected
                ? AppColors.textOnPrimary
                : AppColors.textPrimaryColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class FilterSheetActions extends StatelessWidget {
  final VoidCallback onReset;
  final VoidCallback onApply;

  const FilterSheetActions({
    super.key,
    required this.onReset,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onReset,
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                side: const BorderSide(color: AppColors.primaryColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'إعادة تعيين',
                style: AppTextStyles.buttonSmall.copyWith(
                  color: AppColors.primaryColor,
                ),
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: onApply,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text('تطبيق الفلتر', style: AppTextStyles.buttonSmall),
            ),
          ),
        ],
      ),
    );
  }
}
