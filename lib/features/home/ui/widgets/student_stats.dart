import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_dimensions.dart';
import 'package:wrattel/features/home/ui/widgets/stat_item.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/features/home/logic/home_cubit.dart';
import 'package:wrattel/features/home/logic/home_state.dart';
import '../../../../core/widgets/app_shimmer.dart';

class StudentStats extends StatelessWidget {
  const StudentStats({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final cubit = context.read<HomeCubit>();
        final summary = cubit.walletSummary;

        final bool isLoading = state is GetWalletLoading;

        final int availableMinutes = summary?.availableMinutes ?? 0;
        final int usedMinutes = summary?.usedMinutes ?? 0;

        return AppShimmer(
          isLoading: isLoading && summary == null,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingM.w,
              vertical: AppDimensions.paddingS.h,
            ),
            child: Row(
              children: [
                Expanded(
                  child: StatItem(
                    label: 'ساعات التعلم',
                    value: '$usedMinutes دقيقة',
                    icon: Icons.access_time_filled_rounded,
                    bg: const Color(0xFFE0F2F1), // Light Teal
                    color: const Color(0xFF009688), // Teal
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatItem(
                    label: 'الرصيد المتبقي',
                    value: '$availableMinutes دقيقة',
                    icon: Icons.timer_rounded,
                    bg: const Color(0xFFFFF8E1), // Light Amber
                    color: const Color(0xFFFFC107), // Amber
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
