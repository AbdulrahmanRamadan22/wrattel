import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../packages/logic/packages_cubit.dart';
import '../../packages/logic/packages_state.dart';
import '../../packages/data/models/package_plan.dart';
import '../../gifting/logic/gifting_cubit.dart';
import '../../gifting/logic/gifting_state.dart';
import 'widgets/gift_card_preview.dart';

class CreateGiftCardScreen extends StatefulWidget {
  const CreateGiftCardScreen({super.key});

  @override
  State<CreateGiftCardScreen> createState() => _CreateGiftCardScreenState();
}

class GiftTheme {
  final String id;
  final String name;
  final List<Color> colors;
  final IconData icon;

  GiftTheme({
    required this.id,
    required this.name,
    required this.colors,
    required this.icon,
  });
}

class _CreateGiftCardScreenState extends State<CreateGiftCardScreen> {
  final List<GiftTheme> _themes = [
    GiftTheme(
      id: 'رسمي',
      name: 'رسمي',
      colors: [const Color(0xFF1B9C85), const Color(0xFF0D5C4E)],
      icon: Icons.card_giftcard_rounded,
    ),
    GiftTheme(
      id: 'رمضاني',
      name: 'رمضاني',
      colors: [const Color(0xFF6A1B9A), const Color(0xFF4A148C)],
      icon: Icons.nights_stay_rounded,
    ),
    GiftTheme(
      id: 'عيديات',
      name: 'عيديات',
      colors: [const Color(0xFFE91E63), const Color(0xFFC2185B)],
      icon: Icons.celebration_rounded,
    ),
    GiftTheme(
      id: 'مبروك النجاح',
      name: 'مبروك النجاح',
      colors: [const Color(0xFFFF9800), const Color(0xFFF57C00)],
      icon: Icons.school_rounded,
    ),
  ];

