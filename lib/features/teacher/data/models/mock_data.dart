// lib/features/teacher/data/mock/teacher_mock_data.dart

import 'package:wrattel/features/teacher/data/models/teacher_model.dart';

class TeacherMockData {
  TeacherMockData._();

  static const List<TeacherModel> teachers = [
    TeacherModel(
      name: 'الشيخ أحمد محمد',
      specialty: 'تجويد وقراءات | حفص عن عاصم',
      rating: 4.9,
      imageUrl: 'https://randomuser.me/api/portraits/men/1.jpg',
      nationality: 'مصر',
      status: 'active',
      statusText: 'نشط الآن',
      isOnline: true,
      isFavorite: true,
      language: 'العربية',
      riwaya: 'حفص عن عاصم',
    ),
    TeacherModel(
      name: 'الشيخ خالد الفهد',
      specialty: 'تصحيح تلاوة | إجازات قرآنية',
      rating: 4.8,
      imageUrl: 'https://randomuser.me/api/portraits/men/33.jpg',
      nationality: 'السعودية',
      status: 'busy',
      statusText: 'في جلسة الآن',
      isOnline: true,
      isFavorite: false,
      language: 'العربية',
      riwaya: 'ورش عن نافع',
    ),
    TeacherModel(
      name: 'الشيخ محمود علي',
      specialty: 'إجازة في القرآن الكريم',
      rating: 5.0,
      imageUrl: 'https://randomuser.me/api/portraits/men/55.jpg',
      nationality: 'المغرب',
      status: 'offline',
      statusText: 'منذ ساعتين',
      isOnline: false,
      isFavorite: true,
      language: 'العربية، الفرنسية',
      riwaya: 'قالون عن نافع',
    ),
    TeacherModel(
      name: 'الشيخ عمر يوسف',
      specialty: 'قاعدة نورانية | تأسيس',
      rating: 4.7,
      imageUrl: 'https://randomuser.me/api/portraits/men/22.jpg',
      nationality: 'مصر',
      status: 'active',
      statusText: 'نشط الآن',
      isOnline: true,
      isFavorite: false,
      language: 'العربية، الإنجليزية',
      riwaya: 'حفص عن عاصم',
    ),
    TeacherModel(
      name: 'الشيخ عبدالله عمر',
      specialty: 'مقامات صوتية | تحسين صوت',
      rating: 4.9,
      imageUrl: 'https://randomuser.me/api/portraits/men/13.jpg',
      nationality: 'الأردن',
      status: 'busy',
      statusText: 'مشغول',
      isOnline: true,
      isFavorite: false,
      language: 'العربية',
      riwaya: 'الدوري عن الكسائي',
    ),
  ];
}