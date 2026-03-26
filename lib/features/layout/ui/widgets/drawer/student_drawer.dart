import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/core/theme/app_dimensions.dart';

import '../../../../../core/routing/routes_name.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../quran_reader/ui/quran_reader_screen.dart';
import 'build_drawer_item.dart';
import 'build_header_drawer.dart';
import 'build_logout_item.dart';
import 'build_section_label.dart';
import 'build_user_quickinfo.dart';

class StudentDrawer extends StatelessWidget {
  const StudentDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    
    return Drawer(
      backgroundColor: AppColors.backgroundColor,
      elevation: 0,
      width: 0.85.sw,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Column(
        children: [
          // 1. Artistic Header Section
          BuildHeaderDrawer(context: context),

          // 2. User Quick Info
          BuildUserQuickInfo(),

          // 3. Navigation List
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(vertical: 12.h),

              // padding: EdgeInsets.symmetric(vertical: AppDimensions.paddingM.h),
              physics: const BouncingScrollPhysics(),
              children: [
                BuildSectionLabel(label: 'الرئيسية'),
                BuildDrawerItem(
                  icon: Icons.grid_view_rounded,
                  title: 'الباقات ',
                  onTap: () => context.pushNamed(RoutesName.packagesScreen),
                ),

                BuildDrawerItem(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'رصيدي',
                  onTap: () => context.pushNamed(RoutesName.balanceScreen),
                ),
                BuildDrawerItem(
                  icon: Icons.card_giftcard_rounded,
                  title: 'إنشاء بطاقات هدايا',
                  onTap: () {
                    
                    context.pushNamed(RoutesName.createGiftCardScreen);
                  },
                ),

                SizedBox(height: 12.h),
                BuildSectionLabel(label: 'التعليم'),
                BuildDrawerItem(
                  icon: Icons.history_edu_rounded,
                  title: 'سجل الحجز',
                  onTap: () {
                    
                    context.pushNamed(RoutesName.bookingHistoryScreen);
                  },
                ),
                // BuildDrawerItem(
                //   icon: Icons.military_tech_rounded,
                //   title: 'الإنجازات والشهادات',
                //   onTap: () => Navigator.pop(context),
                // ),
                BuildDrawerItem(
                  icon: Icons.menu_book_rounded,
                  title: 'القرآن الكريم',

                  onTap: () =>  Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const QuranReaderScreen()),
                    
                  ),
                ),

                SizedBox(height: 12.h),
                BuildSectionLabel(label: 'الإعدادات'),
                BuildDrawerItem(
                  icon: Icons.tune_rounded,
                  title: 'تفضيلات الحساب',
                  onTap: () => context.pushNamed(RoutesName.settingsScreen),
                ),
                BuildDrawerItem(
                  icon: Icons.shield_rounded,
                  title: 'سياسات الخصوصية',
                  onTap: () {
                    
                    context.pushNamed(RoutesName.termsScreen);
                  },
                ),
                BuildDrawerItem(
                  icon: Icons.info_rounded,
                  title: 'عن تطبيق ورتل',
                  onTap: () {
                  
                    context.pushNamed(RoutesName.aboutScreen);
                  },
                ),

                // BuildDrawerItem(
                //   icon: Icons.help_outline_rounded,
                //   title: 'الدعم والمساعدة',
                //   onTap: () => Navigator.pop(context),
                // ),
                BuildDrawerItem(
                  icon: Icons.alternate_email_rounded,
                  title: 'تواصل معنا',
                  onTap: () {
                    context.pushNamed(RoutesName.contactUsScreen);
                  },
                ),

                SizedBox(height: AppDimensions.paddingM.h),
                BuildLogoutItem(),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

    

