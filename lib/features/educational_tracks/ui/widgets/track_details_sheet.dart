// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../../../../core/theme/app_colors.dart';

// enum TrackType {
//   fixed,
//   flexible,
// }

// class TrackDetailsSheet extends StatelessWidget {
//   final String title;
//   final String description;
//   final TrackType type;

//   const TrackDetailsSheet({
//     super.key,
//     required this.title,
//     required this.description,
//     required this.type,
//   });

//   static void show(BuildContext context, String title, String description) {
//     final type = _getTrackType(title);
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => TrackDetailsSheet(
//         title: title,
//         description: description,
//         type: type,
//       ),
//     );
//   }

//   static TrackType _getTrackType(String title) {
//     if (title.contains('التحفيظ') || title.contains('القراءات') || title.contains('التأسيس')) {
//       return TrackType.fixed;
//     }
//     return TrackType.flexible;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: MediaQuery.of(context).size.height * 0.75,
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
//       ),
//       child: Column(
//         children: [
//           // Handle Bar
//           SizedBox(height: 12.h),
//           Container(
//             width: 40.w,
//             height: 4.h,
//             decoration: BoxDecoration(
//               color: Colors.grey[300],
//               borderRadius: BorderRadius.circular(2.r),
//             ),
//           ),

//           Expanded(
//             child: CustomScrollView(
//               physics: const BouncingScrollPhysics(),
//               slivers: [
//                 SliverToBoxAdapter(
//                   child: Padding(
//                     padding: EdgeInsets.all(24.w),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Type Badge
//                         Container(
//                           padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
//                           decoration: BoxDecoration(
//                             color: type == TrackType.fixed
//                                 ? AppColors.primaryColor.withOpacity(0.1)
//                                 : Colors.orange.withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(8.r),
//                             border: Border.all(
//                               color: type == TrackType.fixed
//                                   ? AppColors.primaryColor
//                                   : Colors.orange,
//                               width: 1,
//                             ),
//                           ),
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Icon(
//                                 type == TrackType.fixed
//                                     ? Icons.handshake_rounded
//                                     : Icons.shuffle_rounded,
//                                 size: 16.sp,
//                                 color: type == TrackType.fixed
//                                     ? AppColors.primaryColor
//                                     : Colors.orange,
//                               ),
//                               SizedBox(width: 6.w),
//                               Text(
//                                 type == TrackType.fixed ? 'مسار التزام' : 'مسار مرن',
//                                 style: TextStyle(
//                                   fontSize: 12.sp,
//                                   fontWeight: FontWeight.bold,
//                                   color: type == TrackType.fixed
//                                       ? AppColors.primaryColor
//                                       : Colors.orange,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         SizedBox(height: 16.h),

//                         // Title
//                         Text(
//                           title,
//                           style: TextStyle(
//                             fontSize: 24.sp,
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.textPrimaryColor,
//                           ),
//                         ),
//                         SizedBox(height: 8.h),
//                         Text(
//                           description,
//                           style: TextStyle(
//                             fontSize: 14.sp,
//                             color: AppColors.textSecondaryColor,
//                             height: 1.5,
//                           ),
//                         ),

//                         SizedBox(height: 24.h),
//                         Divider(color: Colors.grey[200]),
//                         SizedBox(height: 24.h),

//                         // Track Info Grid
//                         Row(
//                           children: [
//                             Expanded(
//                               child: _buildInfoItem(
//                                 Icons.timer_outlined,
//                                 'المدة المتوقعة',
//                                 type == TrackType.fixed ? '3-6 أشهر' : 'مفتوح',
//                               ),
//                             ),
//                             Expanded(
//                               child: _buildInfoItem(
//                                 Icons.cases_outlined,
//                                 'نظام الحجز',
//                                 type == TrackType.fixed ? 'شيخ واحد' : 'أي شيخ',
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 16.h),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: _buildInfoItem(
//                                 Icons.school_outlined,
//                                 'الشهادة',
//                                 type == TrackType.fixed ? 'إجازة معتمدة' : 'شهادة حضور',
//                               ),
//                             ),
//                             Expanded(
//                               child: _buildInfoItem(
//                                 Icons.person_outline,
//                                 'المستوى',
//                                 'جميع المستويات',
//                               ),
//                             ),
//                           ],
//                         ),

//                         SizedBox(height: 24.h),

//                         // Important Note
//                         Container(
//                           padding: EdgeInsets.all(16.w),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFFFF7ED),
//                             borderRadius: BorderRadius.circular(12.r),
//                             border: Border.all(color: const Color(0xFFFFEDB8)),
//                           ),
//                           child: Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Icon(Icons.info_outline_rounded, color: Colors.orange, size: 20.sp),
//                               SizedBox(width: 12.w),
//                               Expanded(
//                                 child: Text(
//                                   type == TrackType.fixed
//                                       ? 'في مسار الالتزام، ستقوم باختيار شيخ واحد لإكمال المنهج معه بالكامل لضمان جودة الحفظ والمتابعة.'
//                                       : 'في المسار المرن، يمكنك الحجز مع أي شيخ متاح في الوقت الذي يناسبك، وسيتم تسجيل تقدمك في النظام.',
//                                   style: TextStyle(
//                                     fontSize: 12.sp,
//                                     color: const Color(0xFF9A3412),
//                                     height: 1.5,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),

//                         SizedBox(height: 32.h),

//                         // Action Button
//                         SizedBox(
//                           width: double.infinity,
//                           child: ElevatedButton(
//                             onPressed: () {
//                               Navigator.pop(context);
//                               // Navigate to teachers selection
//                             },
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: AppColors.primaryColor,
//                               padding: EdgeInsets.symmetric(vertical: 16.h),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(16.r),
//                               ),
//                               elevation: 4,
//                               shadowColor: AppColors.primaryColor.withOpacity(0.3),
//                             ),
//                             child: Text(
//                               type == TrackType.fixed ? 'اختيار الشيخ والمتابعة' : 'عرض الشيوخ المتاحين',
//                               style: TextStyle(
//                                 fontSize: 16.sp,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 24.h),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoItem(IconData icon, String label, String value) {
//     return Container(
//       margin: EdgeInsets.symmetric(horizontal: 4.w),
//       padding: EdgeInsets.all(12.w),
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(12.r),
//         border: Border.all(color: Colors.grey[200]!),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, size: 20.sp, color: AppColors.textSecondaryColor),
//           SizedBox(height: 8.h),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 11.sp,
//               color: AppColors.textSecondaryColor,
//             ),
//           ),
//           SizedBox(height: 4.h),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 13.sp,
//               fontWeight: FontWeight.bold,
//               color: AppColors.textPrimaryColor,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/track_definitions.dart';

class TrackDetailsSheet extends StatelessWidget {
  final TrackCategory category;

  const TrackDetailsSheet({
    super.key,
    required this.category,
  });

  static void show(BuildContext context, TrackCategory category) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TrackDetailsSheet(
        category: category,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
      ),
      child: Column(
        children: [
          // Handle Bar
          SizedBox(height: 12.h),
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),

          Expanded(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Type Badge
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: category.isFixedTeacher
                                ? AppColors.primaryColor.withOpacity(0.1)
                                : Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: category.isFixedTeacher
                                  ? AppColors.primaryColor
                                  : Colors.orange,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                category.isFixedTeacher
                                    ? Icons.handshake_rounded
                                    : Icons.shuffle_rounded,
                                size: 16.sp,
                                color: category.isFixedTeacher
                                    ? AppColors.primaryColor
                                    : Colors.orange,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                category.isFixedTeacher ? 'مسار التزام' : 'مسار مرن',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                  color: category.isFixedTeacher
                                      ? AppColors.primaryColor
                                      : Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),

                        // Title
                        Text(
                          category.title,
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimaryColor,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          category.description,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textSecondaryColor,
                            height: 1.5,
                          ),
                        ),

                        SizedBox(height: 24.h),
                        Divider(color: Colors.grey[200]),
                        SizedBox(height: 24.h),

                        // Track Info Grid
                        Row(
                          children: [
                            Expanded(
                              child: _buildInfoItem(
                                Icons.timer_outlined,
                                'المدة المتوقعة',
                                category.isFixedTeacher ? '3-6 أشهر' : 'مفتوح',
                              ),
                            ),
                            Expanded(
                              child: _buildInfoItem(
                                Icons.cases_outlined,
                                'نظام الحجز',
                                category.isFixedTeacher ? 'شيخ واحد' : 'أي شيخ',
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        Row(
                          children: [
                            Expanded(
                              child: _buildInfoItem(
                                Icons.school_outlined,
                                'الشهادة',
                                category.isFixedTeacher ? 'إجازة معتمدة' : 'شهادة حضور',
                              ),
                            ),
                            Expanded(
                              child: _buildInfoItem(
                                Icons.person_outline,
                                'المستوى',
                                'جميع المستويات',
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 24.h),

                        // Important Note
                        Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: const Color(0xFFFFEDB8)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.info_outline_rounded, color: Colors.orange, size: 20.sp),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(
                                  category.isFixedTeacher
                                      ? 'في مسار الالتزام، ستقوم باختيار شيخ واحد لإكمال المنهج معه بالكامل لضمان جودة الحفظ والمتابعة.'
                                      : 'في المسار المرن، يمكنك الحجز مع أي شيخ متاح في الوقت الذي يناسبك، وسيتم تسجيل تقدمك في النظام.',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: const Color(0xFF9A3412),
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 32.h),

                        // Action Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryColor,
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              elevation: 4,
                              shadowColor: AppColors.primaryColor.withOpacity(0.3),
                            ),
                            child: Text(
                              category.isFixedTeacher ? 'اختيار الشيخ والمتابعة' : 'عرض الشيوخ المتاحين',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20.sp, color: AppColors.textSecondaryColor),
          SizedBox(height: 8.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.textSecondaryColor,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

