import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import '../../../../core/widgets/app_shimmer.dart';
import 'package:wrattel/features/home/data/models/ads_response.dart';

import 'promo_banner_item.dart';

class PromoBannerPageView extends StatelessWidget {
  const PromoBannerPageView({
    super.key,
    required this.controller,
    required this.onPageChanged,
    required this.ads,
  });

  final PageController controller;
  final ValueChanged<int> onPageChanged;
  final List<AdModel> ads;

  @override
  Widget build(BuildContext context) {
    final displayAds = ads.isEmpty
        ? List.generate(3, (index) => AdModel(id: index, title: 'العرض الحصري', subtitle: 'احصل على خصم 50%'))
        : ads;

    return SizedBox(
      height: 120.h,
      child: PageView.builder(
        controller: controller,
        onPageChanged: onPageChanged,
        padEnds: false,
        clipBehavior: Clip.hardEdge,
        itemCount: displayAds.isNotEmpty ? 1000 : 0,
        itemBuilder: (context, index) {
          return PromoBannerItem(ad: displayAds[index % displayAds.length]);
        },
      ),
    );
  }
}
