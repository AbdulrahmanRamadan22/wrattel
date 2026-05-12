// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:percent_indicator/linear_percent_indicator.dart';
// import '../../../core/theme/app_colors.dart';
// import '../data/track_definitions.dart';
// import 'widgets/teacher_change_request_sheet.dart';

// class MyTrackDashboardScreen extends StatelessWidget {
//   final TrackCategory trackCategory;

//   const MyTrackDashboardScreen({super.key, required this.trackCategory});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF9FAFB),
//       appBar: _buildAppBar(context),
//       body: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         padding: EdgeInsets.all(20.w),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildProgressCard(context),
//             if (trackCategory.canImmediateCall) ...[
//                SizedBox(height: 16.h),
//                _buildCallNowAction(context),
//             ],
//             SizedBox(height: 20.h),
//             _buildNextSessionCard(),
//             SizedBox(height: 24.h),
//             Text(
//               'المهام المطلوبة',
//               style: TextStyle(
//                 fontSize: 16.sp,
//                 fontWeight: FontWeight.bold,
//                 color: AppColors.textPrimaryColor,
//               ),
//             ),
//             SizedBox(height: 12.h),
//             _buildTaskItem(
//               'مراجعة سورة البقرة (1-50)',
//               'مطلوب للتسميع في الحصة القادمة',
//               Icons.book_rounded,
//               false,
//             ),
//             _buildTaskItem(
//               'استماع لتلاوة الشيخ الحصري',
//               'ربع الحزب الأول',
//               Icons.headphones_rounded,
//               true,
//             ),
//              SizedBox(height: 24.h),
//             Text(
//               'إحصائياتك',
//               style: TextStyle(
//                 fontSize: 16.sp,
//                 fontWeight: FontWeight.bold,
//                 color: AppColors.textPrimaryColor,
//               ),
//             ),
//             SizedBox(height: 12.h),
//             Row(
//               children: [
//                 Expanded(
//                   child: _buildStatCard('الساعات المنجزة', '12', Icons.access_time_rounded, Colors.blue),
//                 ),
//                  SizedBox(width: 12.w),
//                 Expanded(
//                   child: _buildStatCard('الحصص المكتملة', '8', Icons.check_circle_outline, Colors.green),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   PreferredSizeWidget _buildAppBar(BuildContext context) {
//     return AppBar(
//       backgroundColor: Colors.transparent,
//       elevation: 0,
//       centerTitle: true,
//       title: Text(
//         trackCategory.title,
//         style: TextStyle(
//           color: AppColors.textPrimaryColor,
//           fontSize: 16.sp,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//       leading: IconButton(
//         icon: Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimaryColor, size: 20.sp),
//         onPressed: () => Navigator.pop(context),
//       ),
//       actions: [
//         IconButton(
//           icon: Icon(Icons.more_horiz_rounded, color: AppColors.textPrimaryColor),
//           onPressed: () {},
//         ),
//       ],
//     );
//   }

//   Widget _buildCallNowAction(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20.r),
//         border: Border.all(color: AppColors.primaryColor.withOpacity(0.3)),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.primaryColor.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: EdgeInsets.all(10.w),
//             decoration: BoxDecoration(
//               color: AppColors.primaryColor.withOpacity(0.1),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(Icons.phone_in_talk_rounded, color: AppColors.primaryColor, size: 24.sp),
//           ),
//           SizedBox(width: 16.w),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'اتصال فوري الآن',
//                   style: TextStyle(
//                     fontSize: 14.sp,
//                     fontWeight: FontWeight.bold,
//                     color: AppColors.textPrimaryColor,
//                   ),
//                 ),
//                 Text(
//                   'تحدث مع معلم متاح فورا للمراجعة',
//                   style: TextStyle(
//                     fontSize: 11.sp,
//                     color: AppColors.textSecondaryColor,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () {},
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.primaryColor,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
//               padding: EdgeInsets.symmetric(horizontal: 16.w),
//             ),
//             child: Text('اتصل الآن', style: TextStyle(fontSize: 12.sp, color: Colors.white, fontWeight: FontWeight.bold)),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildProgressCard(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(20.w),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20.r),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 16,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 50.w,
//                 height: 50.w,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   image: trackCategory.isFixedTeacher
//                       ? const DecorationImage(
//                           image: NetworkImage('https://randomuser.me/api/portraits/men/1.jpg'),
//                           fit: BoxFit.cover,
//                         )
//                       : null,
//                   color: trackCategory.isFixedTeacher ? null : AppColors.primaryColor.withOpacity(0.1),
//                   border: Border.all(color: AppColors.primaryColor.withOpacity(0.2)),
//                 ),
//                 child: trackCategory.isFixedTeacher
//                     ? null
//                     : Icon(Icons.psychology_alt_rounded, color: AppColors.primaryColor, size: 24.sp),
//               ),
//               SizedBox(width: 12.w),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       trackCategory.isFixedTeacher ? 'الشيخ عبد الرحمن السديس' : 'معلم متميز لكل حصة',
//                       style: TextStyle(
//                         fontSize: 14.sp,
//                         fontWeight: FontWeight.bold,
//                         color: AppColors.textPrimaryColor,
//                       ),
//                     ),
//                     SizedBox(height: 4.h),
//                     Text(
//                       trackCategory.isFixedTeacher ? 'معلم المسار الحالي' : 'يتم اختيار معلم مختلف لضمان المرونة',
//                       style: TextStyle(
//                         fontSize: 12.sp,
//                         color: AppColors.textSecondaryColor,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               TextButton(
//                 onPressed: () => _handleChangeTeacher(context),
//                 child: Text(
//                   'تغيير',
//                   style: TextStyle(
//                     fontSize: 12.sp,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.redAccent,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 20.h),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'التقدم العام',
//                 style: TextStyle(
//                   fontSize: 12.sp,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimaryColor,
//                 ),
//               ),
//               Text(
//                 '65%',
//                 style: TextStyle(
//                   fontSize: 12.sp,
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.primaryColor,
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 8.h),
//           LinearPercentIndicator(
//             lineHeight: 8.h,
//             percent: 0.65,
//             padding: EdgeInsets.zero,
//             barRadius: Radius.circular(4.r),
//             backgroundColor: Colors.grey[100],
//             progressColor: AppColors.primaryColor,
//             animation: true,
//           ),
//         ],
//       ),
//     );
//   }

