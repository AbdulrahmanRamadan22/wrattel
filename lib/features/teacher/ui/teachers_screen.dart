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
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback? onLoadMore;
  final Future<void> Function()? onRefresh;

  const TeacherListView({
    super.key,
    required this.teachers,
    this.emptyTitle,
    this.emptySubtitle,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.onLoadMore,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (teachers.isEmpty) {
      return TeacherEmptyState(
        title: emptyTitle,
        subtitle: emptySubtitle,
        hasMore: hasMore,
        isLoadingMore: isLoadingMore,
        onLoadMore: onLoadMore,
        onRefresh: onRefresh,
      );
    }
    final int extraItemCount = (isLoadingMore || hasMore) ? 1 : 0;

    return RefreshIndicator(
      onRefresh: onRefresh ??
          () => context
              .read<TeacherCubit>()
              .getTeachers(isRefresh: true, showLoading: true),
      color: AppColors.primaryColor,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (hasMore &&
              !isLoadingMore &&
              onLoadMore != null &&
              notification.metrics.pixels >=
                  notification.metrics.maxScrollExtent - 200) {
            onLoadMore!();
          }
          return false;
        },
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(top: 4.h, bottom: 100.h),
          itemCount: teachers.length + extraItemCount,
          itemBuilder: (_, index) {
            if (index >= teachers.length) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: Center(
                  child: isLoadingMore
                      ? const CircularProgressIndicator(
                          color: AppColors.primaryColor,
                          strokeWidth: 2.5,
                        )
                      : OutlinedButton(
                          onPressed: onLoadMore,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.primaryColor,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 24.w,
                              vertical: 10.h,
                            ),
                          ),
                          child: Text(
                            'عرض المزيد',
                            style: AppTextStyles.buttonSmall.copyWith(
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ),
                ),
              );
            }
            final t = teachers[index];
            final cubit = context.read<TeacherCubit>();
            return TeacherCard(
              teacher: t,
              isFavorite: t.isFavorite ?? cubit.isFavorite(t.id ?? 0),
              onFavoriteToggle: () => cubit.toggleFavorite(t.id ?? 0),
            );
          },
        ),
      ),
    );
  }
}

