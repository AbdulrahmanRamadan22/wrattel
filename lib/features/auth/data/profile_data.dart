class ProfileData {
  const ProfileData._();

  static const List<String> countries = [
    'المملكة العربية السعودية', 'مصر', 'الإمارات العربية المتحدة',
    'الكويت', 'قطر', 'البحرين', 'عُمان', 'الأردن', 'العراق',
    'سوريا', 'لبنان', 'فلسطين', 'اليمن', 'ليبيا', 'تونس',
    'الجزائر', 'المغرب', 'السودان', 'موريتانيا', 'الصومال',
  ];

  // ✅ genders رجعت List مش Map
  static const List<String> genders = ['ذكر', 'أنثى'];

  // ✅ Map منفصل للتحويل للـ API
  static const Map<String, String> genderApiMap = {
    'ذكر': 'male',
    'أنثى': 'female',
  };

  static const List<String> qualifications = [
    'ابتدائي', 'متوسط', 'ثانوي', 'دبلوم', 'بكالوريوس',
    'ماجستير', 'دكتوراه', 'شهادات عليا أخرى',
  ];

  static const List<String> professions = [
    'طالب', 'موظف حكومي', 'موظف قطاع خاص', 'عمل حر',
    'رجل أعمال', 'متقاعد', 'ربة منزل', 'غير موظف',
  ];
}