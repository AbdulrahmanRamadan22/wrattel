// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:intl/intl.dart' hide TextDirection;

// import '../../../../core/helpers/extensions.dart';
// import '../../../../core/theme/app_colors.dart';
// import '../../../../core/theme/app_text_styles.dart';
// import '../../../../core/widgets/app_button.dart';
// import '../data/models/package_plan.dart';

// /// Checkout screen for confirming and paying for a selected package.
// class PackageCheckoutScreen extends StatefulWidget {
//   const PackageCheckoutScreen({super.key, required this.package});

//   final PackagePlan package;

//   @override
//   State<PackageCheckoutScreen> createState() => _PackageCheckoutScreenState();
// }

// class _PackageCheckoutScreenState extends State<PackageCheckoutScreen> {
//   final _couponController = TextEditingController();

//   bool _isCouponApplied = false;
//   double _couponDiscount = 0.0;

//   // ─── Computed ──────────────────────────────────────────────────────────────

//   double get _subtotal => widget.package.localizedOriginalPrice
//   double get _total => (_subtotal - _couponDiscount).clamp(0, double.infinity);

//   // ─── Coupon ────────────────────────────────────────────────────────────────

//   void _applyCoupon() {
//     if (_couponController.text.trim().toUpperCase() == 'RATTEL25') {
//       setState(() {
//         _isCouponApplied = true;
//         _couponDiscount = _subtotal * 0.25;
//       });
//       _showSnackBar('تم تطبيق الكوبون بنجاح', isSuccess: true);
//     } else {
//       _showSnackBar('كود الخصم غير صحيح', isSuccess: false);
//     }
//   }

//   void _removeCoupon() {
//     setState(() {
//       _isCouponApplied = false;
//       _couponDiscount = 0.0;
//       _couponController.clear();
//     });
//   }

//   void _showSnackBar(String message, {required bool isSuccess}) {
//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(
//         SnackBar(
//           content: Row(
//             children: [
//               Icon(
//                 isSuccess ? Icons.check_circle_rounded : Icons.error_rounded,
//                 color: Colors.white,
//                 size: 18.sp,
//               ),
//               SizedBox(width: 10.w),
//               Text(
//                 message,
//                 style: AppTextStyles.bodySmall.copyWith(color: Colors.white),
//               ),
//             ],
//           ),
//           backgroundColor:
//               isSuccess ? AppColors.successColor : AppColors.errorColor,
//           behavior: SnackBarBehavior.floating,
//           margin: EdgeInsets.all(16.w),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12.r),
//           ),
//           duration: const Duration(seconds: 3),
//         ),
//       );
//   }

//   String _formatPrice(double amount) {
//     final formatted = NumberFormat('#,###').format(amount);
//     return '$formatted ${widget.package.currencyCode.localizeCurrency}';
//   }

//   @override
//   void dispose() {
//     _couponController.dispose();
//     super.dispose();
//   }

//   // ─── Build ─────────────────────────────────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         backgroundColor: AppColors.backgroundColor,
//         appBar: _CheckoutAppBar(),
//         body: Column(
//           children: [
//             Expanded(
//               child: SingleChildScrollView(
//                 physics: const BouncingScrollPhysics(),
//                 padding:
//                     EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
//                 child: Column(
//                   children: [
//                     _PackageSummaryCard(package: widget.package),
//                     SizedBox(height: 16.h),
//                     _CouponField(
//                       controller: _couponController,
//                       isApplied: _isCouponApplied,
//                       onApply: _applyCoupon,
//                       onRemove: _removeCoupon,
//                     ),
//                     SizedBox(height: 16.h),
//                     _ReceiptCard(
//                       subtotal: _subtotal,
//                       couponDiscount: _couponDiscount,
//                       total: _total,
//                       formatPrice: _formatPrice,
//                       currencyLabel:
//                           widget.package.currencyCode.localizeCurrency,
//                     ),
//                     SizedBox(height: 24.h),
//                   ],
//                 ),
//               ),
//             ),
//             _CheckoutFooter(),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ─── AppBar ───────────────────────────────────────────────────────────────────

