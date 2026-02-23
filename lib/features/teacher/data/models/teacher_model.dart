class TeacherModel {
  final String name;
  final String specialty;
  final double rating;
  final String imageUrl;
  final String nationality;
  final String status;
  final String statusText;
  final bool isOnline;
  final bool isFavorite;
  final String language;
  final String riwaya;
  final String? lastSeen;
  final int initialTabIndex;

  const TeacherModel({
    required this.name,
    required this.specialty,
    required this.rating,
    required this.imageUrl,
    required this.nationality,
    required this.status,
    required this.statusText,
    required this.isOnline,
    required this.isFavorite,
    required this.language,
    required this.riwaya,
    this.lastSeen,
    this.initialTabIndex = 0,
  });
}