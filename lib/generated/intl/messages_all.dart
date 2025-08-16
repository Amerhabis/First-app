// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ar locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ar';

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "appTitle": MessageLookupByLibrary.simpleMessage("تطبيقي للتذكيرات والملاحظات"),
        "home": MessageLookupByLibrary.simpleMessage("الرئيسية"),
        "reminders": MessageLookupByLibrary.simpleMessage("التذكيرات"),
        "notes": MessageLookupByLibrary.simpleMessage("الملاحظات"),
        "sections": MessageLookupByLibrary.simpleMessage("الأقسام"),
        "settings": MessageLookupByLibrary.simpleMessage("الإعدادات"),
        "search": MessageLookupByLibrary.simpleMessage("البحث"),
        "addReminder": MessageLookupByLibrary.simpleMessage("إضافة تذكير"),
        "addNote": MessageLookupByLibrary.simpleMessage("إضافة ملاحظة"),
        "addSection": MessageLookupByLibrary.simpleMessage("إضافة قسم"),
        "title": MessageLookupByLibrary.simpleMessage("العنوان"),
        "description": MessageLookupByLibrary.simpleMessage("الوصف"),
        "date": MessageLookupByLibrary.simpleMessage("التاريخ"),
        "time": MessageLookupByLibrary.simpleMessage("الوقت"),
        "save": MessageLookupByLibrary.simpleMessage("حفظ"),
        "cancel": MessageLookupByLibrary.simpleMessage("إلغاء"),
        "today": MessageLookupByLibrary.simpleMessage("اليوم"),
        "noReminders": MessageLookupByLibrary.simpleMessage("لا توجد تذكيرات"),
        "searchHint": MessageLookupByLibrary.simpleMessage("ابحث عن التذكيرات والملاحظات..."),
        "language": MessageLookupByLibrary.simpleMessage("اللغة"),
        "theme": MessageLookupByLibrary.simpleMessage("المظهر"),
        "lightTheme": MessageLookupByLibrary.simpleMessage("فاتح"),
        "darkTheme": MessageLookupByLibrary.simpleMessage("داكن"),
        "systemTheme": MessageLookupByLibrary.simpleMessage("النظام"),
      };
}

Future<bool> initializeMessages(String localeName) async {
  final availableLocales = ['ar', 'en'];
  
  if (!availableLocales.contains(localeName)) {
    localeName = 'ar'; // Default to Arabic
  }
  
  // For simplicity, we'll use the same messages for both locales
  // In a real app, you'd have separate message files for each locale
  return true;
}

