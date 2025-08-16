import 'package:flutter/material.dart';
import '../models/reminder.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class ReminderProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<Reminder> _reminders = [];
  List<Reminder> _filteredReminders = [];
  String _searchQuery = '';
  String? _selectedSectionId;
  Priority? _selectedPriority;
  bool? _selectedStatus; // true for completed, false for pending, null for all
  ReminderSortBy _sortBy = ReminderSortBy.dateTime;
  bool _sortAscending = true;

  // Getters
  List<Reminder> get reminders => _filteredReminders;
  List<Reminder> get allReminders => _reminders;
  String get searchQuery => _searchQuery;
  String? get selectedSectionId => _selectedSectionId;
  Priority? get selectedPriority => _selectedPriority;
  bool? get selectedStatus => _selectedStatus;
  ReminderSortBy get sortBy => _sortBy;
  bool get sortAscending => _sortAscending;

  // Statistics
  int get totalReminders => _reminders.length;
  int get completedReminders => _reminders.where((r) => r.isCompleted).length;
  int get pendingReminders => _reminders.where((r) => !r.isCompleted).length;
  int get overdueReminders => _reminders.where((r) => r.isOverdue).length;
  int get todayReminders => _reminders.where((r) => r.isToday).length;
  int get tomorrowReminders => _reminders.where((r) => r.isTomorrow).length;
  int get thisWeekReminders => _reminders.where((r) => r.isThisWeek).length;

  // Filtered lists
  List<Reminder> get todayRemindersList => _reminders.where((r) => r.isToday).toList();
  List<Reminder> get tomorrowRemindersList => _reminders.where((r) => r.isTomorrow).toList();
  List<Reminder> get thisWeekRemindersList => _reminders.where((r) => r.isThisWeek).toList();
  List<Reminder> get overdueRemindersList => _reminders.where((r) => r.isOverdue).toList();
  List<Reminder> get completedRemindersList => _reminders.where((r) => r.isCompleted).toList();
  List<Reminder> get pendingRemindersList => _reminders.where((r) => !r.isCompleted).toList();

  ReminderProvider() {
    loadReminders();
  }

  // Load all reminders from database
  Future<void> loadReminders() async {
    try {
      _reminders = _databaseService.getAllReminders();
      _applyFiltersAndSort();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading reminders: $e');
    }
  }

  // Add new reminder
  Future<void> addReminder(Reminder reminder) async {
    try {
      // Generate notification ID if needed
      if (reminder.hasNotification && reminder.notificationId == null) {
        final notificationId = DateTime.now().millisecondsSinceEpoch.remainder(100000);
        reminder = reminder.copyWith(notificationId: notificationId);
      }

      await _databaseService.addReminder(reminder);
      
      // Schedule notification
      if (reminder.hasNotification) {
        await NotificationService.scheduleReminderNotification(reminder);
      }
      
      _reminders.add(reminder);
      _applyFiltersAndSort();
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding reminder: $e');
      rethrow;
    }
  }

  // Update existing reminder
  Future<void> updateReminder(Reminder reminder) async {
    try {
      await _databaseService.updateReminder(reminder);
      
      // Update notification
      await NotificationService.updateReminderNotification(reminder);
      
      final index = _reminders.indexWhere((r) => r.id == reminder.id);
      if (index != -1) {
        _reminders[index] = reminder;
        _applyFiltersAndSort();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating reminder: $e');
      rethrow;
    }
  }

  // Delete reminder
  Future<void> deleteReminder(String id) async {
    try {
      final reminder = _reminders.firstWhere((r) => r.id == id);
      
      // Cancel notification
      if (reminder.notificationId != null) {
        await NotificationService.cancelReminderNotification(reminder.notificationId!);
      }
      
      await _databaseService.deleteReminder(id);
      _reminders.removeWhere((r) => r.id == id);
      _applyFiltersAndSort();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting reminder: $e');
      rethrow;
    }
  }

  // Toggle reminder completion status
  Future<void> toggleReminderCompletion(String id) async {
    try {
      final index = _reminders.indexWhere((r) => r.id == id);
      if (index != -1) {
        final reminder = _reminders[index];
        final updatedReminder = reminder.copyWith(
          isCompleted: !reminder.isCompleted,
          updatedAt: DateTime.now(),
        );
        await updateReminder(updatedReminder);
      }
    } catch (e) {
      debugPrint('Error toggling reminder completion: $e');
      rethrow;
    }
  }

  // Mark reminder as completed
  Future<void> markReminderCompleted(String id) async {
    try {
      final index = _reminders.indexWhere((r) => r.id == id);
      if (index != -1) {
        final reminder = _reminders[index];
        if (!reminder.isCompleted) {
          final updatedReminder = reminder.copyWith(
            isCompleted: true,
            updatedAt: DateTime.now(),
          );
          await updateReminder(updatedReminder);
        }
      }
    } catch (e) {
      debugPrint('Error marking reminder as completed: $e');
      rethrow;
    }
  }

  // Mark reminder as pending
  Future<void> markReminderPending(String id) async {
    try {
      final index = _reminders.indexWhere((r) => r.id == id);
      if (index != -1) {
        final reminder = _reminders[index];
        if (reminder.isCompleted) {
          final updatedReminder = reminder.copyWith(
            isCompleted: false,
            updatedAt: DateTime.now(),
          );
          await updateReminder(updatedReminder);
        }
      }
    } catch (e) {
      debugPrint('Error marking reminder as pending: $e');
      rethrow;
    }
  }

  // Get reminder by ID
  Reminder? getReminderById(String id) {
    try {
      return _reminders.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get reminders by section
  List<Reminder> getRemindersBySection(String sectionId) {
    return _reminders.where((r) => r.sectionId == sectionId).toList();
  }

  // Get reminders by priority
  List<Reminder> getRemindersByPriority(Priority priority) {
    return _reminders.where((r) => r.priority == priority).toList();
  }

  // Get reminders by date range
  List<Reminder> getRemindersByDateRange(DateTime start, DateTime end) {
    return _reminders.where((r) => 
      r.dateTime.isAfter(start.subtract(const Duration(days: 1))) &&
      r.dateTime.isBefore(end.add(const Duration(days: 1)))
    ).toList();
  }

  // Search reminders
  void searchReminders(String query) {
    _searchQuery = query;
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Filter by section
  void filterBySection(String? sectionId) {
    _selectedSectionId = sectionId;
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Filter by priority
  void filterByPriority(Priority? priority) {
    _selectedPriority = priority;
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Filter by status
  void filterByStatus(bool? status) {
    _selectedStatus = status;
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Clear all filters
  void clearFilters() {
    _searchQuery = '';
    _selectedSectionId = null;
    _selectedPriority = null;
    _selectedStatus = null;
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Sort reminders
  void sortReminders(ReminderSortBy sortBy, {bool? ascending}) {
    _sortBy = sortBy;
    if (ascending != null) {
      _sortAscending = ascending;
    } else {
      _sortAscending = !_sortAscending;
    }
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Apply filters and sorting
  void _applyFiltersAndSort() {
    List<Reminder> filtered = List.from(_reminders);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((r) =>
        r.title.toLowerCase().contains(query) ||
        r.description.toLowerCase().contains(query)
      ).toList();
    }

    // Apply section filter
    if (_selectedSectionId != null) {
      filtered = filtered.where((r) => r.sectionId == _selectedSectionId).toList();
    }

    // Apply priority filter
    if (_selectedPriority != null) {
      filtered = filtered.where((r) => r.priority == _selectedPriority).toList();
    }

    // Apply status filter
    if (_selectedStatus != null) {
      filtered = filtered.where((r) => r.isCompleted == _selectedStatus).toList();
    }

    // Apply sorting
    filtered.sort((a, b) {
      int comparison = 0;
      
      switch (_sortBy) {
        case ReminderSortBy.dateTime:
          comparison = a.dateTime.compareTo(b.dateTime);
          break;
        case ReminderSortBy.title:
          comparison = a.title.compareTo(b.title);
          break;
        case ReminderSortBy.priority:
          comparison = a.priority.value.compareTo(b.priority.value);
          break;
        case ReminderSortBy.createdAt:
          comparison = a.createdAt.compareTo(b.createdAt);
          break;
        case ReminderSortBy.updatedAt:
          comparison = a.updatedAt.compareTo(b.updatedAt);
          break;
      }

      return _sortAscending ? comparison : -comparison;
    });

    _filteredReminders = filtered;
  }

  // Refresh reminders
  Future<void> refresh() async {
    await loadReminders();
  }

  // Get reminders for specific date
  List<Reminder> getRemindersForDate(DateTime date) {
    return _reminders.where((r) =>
      r.dateTime.year == date.year &&
      r.dateTime.month == date.month &&
      r.dateTime.day == date.day
    ).toList();
  }

  // Check if there are filters applied
  bool get hasFiltersApplied {
    return _searchQuery.isNotEmpty ||
           _selectedSectionId != null ||
           _selectedPriority != null ||
           _selectedStatus != null;
  }

  // Get filter summary
  String getFilterSummary() {
    List<String> filters = [];
    
    if (_searchQuery.isNotEmpty) {
      filters.add('البحث: $_searchQuery');
    }
    
    if (_selectedSectionId != null) {
      filters.add('القسم');
    }
    
    if (_selectedPriority != null) {
      filters.add('الأولوية: ${_selectedPriority!.name}');
    }
    
    if (_selectedStatus != null) {
      filters.add(_selectedStatus! ? 'مكتمل' : 'معلق');
    }
    
    return filters.join(' • ');
  }
}

enum ReminderSortBy {
  dateTime,
  title,
  priority,
  createdAt,
  updatedAt,
}

