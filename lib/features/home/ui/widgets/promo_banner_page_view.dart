import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/promo_banner_data.dart';

class PromoBannerPageView extends StatelessWidget {
  const PromoBannerPageView({
    super.key,
    required this.controller,
    required this.onPageChanged,
  });

  final PageController controller;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120.h,
      child: PageView.builder(
        controller: controller,
        onPageChanged: onPageChanged,
        padEnds: false,
        clipBehavior: Clip.hardEdge,
        itemCount: 1000,
        itemBuilder: (context, index) {
          return promoBannerData[index % promoBannerData.length];
        },
      ),
    );
  }
}
