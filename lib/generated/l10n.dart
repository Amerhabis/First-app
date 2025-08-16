// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(_current != null,
        'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.');
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(instance != null,
        'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?');
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of(context, S);
  }

  /// `تطبيقي للتذكيرات والملاحظات`
  String get appTitle {
    return Intl.message(
      'تطبيقي للتذكيرات والملاحظات',
      name: 'appTitle',
      desc: '',
      args: [],
    );
  }

  /// `الرئيسية`
  String get home {
    return Intl.message(
      'الرئيسية',
      name: 'home',
      desc: '',
      args: [],
    );
  }

  /// `التذكيرات`
  String get reminders {
    return Intl.message(
      'التذكيرات',
      name: 'reminders',
      desc: '',
      args: [],
    );
  }

  /// `الملاحظات`
  String get notes {
    return Intl.message(
      'الملاحظات',
      name: 'notes',
      desc: '',
      args: [],
    );
  }

  /// `الأقسام`
  String get sections {
    return Intl.message(
      'الأقسام',
      name: 'sections',
      desc: '',
      args: [],
    );
  }

  /// `الإعدادات`
  String get settings {
    return Intl.message(
      'الإعدادات',
      name: 'settings',
      desc: '',
      args: [],
    );
  }

  /// `البحث`
  String get search {
    return Intl.message(
      'البحث',
      name: 'search',
      desc: '',
      args: [],
    );
  }

  /// `إضافة تذكير`
  String get addReminder {
    return Intl.message(
      'إضافة تذكير',
      name: 'addReminder',
      desc: '',
      args: [],
    );
  }

  /// `إضافة ملاحظة`
  String get addNote {
    return Intl.message(
      'إضافة ملاحظة',
      name: 'addNote',
      desc: '',
      args: [],
    );
  }

  /// `إضافة قسم`
  String get addSection {
    return Intl.message(
      'إضافة قسم',
      name: 'addSection',
      desc: '',
      args: [],
    );
  }

  /// `العنوان`
  String get title {
    return Intl.message(
      'العنوان',
      name: 'title',
      desc: '',
      args: [],
    );
  }

  /// `الوصف`
  String get description {
    return Intl.message(
      'الوصف',
      name: 'description',
      desc: '',
      args: [],
    );
  }

  /// `التاريخ`
  String get date {
    return Intl.message(
      'التاريخ',
      name: 'date',
      desc: '',
      args: [],
    );
  }

  /// `الوقت`
  String get time {
    return Intl.message(
      'الوقت',
      name: 'time',
      desc: '',
      args: [],
    );
  }

  /// `حفظ`
  String get save {
    return Intl.message(
      'حفظ',
      name: 'save',
      desc: '',
      args: [],
    );
  }

  /// `إلغاء`
  String get cancel {
    return Intl.message(
      'إلغاء',
      name: 'cancel',
      desc: '',
      args: [],
    );
  }

  /// `اليوم`
  String get today {
    return Intl.message(
      'اليوم',
      name: 'today',
      desc: '',
      args: [],
    );
  }

  /// `لا توجد تذكيرات`
  String get noReminders {
    return Intl.message(
      'لا توجد تذكيرات',
      name: 'noReminders',
      desc: '',
      args: [],
    );
  }

  /// `ابحث عن التذكيرات والملاحظات...`
  String get searchHint {
    return Intl.message(
      'ابحث عن التذكيرات والملاحظات...',
      name: 'searchHint',
      desc: '',
      args: [],
    );
  }

  /// `اللغة`
  String get language {
    return Intl.message(
      'اللغة',
      name: 'language',
      desc: '',
      args: [],
    );
  }

  /// `المظهر`
  String get theme {
    return Intl.message(
      'المظهر',
      name: 'theme',
      desc: '',
      args: [],
    );
  }

  /// `فاتح`
  String get lightTheme {
    return Intl.message(
      'فاتح',
      name: 'lightTheme',
      desc: '',
      args: [],
    );
  }

  /// `داكن`
  String get darkTheme {
    return Intl.message(
      'داكن',
      name: 'darkTheme',
      desc: '',
      args: [],
    );
  }

  /// `النظام`
  String get systemTheme {
    return Intl.message(
      'النظام',
      name: 'systemTheme',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'ar'),
      Locale.fromSubtags(languageCode: 'en'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}

