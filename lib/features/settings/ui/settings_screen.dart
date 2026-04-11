import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/widgets/show_error_dialog.dart';
import 'package:wrattel/core/widgets/show_loading_dialog.dart';
import 'package:wrattel/features/auth/logic/auth_cubit.dart';
import 'package:wrattel/features/auth/logic/auth_state.dart';
import 'package:wrattel/features/auth/logic/user_global_cubit.dart';
import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreference();
  }

  void _loadNotificationPreference() {
    final enabled = SharedPrefHelper.getData(key: SharedPrefKeys.notificationsEnabled);
    if (enabled != null) {
      setState(() => _notificationsEnabled = enabled);
    }
  }

  void _onNotificationsChanged(bool value) {
    setState(() => _notificationsEnabled = value);
    SharedPrefHelper.saveData(key: SharedPrefKeys.notificationsEnabled, value: value);
  }

  void _onDeleteAccountPressed() {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
          title: const Text('حذف الحساب', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text(
            'هل أنت متأكد أنك تريد حذف حسابك؟ هذا الإجراء نهائي وسيؤدي لمسح كافة بياناتك.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('إلغاء', style: TextStyle(color: Colors.grey[600])),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<AuthCubit>().deleteAccount();
              },
              child: const Text('حذف الآن', style: TextStyle(color: AppColors.errorColor, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Ultra-clean background
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is DeleteAccountLoading) {
            showLoadingDialog(context);
          } else if (state is DeleteAccountSuccess) {
            context.pop();
            context.pushNamedAndRemoveUntil(RoutesName.loginScreen, predicate: (route) => false);
          } else if (state is DeleteAccountFailure) {
            context.pop();
            setupErrorState(context, state.error);
          }
        },
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Premium Header ───────────────────────────────────────────────
            _buildSliverAppBar(),

            // ── Settings Content ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 60.h),
                child: Column(
                  children: [
                    _buildSection([
                      _buildSettingTile(
                        icon: Icons.lock_open_rounded,
                        title: 'تغيير كلمة المرور',
                        subtitle: 'تأمين حسابك بكلمة مرور جديدة',
                        iconBgColor: const Color(0xFFE0F2F1),
                        iconColor: AppColors.primaryColor,
                        onTap: () => context.pushNamed(RoutesName.changePasswordScreen),
                      ),
                      _buildSettingTile(
                        icon: Icons.notifications_none_rounded,
                        title: 'الإشعارات',
                        subtitle: 'التحكم في التنبيهات والرسائل',
                        iconBgColor: const Color(0xFFE3F2FD),
                        iconColor: Colors.blue,
                        trailing: Switch.adaptive(
                          value: _notificationsEnabled,
                          onChanged: _onNotificationsChanged,
                          activeTrackColor: AppColors.primaryColor,
                        ),
                      ),
                    ]),
                    SizedBox(height: 24.h),
                    _buildSection([
                      _buildSettingTile(
                        icon: Icons.info_outline_rounded,
                        title: 'عن التطبيق',
                        subtitle: 'إصدار التطبيق ومعلومات المنصة',
                        iconBgColor: const Color(0xFFE0F2F1),
                        iconColor: AppColors.primaryColor,
                        onTap: () => context.pushNamed(RoutesName.aboutScreen),
                      ),
                      _buildSettingTile(
                        icon: Icons.headset_mic_rounded,
                        title: 'تواصل معنا',
                        subtitle: 'الدعم الفني وخدمة العملاء',
                        iconBgColor: const Color(0xFFE3F2FD),
                        iconColor: Colors.blue[700]!,
                        onTap: () => context.pushNamed(RoutesName.contactUsScreen),
                      ),
                    ]),
                    SizedBox(height: 24.h),
                    _buildSection([
                      _buildSettingTile(
                        icon: Icons.description_rounded,
                        title: 'شروط الاستخدام',
                        subtitle: 'القواعد والسياسات المنظمة للمنصة',
                        iconBgColor: const Color(0xFFFFF3E0),
                        iconColor: Colors.orange,
                        onTap: () => context.pushNamed(RoutesName.termsScreen),
                      ),
                      _buildSettingTile(
                        icon: Icons.privacy_tip_rounded,
                        title: 'سياسة الخصوصية',
                        subtitle: 'كيفية حماية بياناتك ومعلوماتك',
                        iconBgColor: const Color(0xFFF3E5F5),
                        iconColor: Colors.purple,
                        onTap: () => context.pushNamed(RoutesName.privacyPolicyScreen),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 220.h,
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.primaryColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => context.pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(gradient: AppColors.primaryGradient),
          child: BlocBuilder<UserGlobalCubit, UserGlobalState>(
            builder: (context, state) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 40.h),
                  Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: CircleAvatar(
                      radius: 45.r,
                      backgroundColor: AppColors.lightMint,
                      backgroundImage: state.userPhoto.isNotEmpty ? CachedNetworkImageProvider(state.userPhoto) : null,
                      child: state.userPhoto.isEmpty
                          ? Icon(Icons.person_rounded, size: 50.r, color: AppColors.primaryColor)
                          : null,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    state.userName.isNotEmpty ? state.userName : 'طالب رتّل',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  Text(
                    'طالب معتمـد',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.white.withValues(alpha: 0.8),
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSection(List<Widget> tiles) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(children: tiles),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required Color iconBgColor,
    required Color iconColor,
    VoidCallback? onTap,
    Widget? trailing,
    bool showArrow = true,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      leading: Container(
        width: 48.w,
        height: 48.w,
        decoration: BoxDecoration(color: iconBgColor, borderRadius: BorderRadius.circular(14.r)),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15.sp,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF1E293B),
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
            )
          : null,
      trailing: trailing ?? (showArrow ? Icon(Icons.arrow_forward_ios_rounded, size: 14.sp, color: Colors.grey[400]) : null),
    );
  }
}
