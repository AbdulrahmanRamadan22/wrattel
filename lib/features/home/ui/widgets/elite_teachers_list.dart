import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/features/home/logic/home_cubit.dart';
import 'package:wrattel/features/home/logic/home_state.dart';
import 'package:wrattel/features/home/ui/widgets/teacher_item_card.dart';
import '../../../../core/widgets/app_shimmer.dart';

class EliteTeachersList extends StatelessWidget {
  const EliteTeachersList({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 8.0.h),
      child: SizedBox(
        height: 100.h,
        child: ListView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          children: const [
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
      ),
    );
  }
}
