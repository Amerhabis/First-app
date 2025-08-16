import 'package:flutter/material.dart';
import '../models/section.dart';
import '../services/database_service.dart';

class SectionProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<Section> _sections = [];
  String _searchQuery = '';
  SectionSortBy _sortBy = SectionSortBy.sortOrder;
  bool _sortAscending = true;

  // Getters
  List<Section> get sections => _getFilteredAndSortedSections();
  List<Section> get allSections => _sections;
  String get searchQuery => _searchQuery;
  SectionSortBy get sortBy => _sortBy;
  bool get sortAscending => _sortAscending;

  // Statistics
  int get totalSections => _sections.length;
  int get defaultSections => _sections.where((s) => s.isDefault).length;
  int get customSections => _sections.where((s) => !s.isDefault).length;

  // Filtered lists
  List<Section> get defaultSectionsList => _sections.where((s) => s.isDefault).toList();
  List<Section> get customSectionsList => _sections.where((s) => !s.isDefault).toList();

  SectionProvider() {
    loadSections();
  }

  // Load all sections from database
  Future<void> loadSections() async {
    try {
      _sections = _databaseService.getAllSections();
      
      // Initialize default sections if empty
      if (_sections.isEmpty) {
        await _initializeDefaultSections();
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading sections: $e');
    }
  }

  // Initialize default sections
  Future<void> _initializeDefaultSections() async {
    try {
      final defaultSections = Section.getDefaultSections();
      for (final section in defaultSections) {
        await _databaseService.addSection(section);
        _sections.add(section);
      }
    } catch (e) {
      debugPrint('Error initializing default sections: $e');
    }
  }

  // Add new section
  Future<void> addSection(Section section) async {
    try {
      await _databaseService.addSection(section);
      _sections.add(section);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding section: $e');
      rethrow;
    }
  }

  // Update existing section
  Future<void> updateSection(Section section) async {
    try {
      await _databaseService.updateSection(section);
      final index = _sections.indexWhere((s) => s.id == section.id);
      if (index != -1) {
        _sections[index] = section;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating section: $e');
      rethrow;
    }
  }

  // Delete section
  Future<void> deleteSection(String id) async {
    try {
      final section = _sections.firstWhere((s) => s.id == id);
      
      // Don't delete default sections
      if (section.isDefault) {
        throw Exception('Cannot delete default section');
      }
      
      await _databaseService.deleteSection(id);
      _sections.removeWhere((s) => s.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting section: $e');
      rethrow;
    }
  }

  // Get section by ID
  Section? getSectionById(String id) {
    try {
      return _sections.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get section by name
  Section? getSectionByName(String name) {
    try {
      return _sections.firstWhere((s) => s.name.toLowerCase() == name.toLowerCase());
    } catch (e) {
      return null;
    }
  }

  // Check if section name exists
  bool sectionNameExists(String name, {String? excludeId}) {
    return _sections.any((s) => 
      s.name.toLowerCase() == name.toLowerCase() && 
      (excludeId == null || s.id != excludeId)
    );
  }

  // Search sections
  void searchSections(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Clear search
  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  // Sort sections
  void sortSections(SectionSortBy sortBy, {bool? ascending}) {
    _sortBy = sortBy;
    if (ascending != null) {
      _sortAscending = ascending;
    } else {
      _sortAscending = !_sortAscending;
    }
    notifyListeners();
  }

  // Get filtered and sorted sections
  List<Section> _getFilteredAndSortedSections() {
    List<Section> filtered = List.from(_sections);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((s) =>
        s.name.toLowerCase().contains(query) ||
        s.description.toLowerCase().contains(query)
      ).toList();
    }

    // Apply sorting
    filtered.sort((a, b) {
      int comparison = 0;
      
      switch (_sortBy) {
        case SectionSortBy.name:
          comparison = a.name.compareTo(b.name);
          break;
        case SectionSortBy.createdAt:
          comparison = a.createdAt.compareTo(b.createdAt);
          break;
        case SectionSortBy.updatedAt:
          comparison = a.updatedAt.compareTo(b.updatedAt);
          break;
        case SectionSortBy.sortOrder:
          comparison = a.sortOrder.compareTo(b.sortOrder);
          break;
      }

      return _sortAscending ? comparison : -comparison;
    });

    return filtered;
  }

  // Refresh sections
  Future<void> refresh() async {
    await loadSections();
  }

  // Reorder sections
  Future<void> reorderSections(int oldIndex, int newIndex) async {
    try {
      final sections = _getFilteredAndSortedSections();
      
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      
      final section = sections.removeAt(oldIndex);
      sections.insert(newIndex, section);
      
      // Update sort order for all sections
      for (int i = 0; i < sections.length; i++) {
        final updatedSection = sections[i].copyWith(sortOrder: i + 1);
        await updateSection(updatedSection);
      }
    } catch (e) {
      debugPrint('Error reordering sections: $e');
      rethrow;
    }
  }

  // Update section sort order
  Future<void> updateSectionSortOrder(String id, int newSortOrder) async {
    try {
      final index = _sections.indexWhere((s) => s.id == id);
      if (index != -1) {
        final section = _sections[index];
        final updatedSection = section.copyWith(sortOrder: newSortOrder);
        await updateSection(updatedSection);
      }
    } catch (e) {
      debugPrint('Error updating section sort order: $e');
      rethrow;
    }
  }

  // Get next sort order
  int getNextSortOrder() {
    if (_sections.isEmpty) return 1;
    return _sections.map((s) => s.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
  }

  // Duplicate section
  Future<void> duplicateSection(String id) async {
    try {
      final originalSection = getSectionById(id);
      if (originalSection != null) {
        final duplicatedSection = Section(
          name: '${originalSection.name} - نسخة',
          description: originalSection.description,
          colorValue: originalSection.colorValue,
          iconName: originalSection.iconName,
          sortOrder: getNextSortOrder(),
        );
        await addSection(duplicatedSection);
      }
    } catch (e) {
      debugPrint('Error duplicating section: $e');
      rethrow;
    }
  }

  // Reset to default sections
  Future<void> resetToDefaultSections() async {
    try {
      // Remove all custom sections
      final customSections = _sections.where((s) => !s.isDefault).toList();
      for (final section in customSections) {
        await deleteSection(section.id);
      }
      
      // Reset default sections
      final defaultSections = Section.getDefaultSections();
      for (final defaultSection in defaultSections) {
        final existingSection = getSectionById(defaultSection.id);
        if (existingSection != null) {
          await updateSection(defaultSection);
        } else {
          await addSection(defaultSection);
        }
      }
      
      await loadSections();
    } catch (e) {
      debugPrint('Error resetting to default sections: $e');
      rethrow;
    }
  }

  // Get sections with statistics
  List<Map<String, dynamic>> getSectionsWithStats() {
    return _sections.map((section) {
      final reminderCount = _databaseService.getRemindersBySection(section.id).length;
      final noteCount = _databaseService.getNotesBySection(section.id).length;
      
      return {
        'section': section,
        'reminderCount': reminderCount,
        'noteCount': noteCount,
        'totalItems': reminderCount + noteCount,
      };
    }).toList();
  }

  // Get section usage statistics
  Map<String, dynamic> getSectionUsageStats() {
    final sectionsWithStats = getSectionsWithStats();
    
    int totalReminders = 0;
    int totalNotes = 0;
    String mostUsedSectionId = '';
    int maxUsage = 0;
    
    for (final sectionData in sectionsWithStats) {
      final reminderCount = sectionData['reminderCount'] as int;
      final noteCount = sectionData['noteCount'] as int;
      final totalItems = sectionData['totalItems'] as int;
      
      totalReminders += reminderCount;
      totalNotes += noteCount;
      
      if (totalItems > maxUsage) {
        maxUsage = totalItems;
        mostUsedSectionId = (sectionData['section'] as Section).id;
      }
    }
    
    return {
      'totalReminders': totalReminders,
      'totalNotes': totalNotes,
      'totalItems': totalReminders + totalNotes,
      'mostUsedSectionId': mostUsedSectionId,
      'mostUsedSection': getSectionById(mostUsedSectionId),
      'averageItemsPerSection': _sections.isNotEmpty 
          ? ((totalReminders + totalNotes) / _sections.length).round() 
          : 0,
    };
  }

  // Check if section can be deleted
  bool canDeleteSection(String id) {
    final section = getSectionById(id);
    if (section == null || section.isDefault) return false;
    
    final reminderCount = _databaseService.getRemindersBySection(id).length;
    final noteCount = _databaseService.getNotesBySection(id).length;
    
    return reminderCount == 0 && noteCount == 0;
  }

  // Get section item counts
  Map<String, int> getSectionItemCounts(String id) {
    final reminderCount = _databaseService.getRemindersBySection(id).length;
    final noteCount = _databaseService.getNotesBySection(id).length;
    
    return {
      'reminders': reminderCount,
      'notes': noteCount,
      'total': reminderCount + noteCount,
    };
  }
}

enum SectionSortBy {
  name,
  createdAt,
  updatedAt,
  sortOrder,
}