// class _CheckoutAppBar extends StatelessWidget implements PreferredSizeWidget {
//   const _CheckoutAppBar();

//   @override
//   Size get preferredSize => const Size.fromHeight(kToolbarHeight);

//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       backgroundColor: AppColors.surfaceColor,
//       elevation: 0,
//       centerTitle: true,
//       systemOverlayStyle: SystemUiOverlayStyle.dark,
//       title: Text(
//         'إتمام الاشتراك',
//         style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w900),
//       ),
//       // In RTL, leading is on the right — use automaticallyImplyLeading
//       leading: IconButton(
//         icon: Icon(
//           Icons.arrow_back_ios_new_rounded,
//           color: AppColors.textPrimaryColor,
//           size: 18.sp,
//         ),
//         onPressed: () => Navigator.pop(context),
//       ),
//       bottom: PreferredSize(
//         preferredSize: const Size.fromHeight(1),
//         child: Divider(height: 1, color: AppColors.dividerColor),
//       ),
//     );
//   }
// }

// // ─── Package Summary Card ─────────────────────────────────────────────────────

// class _PackageSummaryCard extends StatelessWidget {
//   const _PackageSummaryCard({required this.package});

//   final PackagePlan package;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(20.w),
//       decoration: BoxDecoration(
//         color: AppColors.surfaceColor,
//         borderRadius: BorderRadius.circular(20.r),
//         border: Border.all(color: AppColors.borderColor),
//       ),
//       child: Column(
//         children: [
//           // Header: icon right, text left (RTL natural order)
//           Row(
//             children: [
//               Container(
//                 padding: EdgeInsets.all(14.w),
//                 decoration: BoxDecoration(
//                   color: AppColors.primaryColor,
//                   borderRadius: BorderRadius.circular(16.r),
//                 ),
//                 child: Icon(
//                   Icons.workspace_premium_rounded,
//                   color: AppColors.iconOnPrimary,
//                   size: 26.sp,
//                 ),
//               ),
//               SizedBox(width: 16.w),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'الباقة المختارة',
//                       style: AppTextStyles.caption.copyWith(
//                         color: AppColors.primaryColor,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     SizedBox(height: 4.h),
//                     Text(
//                       package.name,
//                       style: AppTextStyles.titleSmall
//                           .copyWith(fontWeight: FontWeight.w900),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),

//           SizedBox(height: 20.h),
//           Divider(color: AppColors.dividerColor, height: 1),
//           SizedBox(height: 20.h),

//           // Info chips — always horizontal
//           Row(
//             children: [
//               Expanded(
//                 child: _InfoChip(
//                   icon: Icons.timer_rounded,
//                   value: '${package.baseMinutes}',
//                   label: 'دقيقة تعلم',
//                 ),
//               ),
//               SizedBox(width: 10.w),
//               Expanded(
//                 child: _InfoChip(
//                   icon: Icons.calendar_today_rounded,
//                   value: '${package.validityDays}',
//                   label: 'يوم صلاحية',
//                 ),
//               ),
//               SizedBox(width: 10.w),
//               Expanded(
//                 child: _InfoChip(
//                   icon: Icons.verified_rounded,
//                   value: 'مميز',
//                   label: 'نوع الحساب',
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// /// Single stat chip inside the summary card.
// class _InfoChip extends StatelessWidget {
//   const _InfoChip({
//     required this.icon,
//     required this.value,
//     required this.label,
//   });

//   final IconData icon;
//   final String value;
//   final String label;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.symmetric(vertical: 12.h),
//       decoration: BoxDecoration(
//         color: AppColors.primaryColor.withValues(alpha: 0.05),
//         borderRadius: BorderRadius.circular(12.r),
//         border:
//             Border.all(color: AppColors.primaryColor.withValues(alpha: 0.1)),
//       ),
//       child: Column(
//         children: [
//           Icon(icon, size: 18.sp, color: AppColors.primaryColor),
//           SizedBox(height: 6.h),
//           Text(
//             value,
//             style: AppTextStyles.labelLarge.copyWith(
//               color: AppColors.textPrimaryColor,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           SizedBox(height: 2.h),
//           Text(
//             label,
//             style:
//                 AppTextStyles.caption.copyWith(color: AppColors.textSecondaryColor),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─── Coupon Field ─────────────────────────────────────────────────────────────

