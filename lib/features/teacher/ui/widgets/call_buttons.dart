import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/teacher/ui/widgets/call_button.dart';

class CallButtons extends StatelessWidget {
  const CallButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: CallButton(label: 'اتصال مرئي', icon: Icons.videocam_outlined)),
        SizedBox(width: 8.w),
        Expanded(child: CallButton(label: 'اتصال صوتي', icon: Icons.phone_outlined)),
      ],
    );
  }
}