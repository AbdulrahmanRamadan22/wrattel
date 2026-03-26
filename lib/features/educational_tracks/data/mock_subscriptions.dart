class TrackSubscription {
  final String id;
  final String sheikhName;
  final String sheikhImage;
  final String packageName;
  final double progress;
  final String nextSession;

  TrackSubscription({
    required this.id,
    required this.sheikhName,
    required this.sheikhImage,
    required this.packageName,
    required this.progress,
    required this.nextSession,
  });
}

// Mock Data
// Mock Data scenarios for testing business logic
final List<TrackSubscription> mockSubscriptions = [
  TrackSubscription(
    id: '1',
    sheikhName: 'الشيخ عبد الرحمن السديس',
    sheikhImage: 'https://randomuser.me/api/portraits/men/1.jpg',
    packageName: 'باقة الحفظ المكثف',
    progress: 0.65,
    nextSession: 'غداً 05:30 م',
  ),
  // TrackSubscription(
  //   id: '2',
  //   sheikhName: 'الشيخ ماهر المعيقلي',
  //   sheikhImage: 'https://randomuser.me/api/portraits/men/2.jpg',
  //   packageName: 'باقة المراجعة الأسبوعية',
  //   progress: 0.30,
  //   nextSession: 'الأحد 04:00 م',
  // ),
  // TrackSubscription(
  //   id: '3',
  //   sheikhName: 'الشيخ مشاري العفاسي',
  //   sheikhImage: 'https://randomuser.me/api/portraits/men/3.jpg',
  //   packageName: 'باقة تصحيح التلاوة',
  //   progress: 0.15,
  //   nextSession: 'الإثنين 08:00 م',
  // ),
];

// NOTE: To test "Not Subscribed" state, comment out items in list above.
// To test "Single Subscription", leave one item.
// To test "Multiple Subscriptions", leave more than one item.
// To test "Foundation Exclusivity", make sure packageName contains "تأسيس".
