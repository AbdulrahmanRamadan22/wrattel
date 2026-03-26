// core/helpers/app_validators.dart

import 'app_regex.dart';

class AppValidators {
  const AppValidators._();

  // ── Email ──────────────────────────────────────────────────────────────────

  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'البريد الإلكتروني مطلوب';
    if (!AppRegex.isEmailValid(value)) return 'البريد الإلكتروني غير صحيح';
    return null;
  }

  // ── Password ───────────────────────────────────────────────────────────────

 static String? password(String? value) {
    if (value == null || value.isEmpty) return 'كلمة المرور مطلوبة';
    // if (!AppRegex.hasMinLength(value)) {
    //   return 'كلمة المرور يجب أن تحتوي على 8 أحرف على الأقل';
    // }
    // if (!AppRegex.hasLetter(value)) {
    //   return 'كلمة المرور يجب أن تحتوي على حرف واحد على الأقل';
    // }
    // if (!AppRegex.hasNumber(value)) {
    //   return 'كلمة المرور يجب أن تحتوي على رقم واحد على الأقل';
    // }
    return null;
  }

  // ── Confirm Password ───────────────────────────────────────────────────────

  static String? Function(String?) confirmPassword(String? password) {
    return (String? value) {
      if (value == null || value.isEmpty) return 'تأكيد كلمة المرور مطلوب';
      if (value != password) return 'كلمة المرور غير متطابقة';
      return null;
    };
  }

  // ── Name ───────────────────────────────────────────────────────────────────

  static String? name(String? value) {
    if (value == null || value.isEmpty) return 'الاسم مطلوب';
    if (value.trim().length < 3) return 'الاسم يجب أن يكون 3 أحرف على الأقل';
    return null;
  }

  // ── Phone ──────────────────────────────────────────────────────────────────

  // static String? phone(String? value) {
  //   if (value == null || value.isEmpty) return 'رقم الهاتف مطلوب';
  //   if (!AppRegex.isPhoneValid(value)) return 'رقم الهاتف غير صحيح';
  //   return null;
  // }

  static String? phone(String? value) {
  if (value == null || value.isEmpty) return 'رقم الهاتف مطلوب';
  if (!AppRegex.isPhoneValid(value)) return 'رقم الهاتف غير صحيح';
  return null;
}

  // ── Required (generic) ────────────────────────────────────────────────────

  static String? Function(String?) required(String fieldName) {
    return (String? value) {
      if (value == null || value.isEmpty) return '$fieldName مطلوب';
      return null;
    };
  }
}
