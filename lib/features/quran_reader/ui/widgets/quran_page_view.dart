import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:wrattel/features/quran_reader/logic/quran_cubit.dart';

import '../../../../core/theme/app_colors.dart';


class QuranPageView extends StatelessWidget {
  final int page;

  const QuranPageView({super.key, required this.page});


  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuranCubit>();
    final TransformationController transformationController = TransformationController();
    TapDownDetails? doubleTapDetails;

    return Container(
      color: const Color(0xFFFDFBF7),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.01),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.01),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: GestureDetector(
              onDoubleTapDown: (d) => doubleTapDetails = d,
              onDoubleTap: () {
                if (transformationController.value != Matrix4.identity()) {
                  transformationController.value = Matrix4.identity();
                } else {
                  final pos = doubleTapDetails!.localPosition;
                  transformationController.value = Matrix4.identity()
                    ..translate(-pos.dx * 1.5, -pos.dy * 1.5, 0.0)
                    ..scale(2.5, 2.5, 1.0);
                }
              },
              child: InteractiveViewer(
                transformationController: transformationController,
                minScale: 1.0,
                maxScale: 4.0,
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height,
                  padding: EdgeInsets.only(
                    // top: MediaQuery.paddingOf(context).top + 20.h,
                    bottom: MediaQuery.paddingOf(context).bottom + 20.h,
                    left: 8.w,
                    right: 8.w,
                  ),
                  child: CachedNetworkImage(
                    imageUrl: cubit.getPageImageUrl(page),
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    placeholder: (_, __) => Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryColor.withValues(alpha: 0.3),
                        strokeWidth: 2,
                      ),
                    ),
                    errorWidget: (_, __, ___) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline_rounded, size: 45.sp, color: Colors.red[200]),
                          SizedBox(height: 16.h),
                          Text(
                            'خطأ في تحميل الصفحة $page',
                            style: TextStyle(fontFamily: 'Cairo', color: Colors.grey[400], fontSize: 13.sp),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}