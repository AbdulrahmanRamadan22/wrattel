// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:percent_indicator/linear_percent_indicator.dart';
// import '../../../../core/theme/app_colors.dart';
// import '../../data/mock_subscriptions.dart';
// import '../my_track_dashboard_screen.dart';
// import 'track_details_sheet.dart';
// import '../../data/track_definitions.dart';

// class TrackSubscriptionsSheet extends StatelessWidget {
//   final TrackCategory trackCategory;
//   final List<TrackSubscription> subscriptions;

//   const TrackSubscriptionsSheet({
//     super.key,
//     required this.trackCategory,
//     required this.subscriptions,
//   });

//   static void show(BuildContext context, TrackCategory category, List<TrackSubscription> subs) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => TrackSubscriptionsSheet(
//         trackCategory: category,
//         subscriptions: subs,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(30.r),
//           topRight: Radius.circular(30.r),
//         ),
//       ),
//       padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Drag Handle
//           Container(
//             width: 40.w,
//             height: 4.h,
//             margin: EdgeInsets.only(bottom: 20.h),
//             decoration: BoxDecoration(
//               color: Colors.grey[300],
//               borderRadius: BorderRadius.circular(2.r),
//             ),
//           ),
          
//           // Header
//           Text(
//             'اشتراكاتك في ${trackCategory.title}',
//             style: TextStyle(
//               fontSize: 16.sp,
//               fontWeight: FontWeight.bold,
//               color: AppColors.textPrimaryColor,
//             ),
//           ),
//           SizedBox(height: 8.h),
//           Text(
//             'اختر الاشتراك الذي تود متابعته أو ابدأ اشتراكاً جديداً',
//             style: TextStyle(
//               fontSize: 12.sp,
//               color: AppColors.textSecondaryColor,
//             ),
//             textAlign: TextAlign.center,
//           ),
//           SizedBox(height: 24.h),

//           // Subscriptions List
//           ...subscriptions.map((sub) => _buildSubscriptionCard(context, sub)),

//           SizedBox(height: 16.h),

//           // Add New Subscription Button
//           Material(
//             color: Colors.transparent,
//             child: InkWell(
//               onTap: () {
//                 Navigator.pop(context); // Close selection sheet
//                 TrackDetailsSheet.show(context, trackCategory); // Open details/booking sheet
//               },
//               borderRadius: BorderRadius.circular(16.r),
//               child: Container(
//                 width: double.infinity,
//                 padding: EdgeInsets.symmetric(vertical: 16.h),
//                 decoration: BoxDecoration(
//                   border: Border.all(color: AppColors.primaryColor, width: 1.5),
//                   borderRadius: BorderRadius.circular(16.r),
//                   color: AppColors.primaryColor.withOpacity(0.05),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Icons.add_circle_outline_rounded, color: AppColors.primaryColor, size: 20.sp),
//                     SizedBox(width: 8.w),
//                     Text(
//                       'احجز مع شيخ جديد',
//                       style: TextStyle(
//                         fontSize: 14.sp,
//                         fontWeight: FontWeight.bold,
//                         color: AppColors.primaryColor,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           SizedBox(height: 20.h),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionCard(BuildContext context, TrackSubscription sub) {
//     return Container(
//       margin: EdgeInsets.only(bottom: 12.h),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16.r),
//         border: Border.all(color: Colors.grey.withOpacity(0.2)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: () {
//             Navigator.pop(context);
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => MyTrackDashboardScreen(trackCategory: trackCategory), 
//                 // In real app, pass subscription ID/Data here
//               ),
//             );
//           },
//           borderRadius: BorderRadius.circular(16.r),
//           child: Padding(
//             padding: EdgeInsets.all(16.w),
//             child: Row(
//               children: [
//                 // Sheikh Image
//                 Container(
//                   width: 50.w,
//                   height: 50.w,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     image: DecorationImage(
//                       image: NetworkImage(sub.sheikhImage),
//                       fit: BoxFit.cover,
//                     ),
//                     border: Border.all(color: AppColors.primaryColor.withOpacity(0.2)),
//                   ),
//                 ),
//                 SizedBox(width: 12.w),
                
//                 // Details
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         sub.sheikhName,
//                         style: TextStyle(
//                           fontSize: 13.sp,
//                           fontWeight: FontWeight.bold,
//                           color: AppColors.textPrimaryColor,
//                         ),
//                       ),
//                       SizedBox(height: 4.h),
//                       Text(
//                         sub.packageName,
//                         style: TextStyle(
//                           fontSize: 11.sp,
//                           color: AppColors.primaryColor,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                       SizedBox(height: 8.h),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: LinearPercentIndicator(
//                               lineHeight: 6.h,
//                               percent: sub.progress,
//                               padding: EdgeInsets.zero,
//                               barRadius: Radius.circular(3.r),
//                               backgroundColor: Colors.grey[100],
//                               progressColor: AppColors.successColor, // Different color for progress
//                               animation: true,
//                             ),
//                           ),
//                           SizedBox(width: 8.w),
//                           Text(
//                             '${(sub.progress * 100).toInt()}%',
//                             style: TextStyle(
//                               fontSize: 10.sp,
//                               fontWeight: FontWeight.bold,
//                               color: AppColors.textSecondaryColor,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
                
//                 SizedBox(width: 8.w),
//                 Icon(Icons.arrow_forward_ios_rounded, size: 16.sp, color: Colors.grey[400]),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
