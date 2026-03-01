// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:wrattel/features/teacher/data/models/teacher_model.dart';
// import 'package:wrattel/features/teacher/ui/widgets/teacher_card.dart';

// import '../../../../core/widgets/empty_state.dart';

// class TeacherList extends StatelessWidget {
//   const TeacherList({super.key, required this.teachers});

//   final List<TeacherModel> teachers;

//   @override
//   Widget build(BuildContext context) {
//     if (teachers.isEmpty) {
//       return const EmptyState(
//         title: 'لا يوجد معلمون',
//         subtitle: 'حاول تغيير الفلتر أو البحث بكلمة مختلفة',
//         icon: Icons.person_search_rounded,
//       );
//     }

//     return ListView.builder(
//       physics: const BouncingScrollPhysics(),
//       padding: EdgeInsets.only(top: 4.h, bottom: 100.h),
//       itemCount: teachers.length,
//       itemBuilder: (_, index) {
//         final t = teachers[index];
//         return TeacherCard(
//           name: t.name,
//           specialty: t.specialty,
//           rating: t.rating,
//           imageUrl: t.imageUrl,
//           isOnline: t.isOnline,
//           isFavorite: t.isFavorite,
//           nationality: t.nationality,
//           status: t.status,
//           statusText: t.statusText,
//           language: t.language,
//           riwaya: t.riwaya,
//         );
//       },
//     );
//   }
// }
