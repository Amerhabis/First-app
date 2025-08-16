import 'package:hive_flutter/hive_flutter.dart';
import '../models/reminder.dart';
import '../models/note.dart';
import '../models/section.dart';

class DatabaseService {
  static const String _remindersBoxName = 'reminders';
  static const String _notesBoxName = 'notes';
  static const String _sectionsBoxName = 'sections';
  static const String _settingsBoxName = 'settings';

  // Singleton pattern
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // Hive boxes
  late Box<Reminder> _remindersBox;
  late Box<Note> _notesBox;
  late Box<Section> _sectionsBox;
  late Box _settingsBox;

  // Initialize database
  static Future<void> initialize() async {
    await Hive.initFlutter();
    
    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ReminderAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(PriorityAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(NoteAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(SectionAdapter());
    }

    // Open boxes
    final instance = DatabaseService._instance;
    instance._remindersBox = await Hive.openBox<Reminder>(_remindersBoxName);
    instance._notesBox = await Hive.openBox<Note>(_notesBoxName);
    instance._sectionsBox = await Hive.openBox<Section>(_sectionsBoxName);
    instance._settingsBox = await Hive.openBox(_settingsBoxName);

    // Initialize default sections if empty
    if (instance._sectionsBox.isEmpty) {
      await instance._initializeDefaultSections();
    }
  }

  // Initialize default sections
  Future<void> _initializeDefaultSections() async {
    final defaultSections = Section.getDefaultSections();
    for (final section in defaultSections) {
      await _sectionsBox.put(section.id, section);
    }
  }

  // Reminder operations
  Future<void> addReminder(Reminder reminder) async {
    await _remindersBox.put(reminder.id, reminder);
  }

  Future<void> updateReminder(Reminder reminder) async {
    await _remindersBox.put(reminder.id, reminder);
  }

  Future<void> deleteReminder(String id) async {
    await _remindersBox.delete(id);
  }

  Reminder? getReminder(String id) {
    return _remindersBox.get(id);
  }

  List<Reminder> getAllReminders() {
    return _remindersBox.values.toList();
  }

  List<Reminder> getRemindersBySection(String sectionId) {
    return _remindersBox.values
        .where((reminder) => reminder.sectionId == sectionId)
        .toList();
  }

  List<Reminder> getTodayReminders() {
    final now = DateTime.now();
    return _remindersBox.values
        .where((reminder) =>
            reminder.dateTime.year == now.year &&
            reminder.dateTime.month == now.month &&
            reminder.dateTime.day == now.day)
        .toList();
  }

  List<Reminder> getUpcomingReminders() {
    final now = DateTime.now();
    return _remindersBox.values
        .where((reminder) => reminder.dateTime.isAfter(now) && !reminder.isCompleted)
        .toList();
  }

  List<Reminder> getOverdueReminders() {
    final now = DateTime.now();
    return _remindersBox.values
        .where((reminder) => reminder.dateTime.isBefore(now) && !reminder.isCompleted)
        .toList();
  }

  List<Reminder> getCompletedReminders() {
    return _remindersBox.values
        .where((reminder) => reminder.isCompleted)
        .toList();
  }

  // Note operations
  Future<void> addNote(Note note) async {
    await _notesBox.put(note.id, note);
  }

  Future<void> updateNote(Note note) async {
    await _notesBox.put(note.id, note);
  }

  Future<void> deleteNote(String id) async {
    await _notesBox.delete(id);
  }

  Note? getNote(String id) {
    return _notesBox.get(id);
  }

  List<Note> getAllNotes() {
    return _notesBox.values.toList();
  }

  List<Note> getNotesBySection(String sectionId) {
    return _notesBox.values
        .where((note) => note.sectionId == sectionId)
        .toList();
  }

  List<Note> getPinnedNotes() {
    return _notesBox.values
        .where((note) => note.isPinned)
        .toList();
  }

  // Section operations
  Future<void> addSection(Section section) async {
    await _sectionsBox.put(section.id, section);
  }

  Future<void> updateSection(Section section) async {
    await _sectionsBox.put(section.id, section);
  }

  Future<void> deleteSection(String id) async {
    // Don't delete default sections
    final section = _sectionsBox.get(id);
    if (section != null && !section.isDefault) {
      // Move all reminders and notes to default section
      final defaultSection = _sectionsBox.values.firstWhere(
        (s) => s.isDefault,
        orElse: () => Section.getDefaultSections().first,
      );

      // Update reminders
      final reminders = getRemindersBySection(id);
      for (final reminder in reminders) {
        final updatedReminder = reminder.copyWith(sectionId: defaultSection.id);
        await updateReminder(updatedReminder);
      }

      // Update notes
      final notes = getNotesBySection(id);
      for (final note in notes) {
        final updatedNote = note.copyWith(sectionId: defaultSection.id);
        await updateNote(updatedNote);
      }

      await _sectionsBox.delete(id);
    }
  }

  Section? getSection(String id) {
    return _sectionsBox.get(id);
  }

  List<Section> getAllSections() {
    final sections = _sectionsBox.values.toList();
    sections.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return sections;
  }

  // Settings operations
  Future<void> setSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  T? getSetting<T>(String key, {T? defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue) as T?;
  }

  Future<void> deleteSetting(String key) async {
    await _settingsBox.delete(key);
  }

  // Search operations
  List<Reminder> searchReminders(String query) {
    final lowerQuery = query.toLowerCase();
    return _remindersBox.values
        .where((reminder) =>
            reminder.title.toLowerCase().contains(lowerQuery) ||
            reminder.description.toLowerCase().contains(lowerQuery))
        .toList();
  }

  List<Note> searchNotes(String query) {
    final lowerQuery = query.toLowerCase();
    return _notesBox.values
        .where((note) => note.containsSearchTerm(lowerQuery))
        .toList();
  }

  // Statistics
  int get totalReminders => _remindersBox.length;
  int get totalNotes => _notesBox.length;
  int get totalSections => _sectionsBox.length;
  int get completedRemindersCount => getCompletedReminders().length;
  int get pendingRemindersCount => _remindersBox.values.where((r) => !r.isCompleted).length;
  int get overdueRemindersCount => getOverdueReminders().length;

  // Backup and restore
  Map<String, dynamic> exportData() {
    return {
      'reminders': _remindersBox.values.map((r) => r.toJson()).toList(),
      'notes': _notesBox.values.map((n) => n.toJson()).toList(),
      'sections': _sectionsBox.values.map((s) => s.toJson()).toList(),
      'settings': Map<String, dynamic>.from(_settingsBox.toMap()),
      'exportDate': DateTime.now().toIso8601String(),
    };
  }

  Future<void> importData(Map<String, dynamic> data) async {
    try {
      // Clear existing data (except default sections)
      await _remindersBox.clear();
      await _notesBox.clear();
      
      // Import sections
      if (data['sections'] != null) {
        await _sectionsBox.clear();
        for (final sectionData in data['sections']) {
          final section = Section.fromJson(sectionData);
          await _sectionsBox.put(section.id, section);
        }
      }

      // Import reminders
      if (data['reminders'] != null) {
        for (final reminderData in data['reminders']) {
          final reminder = Reminder.fromJson(reminderData);
          await _remindersBox.put(reminder.id, reminder);
        }
      }

      // Import notes
      if (data['notes'] != null) {
        for (final noteData in data['notes']) {
          final note = Note.fromJson(noteData);
          await _notesBox.put(note.id, note);
        }
      }

      // Import settings
      if (data['settings'] != null) {
        for (final entry in data['settings'].entries) {
          await _settingsBox.put(entry.key, entry.value);
        }
      }
    } catch (e) {
      throw Exception('Failed to import data: $e');
    }
  }

  // Close database
  Future<void> close() async {
    await _remindersBox.close();
    await _notesBox.close();
    await _sectionsBox.close();
    await _settingsBox.close();
  }
}

