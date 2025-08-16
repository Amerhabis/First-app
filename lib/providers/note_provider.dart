import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/database_service.dart';

class NoteProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  String _searchQuery = '';
  String? _selectedSectionId;
  bool? _selectedPinStatus; // true for pinned, false for unpinned, null for all
  NoteSortBy _sortBy = NoteSortBy.updatedAt;
  bool _sortAscending = false; // Default to newest first

  // Getters
  List<Note> get notes => _filteredNotes;
  List<Note> get allNotes => _notes;
  String get searchQuery => _searchQuery;
  String? get selectedSectionId => _selectedSectionId;
  bool? get selectedPinStatus => _selectedPinStatus;
  NoteSortBy get sortBy => _sortBy;
  bool get sortAscending => _sortAscending;

  // Statistics
  int get totalNotes => _notes.length;
  int get pinnedNotes => _notes.where((n) => n.isPinned).length;
  int get unpinnedNotes => _notes.where((n) => !n.isPinned).length;

  // Filtered lists
  List<Note> get pinnedNotesList => _notes.where((n) => n.isPinned).toList();
  List<Note> get unpinnedNotesList => _notes.where((n) => !n.isPinned).toList();

  NoteProvider() {
    loadNotes();
  }

  // Load all notes from database
  Future<void> loadNotes() async {
    try {
      _notes = _databaseService.getAllNotes();
      _applyFiltersAndSort();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading notes: $e');
    }
  }

  // Add new note
  Future<void> addNote(Note note) async {
    try {
      await _databaseService.addNote(note);
      _notes.add(note);
      _applyFiltersAndSort();
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding note: $e');
      rethrow;
    }
  }

  // Update existing note
  Future<void> updateNote(Note note) async {
    try {
      await _databaseService.updateNote(note);
      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index != -1) {
        _notes[index] = note;
        _applyFiltersAndSort();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating note: $e');
      rethrow;
    }
  }

  // Delete note
  Future<void> deleteNote(String id) async {
    try {
      await _databaseService.deleteNote(id);
      _notes.removeWhere((n) => n.id == id);
      _applyFiltersAndSort();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting note: $e');
      rethrow;
    }
  }

  // Toggle note pin status
  Future<void> toggleNotePin(String id) async {
    try {
      final index = _notes.indexWhere((n) => n.id == id);
      if (index != -1) {
        final note = _notes[index];
        final updatedNote = note.copyWith(
          isPinned: !note.isPinned,
          updatedAt: DateTime.now(),
        );
        await updateNote(updatedNote);
      }
    } catch (e) {
      debugPrint('Error toggling note pin: $e');
      rethrow;
    }
  }

  // Pin note
  Future<void> pinNote(String id) async {
    try {
      final index = _notes.indexWhere((n) => n.id == id);
      if (index != -1) {
        final note = _notes[index];
        if (!note.isPinned) {
          final updatedNote = note.copyWith(
            isPinned: true,
            updatedAt: DateTime.now(),
          );
          await updateNote(updatedNote);
        }
      }
    } catch (e) {
      debugPrint('Error pinning note: $e');
      rethrow;
    }
  }

  // Unpin note
  Future<void> unpinNote(String id) async {
    try {
      final index = _notes.indexWhere((n) => n.id == id);
      if (index != -1) {
        final note = _notes[index];
        if (note.isPinned) {
          final updatedNote = note.copyWith(
            isPinned: false,
            updatedAt: DateTime.now(),
          );
          await updateNote(updatedNote);
        }
      }
    } catch (e) {
      debugPrint('Error unpinning note: $e');
      rethrow;
    }
  }

  // Get note by ID
  Note? getNoteById(String id) {
    try {
      return _notes.firstWhere((n) => n.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get notes by section
  List<Note> getNotesBySection(String sectionId) {
    return _notes.where((n) => n.sectionId == sectionId).toList();
  }

  // Get notes by tag
  List<Note> getNotesByTag(String tag) {
    return _notes.where((n) => n.tags.contains(tag)).toList();
  }

  // Get all unique tags
  List<String> getAllTags() {
    final Set<String> allTags = {};
    for (final note in _notes) {
      allTags.addAll(note.tags);
    }
    return allTags.toList()..sort();
  }

  // Add tag to note
  Future<void> addTagToNote(String noteId, String tag) async {
    try {
      final index = _notes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        final note = _notes[index];
        if (!note.tags.contains(tag)) {
          final updatedTags = List<String>.from(note.tags)..add(tag);
          final updatedNote = note.copyWith(
            tags: updatedTags,
            updatedAt: DateTime.now(),
          );
          await updateNote(updatedNote);
        }
      }
    } catch (e) {
      debugPrint('Error adding tag to note: $e');
      rethrow;
    }
  }

  // Remove tag from note
  Future<void> removeTagFromNote(String noteId, String tag) async {
    try {
      final index = _notes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        final note = _notes[index];
        if (note.tags.contains(tag)) {
          final updatedTags = List<String>.from(note.tags)..remove(tag);
          final updatedNote = note.copyWith(
            tags: updatedTags,
            updatedAt: DateTime.now(),
          );
          await updateNote(updatedNote);
        }
      }
    } catch (e) {
      debugPrint('Error removing tag from note: $e');
      rethrow;
    }
  }

  // Search notes
  void searchNotes(String query) {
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

  // Filter by pin status
  void filterByPinStatus(bool? pinStatus) {
    _selectedPinStatus = pinStatus;
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Clear all filters
  void clearFilters() {
    _searchQuery = '';
    _selectedSectionId = null;
    _selectedPinStatus = null;
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Sort notes
  void sortNotes(NoteSortBy sortBy, {bool? ascending}) {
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
    List<Note> filtered = List.from(_notes);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((n) => n.containsSearchTerm(query)).toList();
    }

    // Apply section filter
    if (_selectedSectionId != null) {
      filtered = filtered.where((n) => n.sectionId == _selectedSectionId).toList();
    }

    // Apply pin status filter
    if (_selectedPinStatus != null) {
      filtered = filtered.where((n) => n.isPinned == _selectedPinStatus).toList();
    }

    // Apply sorting
    filtered.sort((a, b) {
      int comparison = 0;
      
      switch (_sortBy) {
        case NoteSortBy.title:
          comparison = a.title.compareTo(b.title);
          break;
        case NoteSortBy.createdAt:
          comparison = a.createdAt.compareTo(b.createdAt);
          break;
        case NoteSortBy.updatedAt:
          comparison = a.updatedAt.compareTo(b.updatedAt);
          break;
        case NoteSortBy.wordCount:
          comparison = a.wordCount.compareTo(b.wordCount);
          break;
      }

      return _sortAscending ? comparison : -comparison;
    });

    // Always show pinned notes first if not filtering by pin status
    if (_selectedPinStatus == null) {
      filtered.sort((a, b) {
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;
        return 0;
      });
    }

    _filteredNotes = filtered;
  }

  // Refresh notes
  Future<void> refresh() async {
    await loadNotes();
  }

  // Get notes created today
  List<Note> getTodayNotes() {
    final today = DateTime.now();
    return _notes.where((n) =>
      n.createdAt.year == today.year &&
      n.createdAt.month == today.month &&
      n.createdAt.day == today.day
    ).toList();
  }

  // Get notes updated today
  List<Note> getUpdatedTodayNotes() {
    final today = DateTime.now();
    return _notes.where((n) =>
      n.updatedAt.year == today.year &&
      n.updatedAt.month == today.month &&
      n.updatedAt.day == today.day
    ).toList();
  }

  // Get notes by date range
  List<Note> getNotesByDateRange(DateTime start, DateTime end) {
    return _notes.where((n) => 
      n.createdAt.isAfter(start.subtract(const Duration(days: 1))) &&
      n.createdAt.isBefore(end.add(const Duration(days: 1)))
    ).toList();
  }

  // Check if there are filters applied
  bool get hasFiltersApplied {
    return _searchQuery.isNotEmpty ||
           _selectedSectionId != null ||
           _selectedPinStatus != null;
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
    
    if (_selectedPinStatus != null) {
      filters.add(_selectedPinStatus! ? 'مثبت' : 'غير مثبت');
    }
    
    return filters.join(' • ');
  }

  // Get word count statistics
  Map<String, int> getWordCountStats() {
    int totalWords = 0;
    int totalCharacters = 0;
    
    for (final note in _notes) {
      totalWords += note.wordCount;
      totalCharacters += note.characterCount;
    }
    
    return {
      'totalWords': totalWords,
      'totalCharacters': totalCharacters,
      'averageWords': _notes.isNotEmpty ? (totalWords / _notes.length).round() : 0,
      'averageCharacters': _notes.isNotEmpty ? (totalCharacters / _notes.length).round() : 0,
    };
  }

  // Duplicate note
  Future<void> duplicateNote(String id) async {
    try {
      final originalNote = getNoteById(id);
      if (originalNote != null) {
        final duplicatedNote = Note(
          title: '${originalNote.title} - نسخة',
          content: originalNote.content,
          sectionId: originalNote.sectionId,
          tags: List<String>.from(originalNote.tags),
        );
        await addNote(duplicatedNote);
      }
    } catch (e) {
      debugPrint('Error duplicating note: $e');
      rethrow;
    }
  }

  // Move note to section
  Future<void> moveNoteToSection(String noteId, String newSectionId) async {
    try {
      final index = _notes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        final note = _notes[index];
        final updatedNote = note.copyWith(
          sectionId: newSectionId,
          updatedAt: DateTime.now(),
        );
        await updateNote(updatedNote);
      }
    } catch (e) {
      debugPrint('Error moving note to section: $e');
      rethrow;
    }
  }
}

enum NoteSortBy {
  title,
  createdAt,
  updatedAt,
  wordCount,
}

