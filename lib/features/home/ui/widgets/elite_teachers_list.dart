import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/home/ui/widgets/teacher_item_card.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';

class EliteTeachersList extends StatelessWidget {
  final List<TeacherModelPublic> teachers;
  const EliteTeachersList({super.key, required this.teachers});

  @override
  Widget build(BuildContext context) {
    if (teachers.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 2.0.h),
      child: SizedBox(
        height: 95.h,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: List.generate(teachers.length, (index) {
              return TeacherItemCard(teacher: teachers[index]);
            }),
          ),
        ),
      ),
    );
  }
}
