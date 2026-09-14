import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wrattel/features/quran_reader/logic/quran_cubit.dart';
import 'package:wrattel/features/quran_reader/logic/quran_state.dart';

import '../../../../core/constants/quran_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/quran_data.dart';

class QuranNavigationSheet extends StatefulWidget {
  final Function(int) onPageSelected;

  const QuranNavigationSheet({super.key, required this.onPageSelected});

  @override
  State<QuranNavigationSheet> createState() => _QuranNavigationSheetState();
}

class _QuranNavigationSheetState extends State<QuranNavigationSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _searchQuery = '');
        _searchController.clear();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.88.sh,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      child: Padding(
        // Fix: previously a hardcoded bottom padding (60.h) was used which caused
        // the keyboard to cover the search field when the user taps on it.
        // Now viewInsets.bottom dynamically tracks the keyboard height, so the
        // sheet content pushes up exactly as much as needed.
        // The sheet is opened with isScrollControlled: true to allow resizing.
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          children: [
            _buildHeader(),
            _buildTabBar(),
            _buildSearchField(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildSurahList(context),
                  _buildJuzList(context),
                  _buildHizbList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 10.h),
      child: Column(
        children: [
          // Handle
          Container(
            width: 36.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Text(
                'فهرس القرآن الكريم',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w800,
                  fontSize: 17.sp,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.close_rounded, size: 16.sp, color: Colors.grey.shade600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Container(
        height: 40.h,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(10.r),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey.shade600,
          dividerColor: Colors.transparent,
          labelStyle: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 13.sp),
          unselectedLabelStyle: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600, fontSize: 13.sp),
          tabs: const [
            Tab(text: 'السور'),
            Tab(text: 'الأجزاء'),
            Tab(text: 'الأحزاب'),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    final hints = ['ابحث في السور...', 'ابحث في الأجزاء...', 'ابحث في الأحزاب...'];
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 8.h),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _searchQuery = v.trim()),
        style: TextStyle(fontFamily: 'Cairo', fontSize: 14.sp),
        decoration: InputDecoration(
          hintText: hints[_tabController.index],
          hintStyle: TextStyle(fontFamily: 'Cairo', color: Colors.grey.shade400, fontSize: 13.sp),
          prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade400, size: 20.sp),
          suffixIcon: _searchQuery.isNotEmpty
              ? GestureDetector(
                  onTap: () => setState(() {
                    _searchQuery = '';
                    _searchController.clear();
                  }),
                  child: Icon(Icons.close_rounded, color: Colors.grey.shade400, size: 18.sp),
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.r),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.r),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.r),
            borderSide: BorderSide(color: AppColors.primaryColor, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildSurahList(BuildContext context) {
    final state = context.read<QuranCubit>().state;
    final List<SurahModel> surahs = state is QuranLoaded ? state.metadata.surahs : [];
    final q = _searchQuery.toLowerCase();
    final filtered = q.isEmpty
        ? surahs
        : surahs.where((s) =>
            s.name.contains(q) ||
            s.nameEn.toLowerCase().contains(q) ||
            s.number.toString() == q).toList();

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade100, indent: 60.w),
      itemBuilder: (_, i) => _buildNavTile(
        index: filtered[i].number,
        title: filtered[i].name,
        subtitle: filtered[i].nameEn,
        trailing: 'ص ${filtered[i].startPage}',
        onTap: () => widget.onPageSelected(filtered[i].startPage),
      ),
    );
  }

  Widget _buildJuzList(BuildContext context) {
    final state = context.read<QuranCubit>().state;
    final List<JuzModel> juzs = state is QuranLoaded ? state.metadata.juzs : [];
    final q = _searchQuery;
    final filtered = q.isEmpty
        ? juzs
        : juzs.where((j) => j.name.contains(q) || j.number.toString() == q).toList();

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade100, indent: 60.w),
      itemBuilder: (_, i) => _buildNavTile(
        index: filtered[i].number,
        title: filtered[i].name,
        trailing: 'ص ${filtered[i].startPage}',
        onTap: () => widget.onPageSelected(filtered[i].startPage),
      ),
    );
  }

  Widget _buildHizbList() {
    final q = _searchQuery;
    final all = List.generate(QuranConstants.hizbPages.length, (i) => i + 1);
    final filtered = q.isEmpty
        ? all
        : all.where((h) => 'الحزب $h'.contains(q) || '$h' == q).toList();

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade100, indent: 60.w),
      itemBuilder: (_, i) => _buildNavTile(
        index: filtered[i],
        title: 'الحزب ${filtered[i]}',
        trailing: 'ص ${QuranConstants.hizbPages[filtered[i] - 1]}',
        onTap: () => widget.onPageSelected(QuranConstants.hizbPages[filtered[i] - 1]),
      ),
    );
  }

  Widget _buildNavTile({
    required int index,
    required String title,
    String? subtitle,
    required String trailing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      leading: Container(
        width: 40.w,
        height: 40.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Text(
          '$index',
          style: TextStyle(
            color: AppColors.primaryColor,
            fontWeight: FontWeight.w800,
            fontSize: 13.sp,
            fontFamily: 'Cairo',
          ),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 14.sp, color: const Color(0xFF1E293B)),
      ),
      subtitle: subtitle != null && subtitle.isNotEmpty
          ? Text(subtitle, style: TextStyle(fontFamily: 'Cairo', fontSize: 11.sp, color: Colors.grey.shade500))
          : null,
      trailing: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Text(trailing, style: TextStyle(fontFamily: 'Cairo', color: Colors.grey.shade600, fontSize: 11.sp, fontWeight: FontWeight.w600)),
      ),
      onTap: () {
        onTap();
        Navigator.pop(context);
      },
    );
  }
}