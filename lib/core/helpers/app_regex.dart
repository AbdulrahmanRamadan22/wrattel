class AppRegex {
  AppRegex._();

  static bool isEmailValid(String email) {
    return RegExp(r'^.+@[a-zA-Z]+\.{1}[a-zA-Z]+(\.{0,1}[a-zA-Z]+)$')
        .hasMatch(email);
  }

  // ← باسورد أسهل: 8 أحرف + حرف واحد + رقم واحد على الأقل
  static bool isPasswordValid(String password) {
    return hasMinLength(password) && hasLetter(password) && hasNumber(password);
  }

  static bool isPhoneValid(String value) =>
    RegExp(r'^\+?[0-9]{7,15}$').hasMatch(value);

  static bool isPhoneNumberValid(String phoneNumber) {
    return RegExp(r'^(010|011|012|015)[0-9]{8}$').hasMatch(phoneNumber);
  }

  // ─── Password Rules ──────────────────────────────────────────────────────

  static bool hasMinLength(String password) => password.length >= 8;

  static bool hasLetter(String password) =>
      RegExp(r'[a-zA-Z]').hasMatch(password);

  static bool hasNumber(String password) =>
      RegExp(r'[0-9]').hasMatch(password);
}