//   void _handleChangeTeacher(BuildContext context) {
//     TeacherChangeRequestSheet.show(context, trackCategory);
//   }

//   Widget _buildNextSessionCard() {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(20.w),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             const Color(0xFF0D5C4D),
//             const Color(0xFF0D5C4D).withOpacity(0.9),
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(20.r),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'جلستك القادمة',
//                 style: TextStyle(
//                   color: Colors.white.withOpacity(0.9),
//                   fontSize: 12.sp,
//                 ),
//               ),
//               Container(
//                 padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(6.r),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(Icons.calendar_today_rounded, color: Colors.white, size: 12.sp),
//                     SizedBox(width: 4.w),
//                     Text(
//                       'غداً',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 10.sp,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 12.h),
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               Text(
//                 '05:30',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 32.sp,
//                   fontWeight: FontWeight.bold,
//                   height: 1,
//                 ),
//               ),
//               SizedBox(width: 4.w),
//               Padding(
//                 padding: EdgeInsets.only(bottom: 6.h),
//                 child: Text(
//                   'مساءً',
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.8),
//                     fontSize: 14.sp,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 20.h),
//           Row(
//             children: [
//               Expanded(
//                 child: ElevatedButton(
//                   onPressed: () {},
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.white,
//                     foregroundColor: const Color(0xFF0D5C4D),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
//                     padding: EdgeInsets.symmetric(vertical: 12.h),
//                   ),
//                   child: Text(
//                     'دخول الجلسة',
//                     style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
//                   ),
//                 ),
//               ),
//               SizedBox(width: 12.w),
//               OutlinedButton(
//                 onPressed: () {},
//                 style: OutlinedButton.styleFrom(
//                   foregroundColor: Colors.white,
//                   side: const BorderSide(color: Colors.white),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
//                   padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
//                 ),
//                 child: Text(
//                   'اعتذار',
//                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTaskItem(String title, String subtitle, IconData icon, bool isCompleted) {
//     return Container(
//       margin: EdgeInsets.only(bottom: 12.h),
//       padding: EdgeInsets.all(16.w),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16.r),
//         border: Border.all(color: Colors.grey.withOpacity(0.1)),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: EdgeInsets.all(10.w),
//             decoration: BoxDecoration(
//               color: isCompleted ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(12.r),
//             ),
//             child: Icon(
//               icon,
//               color: isCompleted ? Colors.green : Colors.orange,
//               size: 20.sp,
//             ),
//           ),
//           SizedBox(width: 12.w),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: 13.sp,
//                     fontWeight: FontWeight.bold,
//                     decoration: isCompleted ? TextDecoration.lineThrough : null,
//                     color: isCompleted ? Colors.grey : AppColors.textPrimaryColor,
//                   ),
//                 ),
//                 SizedBox(height: 4.h),
//                 Text(
//                   subtitle,
//                   style: TextStyle(
//                     fontSize: 11.sp,
//                     color: AppColors.textSecondaryColor,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           if (isCompleted)
//             Icon(Icons.check_circle_rounded, color: Colors.green, size: 24.sp)
//           else
//             Container(
//               width: 20.w,
//               height: 20.w,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 border: Border.all(color: Colors.grey[300]!, width: 2),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
  
//   Widget _buildStatCard(String label, String value, IconData icon, Color color) {
//     return Container(
//       padding: EdgeInsets.all(16.w),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16.r),
//          border: Border.all(color: Colors.grey.withOpacity(0.1)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: EdgeInsets.all(8.w),
//             decoration: BoxDecoration(
//                color: color.withOpacity(0.1),
//                shape: BoxShape.circle,
//             ),
//             child: Icon(icon, color: color, size: 20.sp),
//           ),
//           SizedBox(height: 12.h),
//           Text(
//             value,
//              style: TextStyle(
//               fontSize: 20.sp,
//               fontWeight: FontWeight.bold,
//               color: AppColors.textPrimaryColor,
//             ),
//           ),
//           SizedBox(height: 4.h),
//            Text(
//             label,
//              style: TextStyle(
//               fontSize: 11.sp,
//               color: AppColors.textSecondaryColor,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
