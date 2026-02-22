import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/home/ui/widgets/teacher_item_card.dart';

class EliteTeachersList extends StatelessWidget {
  const EliteTeachersList({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 105.h,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: EdgeInsets.only(bottom: 8.h),
        children: [
          TeacherItemCard(
            name: 'الشيخ عبد الرحمن السديس',
            status: 'مجاز بالعشر - متاح',
            rating: 4.9,
          ),
          TeacherItemCard(
            name: 'الشيخ ماهر المعيقلي',
            status: 'تجويد - متاح',
            rating: 4.8,
          ),
          TeacherItemCard(
            name: 'الشيخ ياسر الدوسري',
            status: 'قراءات - مشغول',
            rating: 5.0,
          ),
        ],
      ),
    );
  }
}
