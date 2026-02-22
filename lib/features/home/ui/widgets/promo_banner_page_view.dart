import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../layout/data/promo_banner_data.dart';

class PromoBannerPageView extends StatelessWidget {
  const PromoBannerPageView({super.key, required this.controller, required this.onPageChanged});

  final PageController controller;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 115.h,
      child: PageView(
        controller: controller,
        onPageChanged: onPageChanged,
        children: promoBannerData,
      ),
    );
  }
}
