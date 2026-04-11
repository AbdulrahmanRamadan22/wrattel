import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/features/mybalance/data/models/transactions_response.dart';
import 'package:wrattel/features/mybalance/data/models/wallet_response.dart';
import 'package:wrattel/features/mybalance/logic/my_balance_cubit.dart';
import 'package:wrattel/features/mybalance/logic/my_balance_state.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import '../../../../core/widgets/app_shimmer.dart';

import '../../../core/theme/app_colors.dart';
import 'widgets/balance_chart.dart';

class BalanceScreen extends StatelessWidget {
  const BalanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<MyBalanceCubit>()..getBalanceData(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(
            'رصيدي',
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
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.primaryColor,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: BlocBuilder<MyBalanceCubit, MyBalanceState>(
          builder: (context, state) {
            if (state is MyBalanceLoading) {
              return _buildLoadingSkeleton(context);
            } else if (state is MyBalanceError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<MyBalanceCubit>().getBalanceData(),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            } else if (state is MyBalanceSuccess) {
              return RefreshIndicator(
                onRefresh: () =>
                    context.read<MyBalanceCubit>().getBalanceData(),
                color: AppColors.primaryColor,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.only(
                    left: 20.w,
                    right: 20.w,
                    top: 10.h,
                    bottom: 60.h,
                  ),
                  child: Column(
                    children: [
                      _buildBalanceIndicator(
                        state.walletResponse.data?.summary,
                      ),
                      SizedBox(height: 30.h),
                      _buildRechargeButton(context),
                      SizedBox(height: 30.h),
                      _buildActivePackages(
                        state.walletResponse.data?.packagesDetails,
                      ),
                      SizedBox(height: 30.h),
                      BalanceChart(transactions: state.allTransactions),
                      SizedBox(height: 30.h),
                      _buildFilterSection(context, state),
                      SizedBox(height: 16.h),
                      _buildTransactionsList(state, context),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildFilterSection(BuildContext context, MyBalanceSuccess state) {
    final hasAnyFilter =
        (state.filterType != null && state.filterType != 'all') ||
        (state.startDate != null);

    return Row(
      children: [
        _buildFilterChip(
          context,
          'الكل',
          'all',
          state.filterType == 'all' || state.filterType == null,
        ),
        SizedBox(width: 8.w),
        _buildFilterChip(context, 'شحن', 'in', state.filterType == 'in'),
        SizedBox(width: 8.w),
        _buildFilterChip(context, 'استهلاك', 'out', state.filterType == 'out'),
        const Spacer(),
        if (hasAnyFilter)
          TextButton(
            onPressed: () => context.read<MyBalanceCubit>().resetFilters(),
            child: Text(
              'إعادة تعيين',
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.errorColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    String type,
    bool isSelected,
  ) {
    return InkWell(
      onTap: () => context.read<MyBalanceCubit>().filterTransactions(type),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor : Colors.grey[100],
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondaryColor,
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceIndicator(WalletSummary? summary) {
    double progress = 0;
    if (summary?.totalOriginalMinutes != null &&
        summary!.totalOriginalMinutes! > 0) {
      progress =
          (summary.availableMinutes ?? 0) / summary.totalOriginalMinutes!;
    }

    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 200.w,
            height: 200.w,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 12.w,
              backgroundColor: Colors.grey[100],
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primaryColor,
              ),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'الرصيد المتبقي',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textSecondaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                '${summary?.availableMinutes ?? 0}',
                style: TextStyle(
                  fontSize: 48.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryColor,
                  height: 1,
                  letterSpacing: -2,
                ),
              ),
              Text(
                'دقيقة',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryColor,
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  'من أصل ${summary?.totalOriginalMinutes ?? 0}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRechargeButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 54.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryColor, AppColors.primaryColor],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.pushNamed(context, RoutesName.packagesScreen);
          },
          borderRadius: BorderRadius.circular(16.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_circle_outline_rounded,
                color: Colors.white,
                size: 24.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'شحن الرصيد',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivePackages(List<PackageDetail>? packages) {
    if (packages == null || packages.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الباقات النشطة',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimaryColor,
          ),
        ),
        SizedBox(height: 16.h),
        SizedBox(
          height: 100.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: packages.length,
            separatorBuilder: (context, index) => SizedBox(width: 12.w),
            itemBuilder: (context, index) {
              final package = packages[index];
              return Container(
                width: 160.w,
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryColor,
                      AppColors.primaryColor.withValues(alpha: 0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      package.packageName ?? '',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      package.textFormat ?? '',
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          color: Colors.white,
                          size: 12.sp,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'ينتهي: ${package.expiryDate?.split(' ').first ?? ''}',
                          style: TextStyle(
                            fontSize: 9.sp,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsList(MyBalanceSuccess state, BuildContext context) {
    final transactions = state.filteredTransactions;
    final hasDateFilter = state.startDate != null && state.endDate != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'سجل العمليات',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryColor,
              ),
            ),
            IconButton(
              onPressed: () async {
                final cubit = context.read<MyBalanceCubit>();
                final range = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  initialDateRange:
                      state.startDate != null && state.endDate != null
                      ? DateTimeRange(
                          start: state.startDate!,
                          end: state.endDate!,
                        )
                      : null,
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: ColorScheme.light(
                          primary: AppColors.primaryColor,
                          onPrimary: Colors.white,
                          onSurface: AppColors.textPrimaryColor,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (range != null) {
                  cubit.filterByDateRange(range);
                }
              },
              icon: Icon(
                Icons.date_range_rounded,
                color: hasDateFilter
                    ? AppColors.primaryColor
                    : AppColors.textSecondaryColor,
              ),
            ),
          ],
        ),
        if (hasDateFilter)
          Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: AppColors.primaryColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 14.sp,
                        color: AppColors.primaryColor,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        '${state.startDate!.year}-${state.startDate!.month}-${state.startDate!.day}  ←  ${state.endDate!.year}-${state.endDate!.month}-${state.endDate!.day}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      InkWell(
                        onTap: () =>
                            context.read<MyBalanceCubit>().clearDateFilter(),
                        child: Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            size: 14.sp,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        SizedBox(height: 8.h),
        if (transactions.isEmpty)
          const Center(child: Text('لا يوجد عمليات حالياً'))
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: transactions.length,
            separatorBuilder: (context, index) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              final isCredit = transaction.type == 'in';
              return InkWell(
                onTap: () => _showTransactionDetails(context, transaction),
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color:
                          (isCredit
                                  ? AppColors.primaryColor
                                  : AppColors.errorColor)
                              .withValues(alpha: 0.1),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                            (isCredit
                                    ? AppColors.primaryColor
                                    : AppColors.errorColor)
                                .withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: isCredit
                              ? AppColors.primaryColor.withValues(alpha: 0.1)
                              : AppColors.errorColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          _getTransactionIcon(transaction.iconType, isCredit),
                          color: isCredit
                              ? AppColors.primaryColor
                              : AppColors.errorColor,
                          size: 18.sp,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              transaction.title ?? '',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimaryColor,
                              ),
                            ),
                            if (transaction.subtitle != null) ...[
                              SizedBox(height: 2.h),
                              Text(
                                transaction.subtitle!,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: AppColors.textSecondaryColor,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                            SizedBox(height: 4.h),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 10.sp,
                                  color: AppColors.primaryColor.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  transaction.datetime ?? '',
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    color: AppColors.textPrimaryColor
                                        .withValues(alpha: 0.7),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${transaction.minutes}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w800,
                              color: isCredit
                                  ? AppColors.primaryColor
                                  : AppColors.errorColor,
                            ),
                            textAlign: TextAlign.left,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildLoadingSkeleton(BuildContext context) {
    return AppShimmer(
      isLoading: true,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          left: 20.w,
          right: 20.w,
          top: 10.h,
          bottom: 40.h,
        ),
        child: Column(
          children: [
            _buildBalanceIndicator(null),
            SizedBox(height: 30.h),
            _buildRechargeButton(context),
            SizedBox(height: 30.h),
            _buildActivePackages(
              List.generate(
                2,
                (index) => PackageDetail(
                  packageName: 'باقة تجريبية',
                  textFormat: '0 من 0',
                  expiryDate: '2026-03-08',
                ),
              ),
            ),
            SizedBox(height: 30.h),
            BalanceChart(
              transactions: List.generate(
                7,
                (index) =>
                    TransactionModel(datetime: '', type: 'out', minutes: '0'),
              ),
            ),
            SizedBox(height: 30.h),
            _buildFilterSection(
              context,
              MyBalanceSuccess(
                walletResponse: WalletResponse(),
                allTransactions: [],
                filteredTransactions: [],
              ),
            ),
            SizedBox(height: 16.h),
            _buildTransactionsList(
              MyBalanceSuccess(
                walletResponse: WalletResponse(),
                allTransactions: [],
                filteredTransactions: List.generate(
                  5,
                  (index) => TransactionModel(
                    title: 'اسم العملية',
                    subtitle: 'تفاصيل العملية',
                    datetime: '2026-03-08 12:00 PM',
                    minutes: '30',
                    type: 'out',
                  ),
                ),
              ),
              context,
            ),
          ],
        ),
      ),
    );
  }

  void _showTransactionDetails(
    BuildContext context,
    TransactionModel transaction,
  ) {
    final isCredit = transaction.type == 'in';
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'تفاصيل العملية',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryColor,
              ),
            ),
            SizedBox(height: 24.h),
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Column(
                children: [
                  _buildDetailRow('اسم العملية', transaction.title ?? ''),
                  Divider(height: 24.h),
                  _buildDetailRow('النوع', isCredit ? 'شحن' : 'استهلاك'),
                  Divider(height: 24.h),
                  _buildDetailRow('التاريخ والوقت', transaction.datetime ?? ''),
                  Divider(height: 24.h),
                  _buildDetailRow(
                    'الكمية',
                    '${transaction.minutes} دقيقة',
                    valueColor: isCredit
                        ? AppColors.primaryColor
                        : AppColors.errorColor,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.textSecondaryColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14.sp,
            color: valueColor ?? AppColors.textPrimaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  IconData _getTransactionIcon(String? iconType, bool isCredit) {
    if (isCredit) {
      if (iconType == 'purchase') return Icons.account_balance_wallet_rounded;
      return Icons.add_circle_outline_rounded;
    } else {
      if (iconType == 'call') return Icons.phone_callback_rounded;
      return Icons.remove_circle_outline_rounded;
    }
  }
}
