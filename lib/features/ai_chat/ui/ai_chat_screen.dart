import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:intl/intl.dart' as intl;
import '../../../core/theme/app_colors.dart';
import '../data/models/chat_message.dart';
import '../logic/ai_chat_cubit.dart';
import '../logic/ai_chat_state.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AiChatCubit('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'),
      child: BlocConsumer<AiChatCubit, AiChatState>(
        listener: (context, state) {
          if (state is AiChatUpdated || state is AiChatInitial) {
            _scrollToBottom();
          }
          if (state is AiChatError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.message,
                  style: const TextStyle(fontFamily: 'Cairo'),
                ),
                backgroundColor: Colors.redAccent,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<AiChatCubit>();

          return Scaffold(
            backgroundColor: const Color(0xFFF0F4F8),
            extendBodyBehindAppBar: true,
            appBar: _buildTransparentAppBar(context, state, cubit),
            body: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primaryColor.withValues(alpha: 0.05),
                    const Color(0xFFF0F4F8),
                  ],
                ),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        _buildDecorativeBackground(),
                        state.messages.isEmpty
                            ? _buildEnhancedEmptyState(context)
                            : _buildMessageList(state),
                      ],
                    ),
                  ),
                  _buildBottomArea(state, cubit),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildTransparentAppBar(
    BuildContext context,
    AiChatState state,
    AiChatCubit cubit,
  ) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryColor,
              AppColors.primaryColor.withValues(alpha: 0.9),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(24.r),
            bottomRight: Radius.circular(24.r),
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ورتل الذكي',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Cairo',
                ),
              ),
              Text(
                state.isTyping ? 'جاري الكتابة...' : 'نشط',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: Colors.white70,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () => cubit.clearChat(),
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildDecorativeBackground() {
    return Positioned(
      bottom: 100.h,
      right: -20.w,
      child: Opacity(
        opacity: 0.05,
        child: Icon(
          Icons.auto_awesome_rounded,
          size: 200.sp,
          color: AppColors.primaryColor,
        ),
      ),
    );
  }

  Widget _buildEnhancedEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withValues(alpha: 0.1),
                    blurRadius: 30,
                  ),
                ],
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 48.sp,
                color: AppColors.primaryColor,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'أهلاً بك في مساعد ورتل',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF1E293B),
                fontFamily: 'Cairo',
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'أنا مساعدك الذكي لفهم القرآن الكريم وعلوم التجويد وكافة تفاصيل التطبيق.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 13.sp,
                fontFamily: 'Cairo',
                height: 1.6,
              ),
            ),
            SizedBox(height: 32.h),
            _buildActionChip(context, 'ما هي أحكام النون الساكنة؟'),
            SizedBox(height: 12.h),
            _buildActionChip(context, 'كيف أتابع تقدمي في التطبيق؟'),
            SizedBox(height: 12.h),
            _buildActionChip(context, 'أريد حجز جلسة مع الشيخ'),
          ],
        ),
      ),
    );
  }

  Widget _buildActionChip(BuildContext context, String text) {
    return InkWell(
      onTap: () => context.read<AiChatCubit>().sendMessage(text),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(
            color: AppColors.primaryColor.withValues(alpha: 0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
            ),
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: AppColors.primaryColor,
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
      ),
    );
  }

  Widget _buildMessageList(AiChatState state) {
    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(16.w, kToolbarHeight + 50.h, 16.w, 20.h),
      itemCount: state.messages.length,
      itemBuilder: (context, index) {
        final message = state.messages[index];
        return _buildPremiumBubble(message);
      },
    );
  }

  Widget _buildPremiumBubble(ChatMessage message) {
    final isUser = message.sender == MessageSender.user;
    return Align(
      alignment: isUser ? Alignment.centerLeft : Alignment.centerRight,
      child: Column(
        crossAxisAlignment: isUser
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        children: [
          Container(
            margin: EdgeInsets.only(
              bottom: 4.h,
              left: isUser ? 0 : 40.w,
              right: isUser ? 40.w : 0,
            ),
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: isUser ? AppColors.primaryColor : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.r),
                topRight: Radius.circular(20.r),
                bottomLeft: isUser ? Radius.zero : Radius.circular(20.r),
                bottomRight: isUser ? Radius.circular(20.r) : Radius.zero,
              ),
              boxShadow: [
                BoxShadow(
                  color: isUser
                      ? AppColors.primaryColor.withValues(alpha: 0.15)
                      : Colors.black.withValues(alpha: 0.04),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: isUser
                ? Text(
                    message.text,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontFamily: 'Cairo',
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                : MarkdownBody(
                    data: message.text,
                    styleSheet: MarkdownStyleSheet(
                      p: TextStyle(
                        color: const Color(0xFF1E293B),
                        fontSize: 13.sp,
                        fontFamily: 'Cairo',
                        height: 1.6,
                      ),
                      h1: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                      strong: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: 16.h, left: 4.w, right: 4.w),
            child: Text(
              intl.DateFormat('hh:mm a').format(message.timestamp),
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 9.sp,
                fontFamily: 'Cairo',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomArea(AiChatState state, AiChatCubit cubit) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 30.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          if (state.isTyping) _buildTypingIndicator(),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                  child: TextField(
                    controller: _controller,
                    maxLines: null,
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالتك هنا...',
                      hintStyle: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 13.sp,
                        fontFamily: 'Cairo',
                      ),
                      border: InputBorder.none,
                    ),
                    style: TextStyle(fontSize: 14.sp, fontFamily: 'Cairo'),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              GestureDetector(
                onTap: () {
                  if (_controller.text.isNotEmpty) {
                    cubit.sendMessage(_controller.text);
                    _controller.clear();
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryColor.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.send_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'ورتل يفكر الآن...',
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.primaryColor.withValues(alpha: 0.7),
              fontFamily: 'Cairo',
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
