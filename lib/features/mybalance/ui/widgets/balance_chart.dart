import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:ui' as ui;
import 'package:intl/intl.dart';
import 'package:wrattel/features/mybalance/data/models/transactions_response.dart';

import '../../../../core/theme/app_colors.dart';

class BalanceChart extends StatelessWidget {
  final List<TransactionModel> transactions;
  const BalanceChart({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final last7DaysUsage = _calculateLast7DaysUsage();
    final days = _getLast7DaysLabels();

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'معدل الاستهلاك',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryColor,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  'آخر 7 أيام',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),
          SizedBox(
            height: 150.h,
            width: double.infinity,
            child: CustomPaint(
              painter: _ChartPainter(points: last7DaysUsage),
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              return Text(
                days[index],
                style: TextStyle(
                  fontSize: 10.sp,
                  color: AppColors.textSecondaryColor,
                  fontWeight: FontWeight.bold,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  List<double> _calculateLast7DaysUsage() {
    final now = DateTime.now();
    final List<double> usage = List.filled(7, 0.0);
    
    for (int i = 0; i < 7; i++) {
       final day = now.subtract(Duration(days: 6 - i));
       final dayString = DateFormat('yyyy-MM-dd').format(day);
       
       double dayMinutes = 0;
        for (var t in transactions) {
          if (t.datetime != null && t.datetime!.startsWith(dayString) && t.type == 'out') {
            // Parse minutes string like "-55 دقيقة" or "55"
            // Extract only numbers and negative sign
            String cleanMinutes = t.minutes?.replaceAll(RegExp(r'[^0-9-]'), '') ?? '0';
            dayMinutes += double.tryParse(cleanMinutes)?.abs() ?? 0;
          }
        }
       usage[i] = dayMinutes;
    }

    // Normalize usage for chart (0.1 to 1.0 range)
    double maxUsage = usage.reduce((a, b) => a > b ? a : b);
    if (maxUsage == 0) return List.filled(7, 0.1);
    
    return usage.map((u) => 0.1 + (u / maxUsage) * 0.8).toList();
  }

  List<String> _getLast7DaysLabels() {
    final now = DateTime.now();
    final List<String> labels = [];
    final weekDays = {
      'Saturday': 'سبت',
      'Sunday': 'أحد',
      'Monday': 'إثنين',
      'Tuesday': 'ثلاثاء',
      'Wednesday': 'أربعاء',
      'Thursday': 'خميس',
      'Friday': 'جمعة',
    };

    for (int i = 0; i < 7; i++) {
      final day = now.subtract(Duration(days: 6 - i));
      final dayName = DateFormat('EEEE').format(day);
      labels.add(weekDays[dayName] ?? '');
    }
    return labels;
  }
}

class _ChartPainter extends CustomPainter {
  final List<double> points;
  _ChartPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final double stepX = size.width / (points.length - 1);
    final double maxY = size.height;

    // Gradient Paint for the fill
    final fillPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        Offset(0, size.height),
        [
          AppColors.primaryColor.withValues(alpha: 0.3),
          AppColors.primaryColor.withValues(alpha: 0.0),
        ],
      )
      ..style = PaintingStyle.fill;

    // Stroke Paint for the line
    final strokePaint = Paint()
      ..color = AppColors.primaryColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final fillPath = Path();

    // Start point
    path.moveTo(0, maxY - (points[0] * maxY));
    fillPath.moveTo(0, maxY - (points[0] * maxY));

    // Draw smooth cubic bezier curve
    for (int i = 0; i < points.length - 1; i++) {
      final double x1 = i * stepX;
      final double y1 = maxY - (points[i] * maxY);
      final double x2 = (i + 1) * stepX;
      final double y2 = maxY - (points[i + 1] * maxY);

      final double controlX1 = x1 + stepX / 2;
      final double controlY1 = y1;
      final double controlX2 = x2 - stepX / 2;
      final double controlY2 = y2;

      path.cubicTo(controlX1, controlY1, controlX2, controlY2, x2, y2);
      fillPath.cubicTo(controlX1, controlY1, controlX2, controlY2, x2, y2);
    }

    // Finish fill path
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    // Draw
    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, strokePaint);

    // Draw points
    final pointPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.fill;
      
    final borderPaint = Paint()
      ..color = AppColors.primaryColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length; i++) {
      final double x = i * stepX;
      final double y = maxY - (points[i] * maxY);
      canvas.drawCircle(Offset(x, y), 5, borderPaint);
      canvas.drawCircle(Offset(x, y), 3, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) => oldDelegate.points != points;
}