  int _selectedPackageIndex = 0;
  int _selectedThemeIndex = 0;
  final TextEditingController _recipientNameController =
      TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _recipientNameController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _openPaymentWebView(String paymentUrl, [String? returnUrl]) {
    Navigator.of(context).pushNamed(
      RoutesName.paymentWebViewScreen,
      arguments: {
        'paymentUrl': paymentUrl,
        'returnUrl':
            returnUrl ?? 'https://wartil.com/api/student/xpay/response',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getIt<PackagesCubit>()..getPackages(),
        ),
        BlocProvider(
          create: (context) => getIt<GiftingCubit>(),
        ),
      ],
      child: BlocListener<GiftingCubit, GiftingState>(
        listener: (context, state) {
          if (state is BuyGiftLoading) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: const Text(
                    'جاري تجهيز بوابة الدفع الآمنة XPay، استعد لتقديم هديتك...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: AppColors.primaryColor,
                  duration: const Duration(seconds: 4),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          } else if (state is BuyGiftSuccess) {
            final url = state.response.paymentUrl;
            if (url != null && url.isNotEmpty) {
              _openPaymentWebView(url);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('لم يتم استلام رابط الدفع. حاول مجدداً.')),
              );
            }
          } else if (state is BuyGiftError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text(state.error.getErrorMessage()),
                backgroundColor: AppColors.errorColor,
              ),
            );
          }
        },
        child: BlocBuilder<PackagesCubit, PackagesState>(
          builder: (context, packagesState) {
            final bool isLoading = packagesState is PackagesLoading;

            if (packagesState is PackagesError) {
              return Scaffold(
                body: Center(
                  child: Text(
                    packagesState.error.getErrorMessage(),
                    style: const TextStyle(color: AppColors.errorColor),
                  ),
                ),
              );
            }

            // Dummy packages for Skeletonizer
            final List<PackagePlan> dummyPackages = List.generate(
              5,
              (index) => PackagePlan(
                id: index,
                name: 'باقة تجريبية طويلة جداً',
                baseMinutes: 100,
                localFinalPrice: 1000,
                currencyCode: 'EGP',
              ),
            );

            final packages = (packagesState is PackagesSuccess)
                ? packagesState.packages
                : dummyPackages;

            if (packages.isEmpty && !isLoading) {
              return const Scaffold(
                body: Center(
                  child: Text('لا توجد باقات متاحة حالياً',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              );
            }

            if (_selectedPackageIndex >= packages.length) {
              _selectedPackageIndex = 0;
            }
            final selectedPackage = packages.isNotEmpty ? packages[_selectedPackageIndex] : dummyPackages[0];
            final selectedTheme = _themes[_selectedThemeIndex];

            return Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                title: Text(
                  'إهداء باقة',
                  style: TextStyle(
                    color: AppColors.primaryColor,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: true,
                backgroundColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: AppColors.primaryColor),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              body: Skeletonizer(
                enabled: isLoading,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.only(top: 20.h ,right: 16.w, left: 16.w,bottom: 60.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Select Package
                      Text(
                        'اختر الباقة',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryColor,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      SizedBox(
                        height: 140.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: packages.length,
                          separatorBuilder: (context, index) =>
                              SizedBox(width: 12.w),
                          itemBuilder: (context, index) {
                            final package = packages[index];
                            final isSelected =
                                index == _selectedPackageIndex;
                            return GestureDetector(
                              onTap: isLoading ? null : () =>
                                  setState(() => _selectedPackageIndex = index),
                              child: Container(
                                width: 160.w,
                                padding: EdgeInsets.all(12.w),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryColor
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primaryColor
                                        : Colors.grey[300]!,
                                    width: 2,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: AppColors.primaryColor
                                                .withValues(alpha: 0.3),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          )
                                        ]
                                      : [],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      package.name ?? '',
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.textPrimaryColor,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      package.localizedPrice,
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w900,
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.primaryColor,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      '${package.baseMinutes ?? 0} دقيقة',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: isSelected
                                            ? Colors.white.withValues(alpha: 0.8)
                                            : AppColors.textSecondaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: 30.h),

                      // 2. Select Theme
                      Text(
                        'اختر المناسبة',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryColor,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      SizedBox(
                        height: 50.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: _themes.length,
                          separatorBuilder: (context, index) =>
                              SizedBox(width: 12.w),
                          itemBuilder: (context, index) {
                            final theme = _themes[index];
                            final isSelected = index == _selectedThemeIndex;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedThemeIndex = index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16.w, vertical: 8.h),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? theme.colors[0]
                                      : Colors.grey[100],
                                  borderRadius: BorderRadius.circular(25.r),
                                  border: isSelected
                                      ? null
                                      : Border.all(color: Colors.grey[300]!),
                                ),
                                child: Row(
                                  children: [
                                    Icon(theme.icon,
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.grey[600],
                                        size: 18.sp),
                                    SizedBox(width: 8.w),
                                    Text(
                                      theme.name,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: 30.h),

                      // 3. Recipient Details
                      Text(
                        'بيانات المستلم',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryColor,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      TextField(
                        controller: _recipientNameController,
                        decoration: InputDecoration(
                          labelText: 'اسم المستلم',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          prefixIcon: const Icon(Icons.person_rounded),
                        ),
                        onChanged: (val) => setState(() {}),
                      ),
                      SizedBox(height: 16.h),
                      TextField(
                        controller: _messageController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'رسالة إهداء (اختياري)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          prefixIcon: const Icon(Icons.message_rounded),
                          alignLabelWithHint: true,
                        ),
                        onChanged: (val) => setState(() {}),
                      ),

                      SizedBox(height: 30.h),

                      // 4. Preview
                      Text(
                        'معاينة البطاقة',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryColor,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Center(
                        child: GiftCardPreview(
                          packageName: selectedPackage.name ?? 'باقة الاشتراك',
                          recipientName:
                              _recipientNameController.text.isNotEmpty
                                  ? _recipientNameController.text
                                  : 'اسم المستلم',
                          message: _messageController.text.isNotEmpty
                              ? _messageController.text
                              : 'أهديك هذه الباقة لتكون عوناً لك في رحلتك القرآنية.',
                          amountText: selectedPackage.localizedPrice,
                          colors: selectedTheme.colors,
                          icon: selectedTheme.icon,
                        ),
                      ),

                      SizedBox(height: 30.h),

                      // 5. Payment Gateway Card
                      _buildPaymentMethodSection(),

                      SizedBox(height: 24.h),

                      // 6. Pay Button
                      BlocBuilder<GiftingCubit, GiftingState>(
                        builder: (context, giftingState) {
                          final isLoading = giftingState is BuyGiftLoading;
                          return SizedBox(
                            width: double.infinity,
                            height: 54.h,
                            child: ElevatedButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      final recipientName =
                                          _recipientNameController.text.trim();
                                      if (recipientName.isEmpty) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'يرجى إدخال اسم المستلم')),
                                        );
                                        return;
                                      }
                                      final packageId = selectedPackage.id ?? 0;
                                      context.read<GiftingCubit>().buyGift(
                                            packageId: packageId,
                                            recipientName: recipientName,
                                            occasion: selectedTheme.id,
                                            message: _messageController.text
                                                    .trim()
                                                    .isEmpty
                                                ? null
                                                : _messageController.text
                                                    .trim(),
                                          );
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryColor,
                                disabledBackgroundColor:
                                    AppColors.primaryColor.withValues(alpha: 0.6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                elevation: 4,
                                shadowColor: AppColors.primaryColor
                                    .withValues(alpha: 0.4),
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                          color: Colors.white, strokeWidth: 2),
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.lock_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 8.w),
                                        Text(
                                          'تأكيد الدفع عبر XPay (${selectedPackage.localizedPrice})',
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                            fontFamily: 'Cairo',
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.borderColor.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: AppColors.primaryColor,
              size: 22,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'الدفع الآمن عبر XPay',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimaryColor,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: AppColors.successColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        'مشفر 100%',
                        style: TextStyle(
                          fontSize: 9.sp,
                          color: AppColors.successColor,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  'دعم كامل لـ Visa, Mastercard, Mada',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColors.textSecondaryColor,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
