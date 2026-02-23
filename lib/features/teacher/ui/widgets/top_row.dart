import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/teacher/ui/widgets/avatar.dart';
import 'package:wrattel/features/teacher/ui/widgets/info_column.dart';

import '../../../../core/theme/app_colors.dart';

class TopRow extends StatelessWidget {
  const TopRow({super.key, 
    required this.name,
    required this.specialty,
    required this.imageUrl,
    required this.nationality,
    required this.statusText,
    required this.statusColor,
    required this.isOnline,
    required this.isFavorite,
  });

  final String name;
  final String specialty;
  final String imageUrl;
  final String nationality;
  final String statusText;
  final Color statusColor;
  final bool isOnline;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Avatar(imageUrl: imageUrl, isOnline: isOnline, statusColor: statusColor),
        SizedBox(width: 10.w),
        Expanded(
          child: InfoColumn(
            name: name,
            specialty: specialty,
            nationality: nationality,
            statusText: statusText,
            statusColor: statusColor,
          ),
        ),
        Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isFavorite ? AppColors.errorColor : Colors.grey[400],
          size: 20.sp,
        ),
      ],
    );
  }
}