import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/helpers/extensions.dart';
import '../../../../core/routing/routes_name.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/show_loading_dialog.dart';
import '../data/models/coupon_response.dart';
import '../data/models/package_plan.dart';
import '../logic/checkout_cubit.dart';
import '../logic/checkout_state.dart';

class PackageCheckoutScreen extends StatelessWidget {
  const PackageCheckoutScreen({super.key, required this.package});

  final PackagePlan package;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<CheckoutCubit>(),
      child: PackageCheckoutBody(package: package),
    );
  }
}

class PackageCheckoutBody extends StatefulWidget {
  const PackageCheckoutBody({super.key, required this.package});

  final PackagePlan package;

  @override
  State<PackageCheckoutBody> createState() => _PackageCheckoutBodyState();
}

class _PackageCheckoutBodyState extends State<PackageCheckoutBody> {
  final _couponController = TextEditingController();

  CouponData? _appliedCouponData;
  bool _isCouponApplied = false;

  @override
  void initState() {
    super.initState();
    _couponController.addListener(() {
      setState(
        () {},
      ); // Rebuild to update button text and clear icon visibility
    });
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  // ─── Data Extraction Logic ──────────────────────────────────────────────────

  double _toNum(dynamic val) {
    if (val is num) return val.toDouble();
    if (val is String) {
      return double.tryParse(val.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    }
    return 0.0;
  }

  // Real Data Fields
  String get _packageName => widget.package.name ?? 'باقة الاشتراك';
  int get _baseMinutes => widget.package.baseMinutes ?? 0;
  int get _bonusMinutes => widget.package.bonusMinutes ?? 0;
  int get _validityDays => widget.package.validityDays ?? 0;

  // Pricing
  double get _originalPackagePrice => _toNum(widget.package.localOriginalPrice);
  double get _packageFinalPrice => _toNum(widget.package.localFinalPrice);

  // Calculations
  double get _packageDiscountAmount =>
      (_originalPackagePrice - _packageFinalPrice).clamp(0, double.infinity);

  double get _couponDiscountAmount {
    if (_appliedCouponData != null) {
      return _toNum(_appliedCouponData!.discountAmount);
    }
    return 0.0;
  }

  // Helper to check if current text matches applied coupon
  bool get _isCurrentTextApplied {
    if (_appliedCouponData == null) return false;
    return _couponController.text.trim().toLowerCase() ==
        (_appliedCouponData!.couponUsed ?? '').toLowerCase();
  }

  double get _finalTotal {
    double total = _packageFinalPrice;
    if (_appliedCouponData != null) {
      total = _packageFinalPrice - _couponDiscountAmount;
    }
    return total.clamp(0, double.infinity);
  }

  String _formatPrice(double amount) {
    final formatter = NumberFormat('#,###.##');
    final formattedNumber = formatter.format(amount);
    final currency =
        _appliedCouponData?.countryCurrency ??
        widget.package.currencyCode?.localizeCurrency ??
        widget.package.currencySymbol ??
        '';
    return '$formattedNumber $currency';
  }

  // ─── Actions ────────────────────────────────────────────────────────────────

  void _openPaymentWebView(String paymentUrl, String returnUrl) {
    Navigator.of(context).pushNamed(
      RoutesName.paymentWebViewScreen,
      arguments: {'paymentUrl': paymentUrl, 'returnUrl': returnUrl},
    );
  }

  void _applyCoupon() {
    final code = _couponController.text.trim();
    if (code.isEmpty) {
      _showSnackBar('يرجى إدخال كود الخصم', isSuccess: false);
      return;
    }
    context.read<CheckoutCubit>().applyCoupon(widget.package.id ?? 0, code);
  }

  void _removeCoupon() {
    setState(() {
      _isCouponApplied = false;
      _appliedCouponData = null;
      _couponController.clear();
    });
  }

  void _showSnackBar(String message, {required bool isSuccess}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: isSuccess
              ? AppColors.successColor
              : AppColors.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CheckoutCubit, CheckoutState>(
      listener: (context, state) {
        if (state is BuyPackageLoading) {
          showLoadingDialog(context);
        } else if (state is ApplyCouponLoading) {
          showLoadingDialog(context);
        } else if (state is ApplyCouponSuccess) {
          Navigator.pop(context); // Pop loading dialog
          setState(() {
            _isCouponApplied = true;
            _appliedCouponData = state.couponResponse.data;
          });
          _showSnackBar(
            state.couponResponse.message ?? 'تم تطبيق الخصم بنجاح',
            isSuccess: true,
          );
        } else if (state is ApplyCouponError) {
          Navigator.pop(context); // Pop loading dialog
          _showSnackBar(state.message, isSuccess: false);
        } else if (state is BuyPackageSuccess) {
          Navigator.pop(context); // Pop loading dialog
          final url = state.buyPackageResponse.paymentUrl;
          final returnUrl =
              state.buyPackageResponse.data?.effectiveReturnUrl ??
              state.buyPackageResponse.data?.returnUrl ??
              'https://wartil.com/api/student/xpay/response';
          if (url != null && url.isNotEmpty) {
            _openPaymentWebView(url, returnUrl);
          } else {
            _showSnackBar('رابط الدفع غير متوفر حالياً', isSuccess: false);
          }
        } else if (state is BuyPackageError) {
          Navigator.pop(context); // Pop loading dialog
          _showSnackBar(state.message, isSuccess: false);
        }
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          appBar: _buildAppBar(context),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      _buildOrderHeader(),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          children: [
                            _buildPackageInfoCard(),
                            SizedBox(height: 24.h),
                            _buildStunningCouponSection(),
                            SizedBox(height: 24.h),
                            _buildPaymentMethodCard(),
                            SizedBox(height: 24.h),
                            _buildStunningPriceSummary(),
                            SizedBox(height: 30.h),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _buildCheckoutFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Component Builders ─────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      title: Text(
        'إتمام الاشتراك',
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimaryColor,
        ),
      ),
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios,
          color: AppColors.textPrimaryColor,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildOrderHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 28.h, horizontal: 20.w),
      margin: EdgeInsets.only(bottom: 20.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white,
            const Color(0xFFF0F9FF).withValues(alpha: 0.5),
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: AppColors.borderColor.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.primaryColor,
              size: 32,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            'رحلة التعلم الخاصة بك تبدأ من هنا',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.primaryColorDark,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 6.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Text(
              'استمتع بتجربة تعلم فريدة ومميزة مع باقتك الجديدة المختارة بعناية لتناسب احتياجاتك',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.textSecondaryColor,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPackageInfoCard() {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: const Icon(
                  Icons.star_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              SizedBox(width: 15.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _packageName,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimaryColor,
                      ),
                    ),
                    Text(
                      'خطة الاشتراك المختارة',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          const Divider(height: 1),
          SizedBox(height: 20.h),
          _buildInfoRow(
            Icons.timer_outlined,
            'الدقائق الأساسية',
            '$_baseMinutes دقيقة',
          ),
          if (_bonusMinutes > 0)
            _buildInfoRow(
              Icons.card_giftcard_rounded,
              'هدية مجانية إضافية',
              '$_bonusMinutes دقيقة هدية',
              isGift: true,
            ),
          _buildInfoRow(
            Icons.event_available_outlined,
            'مدة الصلاحية',
            '$_validityDays يوم من تاريخ التفعيل',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    bool isGift = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18.sp,
            color: isGift ? AppColors.successColor : AppColors.primaryColor,
          ),
          SizedBox(width: 12.w),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.textSecondaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: isGift
                  ? AppColors.successColor
                  : AppColors.textPrimaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStunningCouponSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(right: 6.w, bottom: 12.h),
          child: Row(
            children: [
              const Icon(
                Icons.local_offer_rounded,
                size: 16,
                color: AppColors.primaryColor,
              ),
              SizedBox(width: 8.w),
              Text(
                'هل تمتلك كود خصم؟',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryColor,
                ),
              ),
            ],
          ),
        ),
        TextFormField(
          controller: _couponController,
          // Field is always enabled to allow editing
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimaryColor,
            letterSpacing: 1.5,
          ),
          decoration: InputDecoration(
            hintText: 'ادخل الكود هنا',
            hintStyle: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.normal,
              color: Colors.grey[400],
              letterSpacing: 0,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 20.w,
              vertical: 18.h,
            ),
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(
                color: AppColors.borderColor.withValues(alpha: 0.5),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(
                color: _isCurrentTextApplied
                    ? AppColors.successColor
                    : AppColors.borderColor.withValues(alpha: 0.5),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(
                color: _isCurrentTextApplied
                    ? AppColors.successColor
                    : AppColors.primaryColor,
                width: 1.5,
              ),
            ),
            prefixIcon: IconButton(
              icon: Icon(
                _couponController.text.isEmpty
                    ? Icons.confirmation_num_rounded
                    : Icons.cancel_rounded,
                color: _couponController.text.isEmpty
                    ? AppColors.primaryColor
                    : Colors.grey[400],
                size: 20,
              ),
              onPressed: _couponController.text.isEmpty
                  ? null
                  : () => _couponController.clear(),
            ),
            suffixIcon: Padding(
              padding: EdgeInsets.all(6.w),
              child: BlocBuilder<CheckoutCubit, CheckoutState>(
                builder: (context, state) {
                  // Button text toggles based on whether current text matches the applied coupon
                  final String buttonText = _isCurrentTextApplied
                      ? 'إزالة'
                      : 'تطبيق';
                  final Color buttonColor = _isCurrentTextApplied
                      ? AppColors.errorColor
                      : AppColors.primaryColor;

                  return SizedBox(
                    width: 90.w,
                    child: AppButton(
                      buttonWidth: 90.w,
                      buttonHeight: double.infinity,
                      isLoading: state is ApplyCouponLoading,
                      buttonText: buttonText,
                      backgroundColor: _isCurrentTextApplied
                          ? AppColors.errorColor.withValues(alpha: 0.1)
                          : AppColors.primaryColor,
                      borderRadius: 12,
                      textStyle: TextStyle(
                        fontSize: 14.sp,
                        color: _isCurrentTextApplied
                            ? AppColors.errorColor
                            : Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                      onPressed: () {
                        if (_isCurrentTextApplied) {
                          _removeCoupon();
                        } else {
                          _applyCoupon();
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodCard() {
    return Container(
      padding: EdgeInsets.all(22.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.borderColor.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: AppColors.successColor,
                size: 22,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  'بوابة الدفع الآمنة',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Icon(Icons.lock, size: 16.sp, color: Colors.grey[400]),
            ],
          ),
          SizedBox(height: 18.h),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: AppColors.borderColor.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primaryColor,
                  size: 22,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الدفع عبر XPay',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimaryColor,
                        ),
                      ),
                      Text(
                        'دعم كامل لـ Visa, Mastercard, Mada',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStunningPriceSummary() {
    return Container(
      padding: EdgeInsets.all(26.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.04),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
          color: AppColors.primaryColor.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4.w,
                height: 18.h,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                'تفاصيل الفاتورة النهائية',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 22.h),
          _buildSummaryRow(
            'قيمة الباقة الأصلية',
            _formatPrice(_originalPackagePrice),
          ),
          if (_packageDiscountAmount > 0)
            _buildSummaryRow(
              'خصم',
              '- ${_formatPrice(_packageDiscountAmount)}',
              isDiscount: true,
            ),
          if (_couponDiscountAmount > 0)
            _buildSummaryRow(
              'خصم الكوبون الإضافي',
              '- ${_formatPrice(_couponDiscountAmount)}',
              isDiscount: true,
              isCoupon: true,
            ),
          SizedBox(height: 18.h),
          const Divider(height: 1),
          SizedBox(height: 18.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'المبلغ المستحق للدفع', // Changed label
                  style: TextStyle(
                    fontSize: 14.sp, // Reduced from 16.sp
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimaryColor,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _formatPrice(_finalTotal),
                    style: TextStyle(
                      fontSize: 18.sp, // Reduced from 20.sp
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isDiscount = false,
    bool isCoupon = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: isCoupon
                    ? AppColors.primaryColor
                    : AppColors.textPrimaryColor.withValues(alpha: 0.6),
                fontWeight: isCoupon ? FontWeight.w900 : FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w900,
              color: isDiscount
                  ? AppColors.successColor
                  : AppColors.textPrimaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutFooter() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        25.w,
        15.h,
        25.w,
        ScreenUtil().bottomBarHeight + 15.h,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'إجمالي القيمة', // More elegant label
                  style: TextStyle(
                    fontSize: 11.sp, // Reduced from 12.sp
                    color: AppColors.textSecondaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      _formatPrice(_finalTotal),
                      style: TextStyle(
                        fontSize: 17.sp, // Reduced from 19.sp
                        fontWeight: FontWeight.w900,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            child: Container(
              height: 40.h,
              width: 1,
              color: AppColors.borderColor.withValues(alpha: 0.5),
            ),
          ),
          BlocBuilder<CheckoutCubit, CheckoutState>(
            builder: (context, state) {
              return AppButton(
                buttonWidth: 190.w,
                buttonHeight: 58.h,
                isLoading: state is BuyPackageLoading,
                buttonText: 'تأكيد الدفع',
                borderRadius: 18,
                backgroundColor: AppColors.primaryColor,
                textStyle: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
                onPressed: () {
                  final couponCode = _isCouponApplied
                      ? _appliedCouponData?.couponUsed
                      : null;
                  context.read<CheckoutCubit>().buyPackage(
                    widget.package.id ?? 0,
                    couponCode,
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
