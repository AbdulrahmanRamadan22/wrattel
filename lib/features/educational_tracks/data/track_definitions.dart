import 'package:flutter/material.dart';

enum TrackCategory {
  foundation, // تأسيس القراءة والكتابة
  ijaza, // الإقراء والإجازة
  memorization, // التحفيظ والتلقين
  tajweed, // التجويد وتصحيح التلاوة
  review, // المراجعة والتثبيت
}

extension TrackRules on TrackCategory {
  /// Arabic Display Name
  String get title {
    switch (this) {
      case TrackCategory.foundation:
        return 'تأسيس القراءة والكتابة';
      case TrackCategory.ijaza:
        return 'الإقراء والإجازة';
      case TrackCategory.memorization:
        return 'التحفيظ والتلقين';
      case TrackCategory.tajweed:
        return 'التجويد وتصحيح التلاوة';
      case TrackCategory.review:
        return 'المراجعة والتثبيت';
    }
  }

  /// Concise name for cards/small UI
  String get shortTitle {
    switch (this) {
      case TrackCategory.foundation:
        return 'تأسيس';
      case TrackCategory.ijaza:
        return 'إجازة';
      case TrackCategory.memorization:
        return 'تحفيظ';
      case TrackCategory.tajweed:
        return 'تجويد';
      case TrackCategory.review:
        return 'مراجعة';
    }
  }

  /// Short Description
  String get description {
    switch (this) {
      case TrackCategory.foundation:
        return 'ابدأ رحلتك في تعلم القراءة الصحيحة';
      case TrackCategory.ijaza:
        return 'تعلم القراءات العشر مع شيوخ مجازين';
      case TrackCategory.memorization:
        return 'احفظ القرآن الكريم مع شيوخ متخصصين';
      case TrackCategory.tajweed:
        return 'تعلم أحكام التجويد وتطبيقها عملياً';
      case TrackCategory.review:
        return 'راجع حفظك وأتقنه مع متابعة مستمرة';
    }
  }

  /// Whether specific teacher selection is restricted/fixed
  /// Fixed means:
  /// - Cannot change teacher directly (requires admin request)
  /// - No immediate calls (usually)
  bool get isFixedTeacher {
    return this == TrackCategory.foundation || this == TrackCategory.ijaza;
  }

  /// Whether immediate calls ("Call Now") are allowed
  bool get canImmediateCall {
    return this == TrackCategory.memorization ||
        this == TrackCategory.tajweed ||
        this == TrackCategory.review;
  }

  /// Whether booking appointments is allowed (Verified: ALL tracks allow booking)
  bool get canBooking => true;

  /// Whether this track is mutually exclusive with others (cannot be combined)
  bool get isExclusive {
    return this == TrackCategory.foundation;
  }

  /// Priority for auto-routing "Call Now" when multiple tracks are active
  /// Lower number = Higher priority
  /// 1. Review
  /// 2. Memorization
  /// 3. Tajweed
  /// Others: Not eligible for call now logic usually, but handled safely
  int get callPriority {
    switch (this) {
      case TrackCategory.review:
        return 1;
      case TrackCategory.memorization:
        return 2;
      case TrackCategory.tajweed:
        return 3;
      default:
        return 99; // Foundation & Ijaza do not support immediate call
    }
  }

  // UI Helpers
  Color get color {
    switch (this) {
      case TrackCategory.foundation:
        return const Color(0xFF0288D1);
      case TrackCategory.ijaza:
        return const Color(0xFF7B1FA2);
      case TrackCategory.memorization:
        return Colors.blue;
      case TrackCategory.tajweed:
        return const Color(0xFF10B981); // primaryColor approximation
      case TrackCategory.review:
        return Colors.red;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case TrackCategory.foundation:
        return const Color(0xFFE1F5FE);
      case TrackCategory.ijaza:
        return const Color(0xFFF3E5F5);
      case TrackCategory.memorization:
        return const Color(0xFFE3F2FD); // lightBlue
      case TrackCategory.tajweed:
         return const Color(0xFFE0F2F1); // lightMint
      case TrackCategory.review:
        return const Color(0xFFFFEBEE); // lightPink
    }
  }
  
  IconData get icon {
     switch (this) {
      case TrackCategory.foundation:
        return Icons.menu_book_rounded;
      case TrackCategory.ijaza:
        return Icons.library_books_rounded;
      case TrackCategory.memorization:
        return Icons.psychology_alt_rounded;
      case TrackCategory.tajweed:
        return Icons.auto_awesome_rounded;
      case TrackCategory.review:
        return Icons.replay_rounded;
    }
  }
}
