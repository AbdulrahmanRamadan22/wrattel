import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class MessageFab extends StatelessWidget {
  const MessageFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'message',
      mini: true,
      elevation: 0,
      backgroundColor: AppColors.primaryColor,
      onPressed: () {},
      child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
    );
  }
}