// /// Input field with embedded apply/remove button inside the TextField suffix.
// class _CouponField extends StatelessWidget {
//   const _CouponField({
//     required this.controller,
//     required this.isApplied,
//     required this.onApply,
//     required this.onRemove,
//   });

//   final TextEditingController controller;
//   final bool isApplied;
//   final VoidCallback onApply;
//   final VoidCallback onRemove;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(18.w),
//       decoration: BoxDecoration(
//         color: AppColors.surfaceColor,
//         borderRadius: BorderRadius.circular(20.r),
//         border: Border.all(
//           color: isApplied
//               ? AppColors.successColor.withValues(alpha: 0.4)
//               : AppColors.borderColor,
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Section label
//           Row(
//             children: [
//               Icon(Icons.local_offer_rounded,
//                   size: 16.sp, color: AppColors.primaryColor),
//               SizedBox(width: 8.w),
//               Text(
//                 'كود الخصم',
//                 style: AppTextStyles.labelMedium,
//               ),
//             ],
//           ),
//           SizedBox(height: 12.h),

//           // Coupon row RTL: [icon] | [input] | [button]
//           Container(
//             decoration: BoxDecoration(
//               color: const Color(0xFFF8FAFC),
//               borderRadius: BorderRadius.circular(12.r),
//               border: Border.all(
//                 color: isApplied
//                     ? AppColors.successColor.withValues(alpha: 0.4)
//                     : AppColors.borderColor,
//               ),
//             ),
//             child: IntrinsicHeight(
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   // Coupon icon — leftmost in RTL
//                   Padding(
//                     padding: EdgeInsets.symmetric(horizontal: 14.w),
//                     child: Icon(
//                       isApplied
//                           ? Icons.check_circle_rounded
//                           : Icons.confirmation_number_outlined,
//                       color: isApplied
//                           ? AppColors.successColor
//                           : AppColors.textSecondaryColor,
//                       size: 22.sp,
//                     ),
//                   ),

//                   // Divider
//                   VerticalDivider(
//                     width: 1,
//                     thickness: 1,
//                     color: AppColors.borderColor,
//                   ),

//                   // Text input — middle
//                   Expanded(
//                     child: TextField(
//                       controller: controller,
//                       enabled: !isApplied,
//                       textDirection: TextDirection.ltr,
//                       textAlign: TextAlign.center,
//                       style: AppTextStyles.labelMedium.copyWith(
//                         color: AppColors.textPrimaryColor,
//                         fontWeight: FontWeight.w900,
//                       ),
//                       decoration: InputDecoration(
//                         hintText: 'أدخل الكود هنا',
//                         hintStyle: AppTextStyles.labelMedium.copyWith(
//                           color: AppColors.textHintColor,
//                           fontWeight: FontWeight.normal,
//                         ),
//                         border: InputBorder.none,
//                         contentPadding: EdgeInsets.symmetric(
//                           horizontal: 12.w,
//                           vertical: 14.h,
//                         ),
//                       ),
//                     ),
//                   ),

//                   // Divider
//                   VerticalDivider(
//                     width: 1,
//                     thickness: 1,
//                     color: AppColors.borderColor,
//                   ),

//                   // Apply / Remove button — stretches to match input height
//                   Material(
//                     color: isApplied
//                         ? AppColors.errorColor.withValues(alpha: 0.08)
//                         : AppColors.primaryColor,
//                     borderRadius: BorderRadius.only(
//                       topLeft: Radius.circular(12.r),
//                       bottomLeft: Radius.circular(12.r),
//                     ),
//                     child: InkWell(
//                       onTap: isApplied ? onRemove : onApply,
//                       borderRadius: BorderRadius.only(
//                         topLeft: Radius.circular(12.r),
//                         bottomLeft: Radius.circular(12.r),
//                       ),
//                       child: Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 20.w),
//                         child: Center(
//                           child: Text(
//                             isApplied ? 'إلغاء' : 'تطبيق',
//                             style: AppTextStyles.buttonSmall.copyWith(
//                               color: isApplied
//                                   ? AppColors.errorColor
//                                   : AppColors.textOnPrimary,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─── Receipt Card ─────────────────────────────────────────────────────────────

