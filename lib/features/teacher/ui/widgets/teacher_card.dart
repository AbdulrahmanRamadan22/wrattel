import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/features/teacher/data/models/teacher_model.dart';
import 'package:wrattel/features/teacher/ui/widgets/bottom_row.dart';
import 'package:wrattel/features/teacher/ui/widgets/call_buttons.dart';
import 'package:wrattel/features/teacher/ui/widgets/top_row.dart';

import '../../../../core/routing/routes_name.dart';
import '../../../../core/theme/app_colors.dart';

class TeacherCard extends StatelessWidget {
  const TeacherCard({
    super.key,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.imageUrl,
    required this.nationality,
    required this.status,
    required this.statusText,
    required this.language,
    required this.riwaya,
    this.isOnline = false,
    this.isFavorite = false,
  });

  final String name;
  final String specialty;
  final double rating;
  final String imageUrl;
  final String nationality;
  final String status;
  final String statusText;
  final String language; // ✅
  final String riwaya; // ✅
  final bool isOnline;
  final bool isFavorite;

  Color get _statusColor => switch (status) {
    'active' => AppColors.successColor,
    'busy' => Colors.orange,
    _ => Colors.grey,
  };

  void _goToProfile(BuildContext context, {int initialTabIndex = 0}) {
    context.pushNamed(
      RoutesName.teacherProfileScreen,
      arguments: TeacherModel(
        name: name,
        specialty: specialty,
        rating: rating,
        imageUrl: imageUrl,
        nationality: nationality,
        status: status,
        statusText: statusText,
        isOnline: isOnline,
        isFavorite: isFavorite,
        language: language,
        riwaya: riwaya,
        lastSeen: status == 'offline' ? 'نشط منذ 5 دقائق' : null,
        initialTabIndex: initialTabIndex,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _goToProfile(context),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: AppColors.borderColor.withValues(alpha: 0.8),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          children: [
            TopRow(
              name: name,
              specialty: specialty,
              imageUrl: imageUrl,
              nationality: nationality,
              statusText: statusText,
              statusColor: _statusColor,
              isOnline: isOnline,
              isFavorite: isFavorite,
            ),
            SizedBox(height: 12.h),
            const CallButtons(),
            SizedBox(height: 12.h),
            BottomRow(
              rating: rating,
              onBook: () => _goToProfile(context, initialTabIndex: 1),
            ),
          ],
        ),
      ),
    );
  }
}
