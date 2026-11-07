import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/quran_reader/data/repo/quran_repository.dart';
import 'package:wrattel/features/quran_reader/logic/quran_cubit.dart';
import 'package:wrattel/features/quran_reader/logic/quran_state.dart';
import 'package:wrattel/features/quran_reader/ui/widgets/quran_floating_controls.dart';
import 'package:wrattel/features/quran_reader/ui/widgets/quran_page_view.dart';

import '../../../../core/theme/app_colors.dart';
import 'widgets/quran_navigation_sheet.dart';

class QuranReaderScreen extends StatelessWidget {
  final int? initialPage;

  const QuranReaderScreen({super.key, this.initialPage});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          QuranCubit(QuranRepository())..loadMetadata(initialPage: initialPage),
      child: const _QuranReaderView(),
    );
  }
}

class _QuranReaderView extends StatefulWidget {
  const _QuranReaderView();

  @override
  State<_QuranReaderView> createState() => _QuranReaderViewState();
}

class _QuranReaderViewState extends State<_QuranReaderView> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    final cubit = context.read<QuranCubit>();
    final total = cubit.getTotalPages();
    if (page < 1 || page > total) return;
    _pageController.jumpToPage(page - 1);
    cubit.changePage(page);
  }

  /// Converts Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩) to Western digits then parses
  int? _parsePageNumber(String input) {
    final converted = input
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9')
        .trim();
    return int.tryParse(converted);
  }

  void _showNavigationSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<QuranCubit>(),
        child: QuranNavigationSheet(onPageSelected: _goToPage),
      ),
    );
  }

  void _showJumpToPageDialog(int totalPages) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Text(
          'ذهاب إلى صفحة',
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          autofocus: true,
          onSubmitted: (value) {
            final page = _parsePageNumber(value);
            if (page != null && page >= 1 && page <= totalPages) {
              _goToPage(page);
              Navigator.pop(dialogContext);
            }
          },
          decoration: InputDecoration(
            hintText: 'أدخل رقم الصفحة (1-$totalPages)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15.r),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'إلغاء',
              style: TextStyle(fontFamily: 'Cairo', color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            onPressed: () {
              final page = _parsePageNumber(controller.text);
              if (page != null && page >= 1 && page <= totalPages) {
                Navigator.pop(dialogContext);
                _goToPage(page);
              }
            },
            child: Text(
              'اذهب',
              style: TextStyle(fontFamily: 'Cairo', color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F2),
      body: BlocConsumer<QuranCubit, QuranState>(
        listener: (context, state) {
          if (state is QuranLoaded && !_pageController.hasClients) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_pageController.hasClients) {
                _pageController.jumpToPage(state.currentPage - 1);
              }
            });
          }
        },
        builder: (context, state) {
          if (state is QuranLoading || state is QuranInitial) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            );
          }

          if (state is QuranError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 60.sp,
                    color: Colors.red[300],
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    state.message,
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 16.sp),
                  ),
                  SizedBox(height: 20.h),
                  ElevatedButton(
                    onPressed: () => context.read<QuranCubit>().loadMetadata(),
                    child: Text(
                      'إعادة المحاولة',
                      style: TextStyle(fontFamily: 'Cairo'),
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is QuranLoaded) {
            final cubit = context.read<QuranCubit>();
            final totalPages = state.metadata.mushaf.totalPages;

            return Stack(
              children: [
                // 1. Page Content
                GestureDetector(
                  onTap: () => cubit.toggleControls(),
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: totalPages,
                    reverse: false,
                    onPageChanged: (index) => cubit.changePage(index + 1),
                    itemBuilder: (_, index) => QuranPageView(page: index + 1),
                  ),
                ),

                // 2. Floating AppBar
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  top: state.showControls ? 0 : -120.h,
                  left: 0,
                  right: 0,
                  child: QuranFloatingAppBar(
                    title: cubit.getCurrentPageTitle(state.currentPage),
                    onBackTap: () => Navigator.pop(context),
                    onTitleTap: _showNavigationSheet,
                  ),
                ),

                // 3. Floating Bottom Bar
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  bottom: state.showControls ? 20.h : -120.h,
                  left: 20.w,
                  right: 20.w,
                  child: QuranFloatingBottomBar(
                    currentPage: state.currentPage,
                    totalPages: totalPages,
                    onPrevious: () => _goToPage(state.currentPage - 1),
                    onNext: () => _goToPage(state.currentPage + 1),
                    onPageTap: () => _showJumpToPageDialog(totalPages),
                  ),
                ),

              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
