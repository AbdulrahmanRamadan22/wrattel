import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
    return SizedBox(
      height: 120.h,
      child: PageView.builder(
        controller: controller,
        onPageChanged: onPageChanged,
        padEnds: false,
        clipBehavior: Clip.hardEdge,
        itemCount: ads.isNotEmpty ? 1000 : 0,
        itemBuilder: (context, index) {
          if (ads.isEmpty) return const SizedBox.shrink();
          return PromoBannerItem(ad: ads[index % ads.length]);
        },
      ),
    );
  }
}
