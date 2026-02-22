import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/home/ui/widgets/app_search_bar.dart';
import 'package:wrattel/features/home/ui/widgets/app_tab_bar.dart';
import 'package:wrattel/features/teacher/data/models/mock_data.dart';
import 'package:wrattel/features/teacher/ui/widgets/teacher_list_view.dart';

class TeachersScreen extends StatelessWidget {
  const TeachersScreen({super.key});

  static const _tabs = ['الكل', 'المتاحون', 'المفضلون'];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Column(
        children: [
          SizedBox(height: 10.h),

          AppTabBar(tabs: _tabs),
          AppSearchBar(
            hintText: 'ابحث عن معلم...',
            // onFilterTap: () => FilterBottomSheet.show(context),
          ),
          Expanded(
            child: TabBarView(
              children: [
                TeacherList(teachers: TeacherMockData.teachers),
                TeacherList(
                  teachers: TeacherMockData.teachers
                      .where((t) => t.isOnline)
                      .toList(),
                ),
                TeacherList(
                  teachers: TeacherMockData.teachers
                      .where((t) => t.isFavorite)
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
