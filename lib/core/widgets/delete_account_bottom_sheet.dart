import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shows the confirmation bottom sheet for account deletion
/// matching the exact design and warning points requested.
void showDeleteAccountBottomSheet(
  BuildContext context, {
  required VoidCallback onConfirm,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 28.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Drag handle bar
            Container(
              width: 44.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 20.h),

            // Red circular icon with double ring effect
            Container(
              width: 76.w,
              height: 76.w,
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Container(
                width: 52.w,
                height: 52.w,
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.white,
                  size: 28.sp,
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // Title
            Text(
              'حذف الحساب نهائياً',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 20.sp,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),

            // Subtitle
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Text(
                'هل أنت متأكد من رغبتك في حذف حسابك نهائياً؟ يرجى قراءة ما يترتب على هذا الإجراء بعناية:',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16.h),

            // Warning Box
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5F5),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: const Color(0xFFFECDD3),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  _buildWarningItem('سيتم مسح جميع بياناتك وملفك الشخصي وسجلاتك نهائياً.'),
                  SizedBox(height: 10.h),
                  _buildWarningItem('ستفقد إمكانية الوصول إلى رصيد المحفظة أو الجلسات السابقة.'),
                  SizedBox(height: 10.h),
                  _buildWarningItem('هذا الإجراء نهائي وتدميري ولا يمكن التراجع عنه مطلقاً.'),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Bottom action buttons
            Row(
              children: [
                // إلغاء (Cancel)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                      padding: EdgeInsets.symmetric(vertical: 13.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'إلغاء',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF475569),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),

                // نعم، احذف حسابي الآن (Confirm delete)
                Expanded(
                  flex: 1,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      onConfirm();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4444),
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: 13.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    child: Text(
                      'نعم، احذف حسابي الآن',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _buildWarningItem(String text) {
  return Row(
    children: [
      Expanded(
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF991B1B),
            height: 1.4,
          ),
        ),
      ),
      SizedBox(width: 8.w),
      Icon(
        Icons.error_outline_rounded,
        color: const Color(0xFFEF4444),
        size: 18.sp,
      ),
    ],
  );
}

/// A professional chic button for deleting the account,
/// matching the exact styling in the design.
class DeleteAccountButton extends StatelessWidget {
  final VoidCallback onTap;

  const DeleteAccountButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        width: double.infinity,
        height: 54.h,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F2),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFFFECDD3),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.delete_forever_rounded,
              color: const Color(0xFFE11D48),
              size: 22.sp,
            ),
            SizedBox(width: 8.w),
            Text(
              'حذف الحساب',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFE11D48),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

