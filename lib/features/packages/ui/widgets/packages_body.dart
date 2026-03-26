import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/packages/data/models/dummy_packages.dart';
import 'package:wrattel/features/packages/ui/widgets/build_footer_info.dart';
import 'package:wrattel/features/packages/ui/widgets/section_header.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../logic/packages_cubit.dart';
import '../../logic/packages_state.dart';
import 'package_promo_banner.dart';
import 'premium_package_card.dart';

/// Main scrollable body of the packages screen.
/// Handles loading, error, and success states via BLoC.
class PackagesBody extends StatelessWidget {
  const PackagesBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PackagesCubit, PackagesState>(
      builder: (context, state) {
        // ── Error state ───────────────────────────────────────────────────────
        if (state is PackagesError) {
          return Center(
            child: Text(
              state.error.message ?? 'فشل تحميل الباقات',
              style: AppTextStyles.bodyMedium,
            ),
          );
        }

        // Real packages on success, dummy list while shimmer is active
        final packages = state is PackagesSuccess
            ? state.packages
            : dummyPackages;

        // ── Content ───────────────────────────────────────────────────────────
        return AppShimmer(
          isLoading: state is PackagesLoading,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state is PackagesSuccess && state.ads.isNotEmpty)
                  Column(
                    children: [
                      PackagePromoBanner(ads: state.ads),
                      SizedBox(height: 20.h),
                    ],
                  ),
                const SectionHeaderPackages(),
                SizedBox(height: 20.h),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: packages.length,
                  itemBuilder: (_, index) =>
                      PremiumPackageCard(package: packages[index]),
                ),
                SizedBox(height: 40.h),
                // 4. Footer Info
                BuildFooterInfoPackages(),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        );
      },
    );
  }
}
