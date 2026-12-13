import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/helpers/app_review_helper.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/features/teacher/data/models/rate_teacher_request.dart';
import 'package:wrattel/features/teacher/logic/teacher_rating_cubit.dart';

class RatingDialog extends StatefulWidget {
  final int teacherId;
  final String teacherName;
  final String? teacherAvatar;
  final int targetId;
  final String targetType;

  const RatingDialog({
    super.key,
    required this.teacherId,
    required this.teacherName,
    this.teacherAvatar,
    required this.targetId,
    required this.targetType,
  });

  @override
  State<RatingDialog> createState() => _RatingDialogState();

  static Future<void> show(
    BuildContext context, {
    required int teacherId,
    required String teacherName,
    String? teacherAvatar,
    required int targetId,
    required String targetType,
    required TeacherRatingCubit ratingCubit,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider.value(
        value: ratingCubit,
        child: RatingDialog(
          teacherId: teacherId,
          teacherName: teacherName,
          teacherAvatar: teacherAvatar,
          targetId: targetId,
          targetType: targetType,
        ),
      ),
    );
  }
}

class _RatingDialogState extends State<RatingDialog> {
  int _rating = 0;
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Center(
        // Keyboard-aware: shift dialog up when keyboard appears
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            width: 0.85.sw,
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: BlocListener<TeacherRatingCubit, TeacherRatingState>(
                listener: (context, state) {
                  if (state is TeacherRatingSuccess) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.response.message ?? 'تم تقييم المعلم بنجاح'),
                        backgroundColor: AppColors.primaryColor,
                      ),
                    );
                    AppReviewHelper.recordCompletedSession();
                    AppReviewHelper.maybeRequestReview(teacherRating: _rating);
                    Navigator.of(context).pop();
                  } else if (state is TeacherRatingError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.error.getErrorMessage()),
                        backgroundColor: AppColors.errorColor,
                      ),
                    );
                  }
                },
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Text(
                    'تقييم المعلم',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryColor,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  
                  // Teacher Info
                  if (widget.teacherAvatar != null)
                    CircleAvatar(
                      radius: 40.r,
                      backgroundImage: CachedNetworkImageProvider(widget.teacherAvatar!),
                      backgroundColor: AppColors.lightMint,
                    )
                  else
                    CircleAvatar(
                      radius: 40.r,
                      backgroundColor: AppColors.lightMint,
                      child: Icon(Icons.person_rounded, size: 40.sp, color: AppColors.primaryColor),
                    ),
                  SizedBox(height: 12.h),
                  Text(
                    widget.teacherName,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimaryColor,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'كيف كانت تجربتك مع المعلم؟',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.textSecondaryColor,
                    ),
                  ),
                  
                  SizedBox(height: 24.h),
                  
                  // Star Rating
                  _buildStarRating(),
                  
                  SizedBox(height: 24.h),
                  
                  // Comment TextField
                  TextField(
                    controller: _commentController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'أضف تعليقك هنا (اختياري)',
                      hintStyle: TextStyle(fontSize: 13.sp, color: Colors.grey[400]),
                      filled: true,
                      fillColor: Colors.grey[50],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.all(16.w),
                    ),
                  ),
                  
                  SizedBox(height: 30.h),
                  
                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            'إلغاء',
                            style: TextStyle(
                              fontSize: 15.sp,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        flex: 2,
                        child: BlocBuilder<TeacherRatingCubit, TeacherRatingState>(
                          builder: (context, state) {
                            final isLoading = state is TeacherRatingLoading;
                            return ElevatedButton(
                              onPressed: isLoading || _rating == 0
                                  ? null
                                  : () {
                                      final request = RateTeacherRequest(
                                        teacherId: widget.teacherId,
                                        rating: _rating,
                                        targetId: widget.targetId,
                                        targetType: widget.targetType,
                                        comment: _commentController.text.trim().isEmpty
                                            ? null
                                            : _commentController.text.trim(),
                                      );
                                      context.read<TeacherRatingCubit>().rateTeacher(request);
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryColor,
                                disabledBackgroundColor: AppColors.primaryColor.withValues(alpha: 0.5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                elevation: 0,
                              ),
                              child: isLoading
                                  ? SizedBox(
                                      height: 20.h,
                                      width: 20.h,
                                      child: const CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'إرسال التقييم',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStarRating() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final starIndex = index + 1;
        final isSelected = starIndex <= _rating;
        return GestureDetector(
          onTap: () => setState(() => _rating = starIndex),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Icon(
              isSelected ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 40.sp,
              color: isSelected ? Colors.amber : Colors.grey[300],
            ),
          ),
        );
      }),
    );
  }
}
