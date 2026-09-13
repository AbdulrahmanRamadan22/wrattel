class ProfileConstants {
  const ProfileConstants._();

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

  static const List<String> readingLevels = ['مبتدئ', 'متوسط', 'متقدم', 'محترف'];
  
  static const List<String> teacherLanguages = [
    'العربية', 'الإنجليزية', 'الفرنسية', 'الأردية'
  ];

  static const List<String> readingTracks = [
    'حفظ جديد', 'مراجعة', 'تصحيح تلاوة', 'تجويد', 'قراءات'
  ];

  static const List<String> memorizedAmounts = [
    'لا يوجد', 'أجزاء قصيرة', 'جزء واحد', '3 أجزاء', '5 أجزاء', 
    '10 أجزاء', '15 جزيء', '20 جزيء', 'القرآن كاملاً'
  ];

  static const List<String> readingTypes = ['حدر', 'تحقيق', 'ترتيل'];
  
  static const List<String> responseSpeeds = ['سريعة', 'بطيئة', 'عادية'];

  static const List<String> ageGroups = [
    'الأطفال (6-12)', 'المراهقون (13-17)', 'الشباب (18-35)', 'الكبار (36+)'
  ];
}