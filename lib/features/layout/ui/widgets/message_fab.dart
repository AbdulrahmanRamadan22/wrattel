import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../ai_chat/ui/ai_chat_screen.dart';

class MessageFab extends StatelessWidget {
  const MessageFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'message',
      mini: true,
      elevation: 0,
      backgroundColor: AppColors.primaryColor,
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AiChatScreen()),
        );
      },
      child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
    );
  }
}