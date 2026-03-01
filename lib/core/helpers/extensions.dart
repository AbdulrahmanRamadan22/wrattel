import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

extension Navigation on BuildContext {
  Future<dynamic> pushNamed(String routeName, {Object? arguments}) {
    return Navigator.of(this).pushNamed(routeName, arguments: arguments);
  }

  Future<dynamic> pushReplacementNamed(String routeName, {Object? arguments}) {
    return Navigator.of(this)
        .pushReplacementNamed(routeName, arguments: arguments);
  }

  Future<dynamic> pushNamedAndRemoveUntil(String routeName,
      {Object? arguments, required RoutePredicate predicate}) {
    return Navigator.of(this)
        .pushNamedAndRemoveUntil(routeName, predicate, arguments: arguments);
  }

  void pop() => Navigator.of(this).pop();
}

extension StringExtension on String? {
  bool isNullOrEmpty() => this == null || this == "";

  /// Translates common currency codes to Arabic and converts digits to Arabic if needed.
  String get localizeCurrency {
    if (this == null || this!.isEmpty) return "";
    
    final Map<String, String> currencyMap = {
      // Arab Countries
      'SAR': 'ر.س',
      'AED': 'د.إ',
      'KWD': 'د.ك',
      'QAR': 'ر.ق',
      'BHD': 'د.ب',
      'OMR': 'ر.ع',
      'EGP': 'ج.م',
      'JOD': 'د.أ',
      'IQD': 'د.ع',
      'LBP': 'ل.ل',
      'SYP': 'ل.س',
      'LYD': 'د.ل',
      'TND': 'د.ت',
      'MAD': 'د.م',
      'DZD': 'د.ج',
      'SDG': 'ج.س',
      'YER': 'ر.ي',
      'SOS': 'ش.ص',
      'DJF': 'ف.ج',
      'KMF': 'ف.ق',
      'ILS': 'شيكل',

      // Global Currencies
      'USD': r'$',
      'EUR': '€',
      'GBP': '£',
      'JPY': 'ين',
      'CNY': 'يوان',
      'TRY': 'ل.ت',
      'RUB': 'روبل',
      'INR': 'روبية',
      'PKR': 'روبية',
      'CAD': 'د.كندي',
      'AUD': 'د.أسترالي',
      'CHF': 'فرنك',
      'SEK': 'كرونة',
      'NOK': 'كرونة',
      'DKK': 'كرونة',
      'NZD': 'د.نيوزيلندي',
      'SGD': 'د.سنغافوري',
      'HKD': 'د.هونج',
      'MXN': 'بيزو',
      'BRL': 'ريال',
      'ZAR': 'راند',
      'KRW': 'وون',
      'IDR': 'روبية',
      'MYR': 'رينغيت',
      'PHP': 'بيزو',
      'THB': 'بات',
      'VND': 'دونغ',
      'NGN': 'نايرا',
      'GHS': 'سيدي',
      'KES': 'شلن',

      // Symbols fallback
      'Fr': 'فرنك',
      '\$': 'دولار',
      '£': 'جنيه',
      '€': 'يورو',
    };

    return currencyMap[this!] ?? this!;
  }

  /// Converts English digits to Arabic digits (123 -> ١٢٣)
  String get toArabicDigits {
    if (this == null) return "";
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    String result = this!;
    for (int i = 0; i < english.length; i++) {
      result = result.replaceAll(english[i], arabic[i]);
    }
    return result;
  }

  /// Formats ISO date string to readable Arabic date (e.g., 28 فبراير 2026)
  String get formatToDate {
    if (this == null || this!.isEmpty) return "";
    try {
      final DateTime date = DateTime.parse(this!);
      final String formatted = DateFormat('d MMMM y', 'ar').format(date);
      return formatted.toArabicDigits;
    } catch (e) {
      return "";
    }
  }

  /// Formats ISO date string to readable Arabic time (e.g., 04:51 م)
  String get formatToTime {
    if (this == null || this!.isEmpty) return "";
    try {
      final DateTime date = DateTime.parse(this!);
      final String formatted = DateFormat('hh:mm a', 'ar').format(date);
      return formatted.toArabicDigits;
    } catch (e) {
      return "";
    }
  }
}

extension ListExtension<T> on List<T>? {
  bool isNullOrEmpty() => this == null || this!.isEmpty;
}