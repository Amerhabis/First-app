import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  static const String _languageKey = 'language_code';
  
  Locale _locale = const Locale('ar');
  
  Locale get locale => _locale;
  
  bool get isArabic => _locale.languageCode == 'ar';
  bool get isEnglish => _locale.languageCode == 'en';
  
  String get languageName => isArabic ? 'العربية' : 'English';
  String get languageCode => _locale.languageCode;

  LanguageProvider() {
    _loadLanguage();
  }

  // Load language from shared preferences
  Future<void> _loadLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString(_languageKey) ?? 'ar';
      _locale = Locale(languageCode);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading language: $e');
    }
  }

  // Save language to shared preferences
  Future<void> _saveLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, _locale.languageCode);
    } catch (e) {
      debugPrint('Error saving language: $e');
    }
  }

  // Set language
  Future<void> setLanguage(String languageCode) async {
    if (_locale.languageCode != languageCode) {
      _locale = Locale(languageCode);
      await _saveLanguage();
      notifyListeners();
    }
  }

  // Set Arabic language
  Future<void> setArabic() async {
    await setLanguage('ar');
  }

  // Set English language
  Future<void> setEnglish() async {
    await setLanguage('en');
  }

  // Toggle language
  Future<void> toggleLanguage() async {
    if (isArabic) {
      await setEnglish();
    } else {
      await setArabic();
    }
  }

  // Get text direction
  TextDirection get textDirection {
    return isArabic ? TextDirection.rtl : TextDirection.ltr;
  }

  // Get opposite text direction
  TextDirection get oppositeTextDirection {
    return isArabic ? TextDirection.ltr : TextDirection.rtl;
  }

  // Check if RTL
  bool get isRTL => textDirection == TextDirection.rtl;

  // Check if LTR
  bool get isLTR => textDirection == TextDirection.ltr;

  // Get language flag emoji
  String get languageFlag {
    return isArabic ? '🇸🇦' : '🇺🇸';
  }

  // Get language icon
  IconData get languageIcon {
    return Icons.language;
  }

  // Get supported locales
  static List<Locale> get supportedLocales {
    return const [
      Locale('ar'),
      Locale('en'),
    ];
  }

  // Get language display name
  String getLanguageDisplayName(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return 'العربية';
      case 'en':
        return 'English';
      default:
        return languageCode;
    }
  }

  // Get localized text based on current language
  String getLocalizedText({
    required String arabic,
    required String english,
  }) {
    return isArabic ? arabic : english;
  }

  // Format date based on current language
  String formatDate(DateTime date) {
    if (isArabic) {
      // Arabic date format
      final months = [
        'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
        'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } else {
      // English date format
      final months = [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    }
  }

  // Format time based on current language
  String formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = isArabic 
        ? (time.period == DayPeriod.am ? 'ص' : 'م')
        : (time.period == DayPeriod.am ? 'AM' : 'PM');
    
    return '$hour:$minute $period';
  }

  // Get day name
  String getDayName(int weekday) {
    if (isArabic) {
      const days = [
        'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 
        'الجمعة', 'السبت', 'الأحد'
      ];
      return days[weekday - 1];
    } else {
      const days = [
        'Monday', 'Tuesday', 'Wednesday', 'Thursday',
        'Friday', 'Saturday', 'Sunday'
      ];
      return days[weekday - 1];
    }
  }

  // Get month name
  String getMonthName(int month) {
    if (isArabic) {
      const months = [
        'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
        'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
      ];
      return months[month - 1];
    } else {
      const months = [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ];
      return months[month - 1];
    }
  }

  // Get relative time string
  String getRelativeTimeString(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now);
    
    if (difference.inDays > 0) {
      if (difference.inDays == 1) {
        return isArabic ? 'غداً' : 'Tomorrow';
      } else {
        return isArabic 
            ? 'خلال ${difference.inDays} أيام'
            : 'In ${difference.inDays} days';
      }
    } else if (difference.inDays < 0) {
      final daysPast = difference.inDays.abs();
      if (daysPast == 1) {
        return isArabic ? 'أمس' : 'Yesterday';
      } else {
        return isArabic 
            ? 'منذ $daysPast أيام'
            : '$daysPast days ago';
      }
    } else {
      // Today
      if (difference.inHours > 0) {
        return isArabic 
            ? 'خلال ${difference.inHours} ساعات'
            : 'In ${difference.inHours} hours';
      } else if (difference.inHours < 0) {
        final hoursPast = difference.inHours.abs();
        return isArabic 
            ? 'منذ $hoursPast ساعات'
            : '$hoursPast hours ago';
      } else {
        return isArabic ? 'الآن' : 'Now';
      }
    }
  }
}