class TeacherEmptyState extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback? onLoadMore;
  final Future<void> Function()? onRefresh;

  const TeacherEmptyState({
    super.key,
    this.title,
    this.subtitle,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.onLoadMore,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh ??
          () => context
              .read<TeacherCubit>()
              .getTeachers(isRefresh: true, showLoading: true),
      color: AppColors.primaryColor,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
              if (hasMore && onLoadMore != null)
                OutlinedButton(
                  onPressed: isLoadingMore ? null : onLoadMore,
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
                  child: isLoadingMore
                      ? SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: const CircularProgressIndicator(
                            color: AppColors.primaryColor,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'تحميل المزيد من المعلمين',
                          style: AppTextStyles.buttonSmall.copyWith(
                            color: AppColors.primaryColor,
                          ),
                        ),
                )
              else
                OutlinedButton(
                  onPressed: onRefresh != null
                      ? () => onRefresh!()
                      : () => context
                          .read<TeacherCubit>()
                          .getTeachers(isRefresh: true, showLoading: true),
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

class TeachersScreen extends StatefulWidget {
  const TeachersScreen({super.key});

  @override
  State<TeachersScreen> createState() => _TeachersScreenState();
}

class _TeachersScreenState extends State<TeachersScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    context.read<TeacherCubit>().enterTeachersScreen();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(_onTabChanged);
    _searchController = TextEditingController(
      text: context.read<TeacherCubit>().currentName ?? '',
    );
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging && mounted) {
      context.read<TeacherCubit>().setActiveTab(_tabController.index);
    }
  }

  @override
  void dispose() {
    context.read<TeacherCubit>().leaveTeachersScreen();
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppTabBar(
          tabs: const ['الكل', 'المتاحون', 'المفضلون'],
          controller: _tabController,
        ),
        AppSearchBar(
          hintText: 'ابحث عن معلم...',
          controller: _searchController,
          onChanged: (val) =>
              context.read<TeacherCubit>().updateFilters(name: val),
          onFilterTap: () => _showFilterBottomSheet(context),
        ),
        Expanded(
          child: BlocConsumer<TeacherCubit, TeacherState>(
            listenWhen: (_, current) => current is TeacherRefreshFailure,
            listener: (context, state) {
              if (state is TeacherRefreshFailure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.errorHandler.getErrorMessage(),
                      style: const TextStyle(fontFamily: 'Cairo'),
                    ),
                    backgroundColor: AppColors.errorColor,
                  ),
                );
              }
            },
            buildWhen: (_, current) =>
                current is TeacherInitial ||
                current is TeacherLoading ||
                current is TeacherSuccess ||
                current is TeacherError,
            builder: (context, state) {
              final cubit = context.read<TeacherCubit>();
              final hasLoadedOnce = cubit.allTeachers.isNotEmpty || cubit.isLoaded;

              if (state is TeacherLoading && !hasLoadedOnce) {
                return const TeacherShimmer();
              } else if (state is TeacherError && !hasLoadedOnce) {
                return ErrorState(
                  message: state.errorHandler.getErrorMessage(),
                  onRetry: () => cubit.getTeachers(
                    isRefresh: true,
                    showLoading: true,
                  ),
                );
              }

              final listToShow =
                  state is TeacherSuccess ? state.teachers : cubit.filteredTeachers;
              final bool hasMore =
                  state is TeacherSuccess ? state.hasMore : cubit.hasMore;
              final bool isLoadingMore =
                  state is TeacherSuccess ? state.isLoadingMore : cubit.isLoadingMore;
              final onlineList = state is TeacherSuccess
                  ? state.onlineTeachers
                  : cubit.onlineTeachers.where((t) => t.isOnline ?? false).toList();
              final bool onlineHasMore =
                  state is TeacherSuccess ? state.onlineHasMore : cubit.onlineHasMore;
              final bool isLoadingMoreOnline = state is TeacherSuccess
                  ? state.isLoadingMoreOnline
                  : cubit.isLoadingMoreOnline;
              final favoriteList = state is TeacherSuccess
                  ? state.favoriteTeachers
                  : cubit.favoriteTeachers;
              final bool favoritesHasMore = state is TeacherSuccess
                  ? state.favoritesHasMore
                  : cubit.favoritesHasMore;
              final bool isLoadingMoreFavorites = state is TeacherSuccess
                  ? state.isLoadingMoreFavorites
                  : cubit.isLoadingMoreFavorites;

              return Stack(
                children: [
                  TabBarView(
                    key: const PageStorageKey('teachers_tab_view'),
                    controller: _tabController,
                    children: [
                      TeacherListView(
                        key: const PageStorageKey('teachers_list_all'),
                        teachers: listToShow,
                        hasMore: hasMore,
                        isLoadingMore: isLoadingMore,
                        onLoadMore: cubit.loadMoreTeachers,
                      ),
                      TeacherListView(
                        key: const PageStorageKey('teachers_list_online'),
                        teachers: onlineList,
                        hasMore: onlineHasMore,
                        isLoadingMore: isLoadingMoreOnline,
                        onLoadMore: cubit.loadMoreOnlineTeachers,
                        onRefresh: () => cubit.getOnlineTeachers(
                          isRefresh: true,
                          showLoading: true,
                        ),
                        emptyTitle: 'لا يوجد معلمون متاحون حالياً',
                        emptySubtitle:
                            'يرجى المحاولة لاحقاً أو استكشاف جميع المعلمين',
                      ),
                      TeacherListView(
                        key: const PageStorageKey('teachers_list_favorites'),
                        teachers: favoriteList,
                        hasMore: favoritesHasMore,
                        isLoadingMore: isLoadingMoreFavorites,
                        onLoadMore: cubit.loadMoreFavorites,
                        onRefresh: () => cubit.getFavorites(
                          isRefresh: true,
                          showLoading: true,
                        ),
                        emptyTitle: 'قائمة المفضلة فارغة',
                        emptySubtitle:
                            'أضف بعض المعلمين إلى مفضلتك للوصول إليهم بسرعة',
                      ),
                    ],
                  ),
                  if (state is TeacherLoading)
                    const Positioned.fill(
                      child: ColoredBox(
                        color: Colors.white,
                        child: TeacherShimmer(),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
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
          onResetSearch: () => _searchController.clear(),
        ),
      ),
    );
  }
}

// ─── Filter Bottom Sheet ──────────────────────────────────────────────────────

typedef TeacherFilterApplyCallback = void Function({
  String? nationality,
  String? language,
  String? status,
  String? riwaya,
  double? rating,
});

class FilterBottomSheet extends StatefulWidget {
  final VoidCallback? onResetSearch;
  final String? initialNationality;
  final String? initialLanguage;
  final String? initialStatus;
  final String? initialRiwaya;
  final double? initialRating;
  final TeacherFilterApplyCallback? onApplyFilters;
  final VoidCallback? onResetFilters;

  const FilterBottomSheet({
    super.key,
    this.onResetSearch,
    this.initialNationality,
    this.initialLanguage,
    this.initialStatus,
    this.initialRiwaya,
    this.initialRating,
    this.onApplyFilters,
    this.onResetFilters,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  static const Map<String, String> _nationalityLabels = {
    'EG': 'مصر',
    'SA': 'السعودية',
    'SY': 'سوريا',
    'MA': 'المغرب',
  };

  static const Map<String, String> _languageLabels = {
    'arabic': 'العربية',
    'english': 'الإنجليزية',
    'french': 'الفرنسية',
  };

  static const Map<String, String> _statusLabels = {
    'online': 'متصل',
    'offline': 'غير متصل',
  };

  String? selectedNationality;
  String? selectedLanguage;
  String? selectedStatus;
  String? selectedRiwaya;
  int? selectedSpecialtyId;
  double? selectedRating;

  @override
  void initState() {
    super.initState();
    if (widget.onApplyFilters != null) {
      selectedNationality = widget.initialNationality;
      selectedLanguage = widget.initialLanguage;
      selectedStatus = widget.initialStatus;
      selectedRiwaya = widget.initialRiwaya;
      selectedRating = widget.initialRating;
    } else {
      final cubit = context.read<TeacherCubit>();
      selectedNationality = cubit.currentNationality;
      selectedLanguage = cubit.currentLanguage;
      selectedStatus = cubit.currentStatus;
      selectedRiwaya = cubit.currentRiwaya;
      selectedSpecialtyId = cubit.currentSpecialtyId;
      selectedRating = cubit.currentRating;
    }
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
                _buildSection(
                  'الجنسية',
                  ['الكل', 'EG', 'SA', 'SY', 'MA'],
                  (val) => selectedNationality = val,
                  labelMap: _nationalityLabels,
                ),
                _buildSection(
                  'لغة المعلم',
                  ['الكل', 'arabic', 'english', 'french'],
                  (val) => selectedLanguage = val,
                  labelMap: _languageLabels,
                ),
                _buildSection(
                  'حالة المعلم',
                  ['الكل', 'online', 'offline'],
                  (val) => selectedStatus = val,
                  labelMap: _statusLabels,
                ),
                _buildSection(
                  'الرواية',
                  ['الكل', 'حفص', 'ورش', 'قالون'],
                  (val) => selectedRiwaya = val,
                ),
                _buildSection(
                  'التقييم',
                  ['الكل', '4.5', '4.0', '3.0'],
                  (val) => selectedRating =
                      val == 'الكل' ? null : double.tryParse(val),
                ),
              ],
            ),
          ),
          FilterSheetActions(
            onReset: () {
              widget.onResetSearch?.call();
              if (widget.onResetFilters != null) {
                widget.onResetFilters!();
              } else {
                context.read<TeacherCubit>().clearFilters();
              }
              Navigator.pop(context);
            },
            onApply: () {
              if (widget.onApplyFilters != null) {
                widget.onApplyFilters!(
                  nationality: selectedNationality ?? 'الكل',
                  language: selectedLanguage ?? 'الكل',
                  status: selectedStatus ?? 'الكل',
                  riwaya: selectedRiwaya ?? 'الكل',
                  rating: selectedRating ?? 0,
                );
              } else {
                context.read<TeacherCubit>().updateFilters(
                      nationality: selectedNationality ?? 'الكل',
                      language: selectedLanguage ?? 'الكل',
                      status: selectedStatus ?? 'الكل',
                      riwaya: selectedRiwaya ?? 'الكل',
                      rating: selectedRating ?? 0,
                    );
              }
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
    Function(String) onSelected, {
    Map<String, String>? labelMap,
  }) {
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
                    label: labelMap?[opt] ?? opt,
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
