// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../../../core/theme/app_colors.dart';
// import '../data/track_definitions.dart';
// import 'widgets/track_details_sheet.dart';
// import '../data/mock_subscriptions.dart';
// import 'widgets/track_subscriptions_sheet.dart';
// import 'my_track_dashboard_screen.dart';
// import 'widgets/track_exclusivity_alert.dart';

// class EducationalTracksScreen extends StatelessWidget {
//   const EducationalTracksScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: _buildAppBar(context),
//       body: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         child: Column(
//           children: [
//             _buildHeader(),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 20.w),
//               child: GridView.builder(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 2,
//                   mainAxisSpacing: 16.h,
//                   crossAxisSpacing: 16.w,
//                   childAspectRatio: 0.85,
//                 ),
//                 itemCount: TrackCategory.values.length,
//                 itemBuilder: (context, index) {
//                   final category = TrackCategory.values[index];
//                   return _buildTrackCard(context, category);
//                 },
//               ),
//             ),
//             SizedBox(height: 24.h),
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
//         'المسارات التعليمية',
//         style: TextStyle(
//           color: Colors.white,
//           fontSize: 18.sp,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//       leading: IconButton(
//         icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
//         onPressed: () => Navigator.pop(context),
//       ),
//       flexibleSpace: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               AppColors.primaryColor,
//               const Color(0xFF10B981),
//               const Color(0xFF059669),
//             ],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return Container(
//       margin: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
//       padding: EdgeInsets.all(20.w),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             AppColors.primaryColor.withOpacity(0.1),
//             const Color(0xFF10B981).withOpacity(0.05),
//           ],
//           begin: Alignment.topRight,
//           end: Alignment.bottomLeft,
//         ),
//         borderRadius: BorderRadius.circular(20.r),
//         border: Border.all(
//           color: AppColors.primaryColor.withOpacity(0.2),
//           width: 1,
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: EdgeInsets.all(12.w),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12.r),
//               boxShadow: [
//                 BoxShadow(
//                   color: AppColors.primaryColor.withOpacity(0.1),
//                   blurRadius: 8,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Icon(
//               Icons.school_rounded,
//               color: AppColors.primaryColor,
//               size: 32.sp,
//             ),
//           ),
//           SizedBox(width: 16.w),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'اختر مسارك التعليمي',
//                   style: TextStyle(
//                     fontSize: 16.sp,
//                     fontWeight: FontWeight.bold,
//                     color: AppColors.textPrimaryColor,
//                   ),
//                 ),
//                 SizedBox(height: 4.h),
//                 Text(
//                   'اختر المسار واحجز مع الشيخ المناسب',
//                   style: TextStyle(
//                     fontSize: 12.sp,
//                     color: AppColors.textSecondaryColor,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTrackCard(BuildContext context, TrackCategory category) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(24.r),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 20,
//             offset: const Offset(0, 8),
//             spreadRadius: 0,
//           ),
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//             spreadRadius: -2,
//           ),
//           BoxShadow(
//             color: Colors.white.withOpacity(0.5),
//             blurRadius: 1,
//             offset: const Offset(0, -1),
//             spreadRadius: 0,
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: () {
//             // Check Exclusivity Logic
//             bool hasOtherActiveTracks = mockSubscriptions.isNotEmpty;
//             bool isEnrolledInFoundation = mockSubscriptions.any((s) => s.packageName.contains('تأسيس')); // Mock indicator

//             if (category.isExclusive && hasOtherActiveTracks) {
//               TrackExclusivityAlert.show(context, ExclusivityScenario.joiningFoundationWhileInOthers);
//               return;
//             }

//             if (!category.isExclusive && isEnrolledInFoundation) {
//               TrackExclusivityAlert.show(context, ExclusivityScenario.joiningOthersWhileInFoundation);
//               return;
//             }

//             // Mock Data Logic for Navigation
//             List<TrackSubscription> trackSubs = [];
//             if (category == TrackCategory.memorization) {
//               trackSubs = mockSubscriptions;
//             } else if (category == TrackCategory.tajweed && mockSubscriptions.isNotEmpty) {
//               trackSubs = [mockSubscriptions.last];
//             } else if (category == TrackCategory.ijaza && mockSubscriptions.isNotEmpty) {
//               trackSubs = [mockSubscriptions.first];
//             }

//             if (trackSubs.isEmpty) {
//               TrackDetailsSheet.show(context, category);
//             } else if (trackSubs.length == 1) {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => MyTrackDashboardScreen(
//                     trackCategory: category,
//                   ),
//                 ),
//               );
//             } else {
//               TrackSubscriptionsSheet.show(context, category, trackSubs);
//             }
//           },
//           borderRadius: BorderRadius.circular(24.r),
//           child: Container(
//             padding: EdgeInsets.all(18.w),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(24.r),
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [Colors.white, Colors.grey.shade50],
//               ),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Container(
//                       width: 50.w, // Slightly reduced to save space
//                       height: 50.w,
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [category.backgroundColor, category.backgroundColor.withOpacity(0.7)],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(14.r),
//                       ),
//                       child: Icon(category.icon, color: category.color, size: 24.sp),
//                     ),
//                     Container(
//                       padding: EdgeInsets.all(5.w),
//                       decoration: BoxDecoration(
//                         color: category.isFixedTeacher
//                             ? AppColors.primaryColor.withOpacity(0.1)
//                             : Colors.orange.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(8.r),
//                       ),
//                       child: Icon(
//                         category.isFixedTeacher ? Icons.handshake_rounded : Icons.shuffle_rounded,
//                         size: 14.sp,
//                         color: category.isFixedTeacher ? AppColors.primaryColor : Colors.orange,
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 10.h),
//                 Text(
//                   category.title,
//                   style: TextStyle(
//                     fontSize: 13.sp,
//                     fontWeight: FontWeight.bold,
//                     color: AppColors.textPrimaryColor,
//                     height: 1.2,
//                   ),
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 SizedBox(height: 4.h),
//                 Expanded( // Use Expanded for description to take available middle space
//                   child: Text(
//                     category.description,
//                     style: TextStyle(
//                       fontSize: 9.sp,
//                       color: AppColors.textSecondaryColor,
//                       height: 1.2,
//                     ),
//                     maxLines: 3,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 SizedBox(height: 8.h),
//                 Row(
//                   children: [
//                     Icon(
//                       Icons.arrow_forward_ios_rounded,
//                       color: AppColors.textSecondaryColor,
//                       size: 12.sp,
//                     ),
//                     SizedBox(width: 6.w),
//                     Flexible(
//                       child: Container(
//                         padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
//                         decoration: BoxDecoration(
//                           color: category.backgroundColor.withOpacity(0.5),
//                           borderRadius: BorderRadius.circular(6.r),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Icon(Icons.people_rounded, color: category.color, size: 10.sp),
//                             SizedBox(width: 4.w),
//                             Text(
//                               'شيوخ متاحين',
//                               style: TextStyle(
//                                 fontSize: 9.sp,
//                                 fontWeight: FontWeight.bold,
//                                 color: category.color,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

// }

// enum TrackType {
//   fixed,
//   flexible,
// }