// /// Itemized price breakdown: subtotal, coupon discount, and final total.
// class _ReceiptCard extends StatelessWidget {
//   const _ReceiptCard({
//     required this.subtotal,
//     required this.couponDiscount,
//     required this.total,
//     required this.formatPrice,
//     required this.currencyLabel,
//   });

//   final double subtotal;
//   final double couponDiscount;
//   final double total;
//   final String Function(double) formatPrice;
//   final String currencyLabel;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(20.w),
//       decoration: BoxDecoration(
//         color: AppColors.surfaceColor,
//         borderRadius: BorderRadius.circular(20.r),
//         border: Border.all(color: AppColors.borderColor),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'تفاصيل الفاتورة',
//             style: AppTextStyles.labelLarge.copyWith(fontWeight: FontWeight.w900),
//           ),
//           SizedBox(height: 16.h),

//           _ReceiptRow(label: 'قيمة الباقة', value: formatPrice(subtotal)),
//           _ReceiptRow(
//             label: 'خصم الكوبون',
//             value: couponDiscount > 0
//                 ? '- ${formatPrice(couponDiscount)}'
//                 : '0 $currencyLabel',
//             isDiscount: couponDiscount > 0,
//           ),

//           SizedBox(height: 12.h),
//           Divider(color: AppColors.dividerColor),
//           SizedBox(height: 12.h),

//           // Final total row
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'المبلغ النهائي',
//                 style:
//                     AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w900),
//               ),
//               Text(
//                 formatPrice(total),
//                 style: AppTextStyles.headlineSmall.copyWith(
//                   color: AppColors.primaryColor,
//                   fontWeight: FontWeight.w900,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// /// Single row in the receipt: label on one side, value on the other.
// class _ReceiptRow extends StatelessWidget {
//   const _ReceiptRow({
//     required this.label,
//     required this.value,
//     this.isDiscount = false,
//   });

//   final String label;
//   final String value;
//   final bool isDiscount;

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.only(bottom: 12.h),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: AppTextStyles.bodySmall),
//           Text(
//             value,
//             style: AppTextStyles.labelMedium.copyWith(
//               color: isDiscount
//                   ? AppColors.successColor
//                   : AppColors.textPrimaryColor,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─── Checkout Footer ──────────────────────────────────────────────────────────

// /// Sticky bottom bar with a security note and confirm payment button.
// class _CheckoutFooter extends StatelessWidget {
//   const _CheckoutFooter();

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
//       decoration: BoxDecoration(
//         color: AppColors.surfaceColor,
//         border: Border(top: BorderSide(color: AppColors.dividerColor)),
//       ),
//       child: SafeArea(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Security note
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(Icons.verified_user_rounded,
//                     size: 14.sp, color: AppColors.successColor),
//                 SizedBox(width: 6.w),
//                 Text(
//                   'بوابة دفع آمنة ومشفرة 100%',
//                   style: AppTextStyles.caption.copyWith(
//                     color: AppColors.successColor,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 12.h),

//             // Confirm button
//             AppButton(
//               buttonText: 'تأكيد الدفع والمتابعة',
//               suffixIcon: Icon(
//                 Icons.arrow_back_ios_rounded,
//                 size: 14.sp,
//                 color: AppColors.iconOnPrimary,
//               ),
//               borderRadius: 16,
//               borderColor: Colors.transparent,
//               onPressed: () {
//                 // TODO: Trigger payment gateway
//               },
//             ),
//             SizedBox(height: 4.h),
//           ],
//         ),
//       ),
//     );
//   }
// }