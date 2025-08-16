import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/note_provider.dart';
import '../providers/section_provider.dart';
import '../models/reminder.dart';
import '../models/note.dart';
import '../models/section.dart';
import '../widgets/reminder_card.dart';
import 'reminder_details_screen.dart';
import 'note_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> with TickerProviderStateMixin {
  final _searchController = TextEditingController();
  late TabController _tabController;
  
  String _searchQuery = '';
  String? _selectedSectionId;
  Priority? _selectedPriority;
  bool _showCompletedReminders = true;
  bool _showPinnedNotesOnly = false;
  DateTimeRange? _dateRange;
  
  List<Reminder> _filteredReminders = [];
  List<Note> _filteredNotes = [];
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
      _performSearch();
    });
  }

  void _performSearch() {
    final reminderProvider = context.read<ReminderProvider>();
    final noteProvider = context.read<NoteProvider>();
    
    // Search reminders
    _filteredReminders = reminderProvider.reminders.where((reminder) {
      // Text search
      bool matchesText = _searchQuery.isEmpty ||
          reminder.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          reminder.description.toLowerCase().contains(_searchQuery.toLowerCase());
      
      // Section filter
      bool matchesSection = _selectedSectionId == null || reminder.sectionId == _selectedSectionId;
      
      // Priority filter
      bool matchesPriority = _selectedPriority == null || reminder.priority == _selectedPriority;
      
      // Completion filter
      bool matchesCompletion = _showCompletedReminders || !reminder.isCompleted;
      
      // Date range filter
      bool matchesDateRange = _dateRange == null ||
          (reminder.dateTime.isAfter(_dateRange!.start) && 
           reminder.dateTime.isBefore(_dateRange!.end.add(const Duration(days: 1))));
      
      return matchesText && matchesSection && matchesPriority && matchesCompletion && matchesDateRange;
    }).toList();
    
    // Search notes
    _filteredNotes = noteProvider.notes.where((note) {
      // Text search
      bool matchesText = _searchQuery.isEmpty ||
          note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          note.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          note.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()));
      
      // Section filter
      bool matchesSection = _selectedSectionId == null || note.sectionId == _selectedSectionId;
      
      // Pinned filter
      bool matchesPinned = !_showPinnedNotesOnly || note.isPinned;
      
      return matchesText && matchesSection && matchesPinned;
    }).toList();
    
    // Sort results by relevance
    _filteredReminders.sort((a, b) => _calculateRelevanceScore(a, _searchQuery).compareTo(_calculateRelevanceScore(b, _searchQuery)));
    _filteredNotes.sort((a, b) => _calculateNoteRelevanceScore(a, _searchQuery).compareTo(_calculateNoteRelevanceScore(b, _searchQuery)));
  }

  int _calculateRelevanceScore(Reminder reminder, String query) {
    if (query.isEmpty) return 0;
    
    int score = 0;
    final lowerQuery = query.toLowerCase();
    
    // Title match gets highest score
    if (reminder.title.toLowerCase().contains(lowerQuery)) {
      score += 10;
      if (reminder.title.toLowerCase().startsWith(lowerQuery)) {
        score += 5;
      }
    }
    
    // Description match gets medium score
    if (reminder.description.toLowerCase().contains(lowerQuery)) {
      score += 5;
    }
    
    // Recent items get bonus
    final daysSinceCreated = DateTime.now().difference(reminder.createdAt).inDays;
    if (daysSinceCreated < 7) score += 2;
    
    return -score; // Negative for descending sort
  }

  int _calculateNoteRelevanceScore(Note note, String query) {
    if (query.isEmpty) return 0;
    
    int score = 0;
    final lowerQuery = query.toLowerCase();
    
    // Title match gets highest score
    if (note.title.toLowerCase().contains(lowerQuery)) {
      score += 10;
      if (note.title.toLowerCase().startsWith(lowerQuery)) {
        score += 5;
      }
    }
    
    // Content match gets medium score
    if (note.content.toLowerCase().contains(lowerQuery)) {
      score += 5;
    }
    
    // Tag match gets bonus
    if (note.tags.any((tag) => tag.toLowerCase().contains(lowerQuery))) {
      score += 3;
    }
    
    // Pinned notes get bonus
    if (note.isPinned) score += 2;
    
    // Recent items get bonus
    final daysSinceUpdated = DateTime.now().difference(note.updatedAt).inDays;
    if (daysSinceUpdated < 7) score += 2;
    
    return -score; // Negative for descending sort
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ReminderProvider, NoteProvider>(
      builder: (context, languageProvider, reminderProvider, noteProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(languageProvider.isArabic ? 'البحث' : 'Search'),
            bottom: TabBar(
              controller: _tabController,
              tabs: [
                Tab(
                  text: languageProvider.isArabic 
                      ? 'التذكيرات (${_filteredReminders.length})'
                      : 'Reminders (${_filteredReminders.length})',
                ),
                Tab(
                  text: languageProvider.isArabic 
                      ? 'الملاحظات (${_filteredNotes.length})'
                      : 'Notes (${_filteredNotes.length})',
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: () => _showFilterDialog(languageProvider),
              ),
            ],
          ),
          body: Column(
            children: [
              // Search Bar
              Container(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: languageProvider.isArabic
                        ? 'ابحث في التذكيرات والملاحظات...'
                        : 'Search reminders and notes...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                            },
                          )
                        : null,
                  ),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (value) => _performSearch(),
                ),
              ),
              
              // Active Filters
              if (_hasActiveFilters()) _buildActiveFilters(languageProvider),
              
              // Search Results
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildRemindersTab(languageProvider),
                    _buildNotesTab(languageProvider),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _hasActiveFilters() {
    return _selectedSectionId != null ||
           _selectedPriority != null ||
           !_showCompletedReminders ||
           _showPinnedNotesOnly ||
           _dateRange != null;
  }

  Widget _buildActiveFilters(LanguageProvider languageProvider) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (_selectedSectionId != null) _buildFilterChip(
            label: context.read<SectionProvider>().getSectionById(_selectedSectionId!)?.name ?? '',
            onDeleted: () => setState(() {
              _selectedSectionId = null;
              _performSearch();
            }),
          ),
          
          if (_selectedPriority != null) _buildFilterChip(
            label: languageProvider.isArabic ? _selectedPriority!.name : _selectedPriority!.nameEn,
            onDeleted: () => setState(() {
              _selectedPriority = null;
              _performSearch();
            }),
          ),
          
          if (!_showCompletedReminders) _buildFilterChip(
            label: languageProvider.isArabic ? 'إخفاء المكتملة' : 'Hide Completed',
            onDeleted: () => setState(() {
              _showCompletedReminders = true;
              _performSearch();
            }),
          ),
          
          if (_showPinnedNotesOnly) _buildFilterChip(
            label: languageProvider.isArabic ? 'المثبتة فقط' : 'Pinned Only',
            onDeleted: () => setState(() {
              _showPinnedNotesOnly = false;
              _performSearch();
            }),
          ),
          
          if (_dateRange != null) _buildFilterChip(
            label: languageProvider.isArabic 
                ? 'نطاق التاريخ'
                : 'Date Range',
            onDeleted: () => setState(() {
              _dateRange = null;
              _performSearch();
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({required String label, required VoidCallback onDeleted}) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(label),
        deleteIcon: const Icon(Icons.close, size: 16),
        onDeleted: onDeleted,
      ),
    );
  }

  Widget _buildRemindersTab(LanguageProvider languageProvider) {
    if (_searchQuery.isEmpty) {
      return _buildEmptySearchState(languageProvider, true);
    }
    
    if (_filteredReminders.isEmpty) {
      return _buildNoResultsState(languageProvider, true);
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredReminders.length,
      itemBuilder: (context, index) {
        final reminder = _filteredReminders[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ReminderCard(
            reminder: reminder,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ReminderDetailsScreen(reminderId: reminder.id),
              ),
            ),
            onToggleComplete: () => context.read<ReminderProvider>().toggleReminderCompletion(reminder.id),
          ),
        );
      },
    );
  }

  Widget _buildNotesTab(LanguageProvider languageProvider) {
    if (_searchQuery.isEmpty) {
      return _buildEmptySearchState(languageProvider, false);
    }
    
    if (_filteredNotes.isEmpty) {
      return _buildNoResultsState(languageProvider, false);
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredNotes.length,
      itemBuilder: (context, index) {
        final note = _filteredNotes[index];
        final section = context.read<SectionProvider>().getSectionById(note.sectionId);
        
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => NoteDetailsScreen(noteId: note.id),
              ),
            ),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          note.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (note.isPinned)
                        Icon(
                          Icons.push_pin,
                          size: 16,
                          color: Theme.of(context).primaryColor,
                        ),
                    ],
                  ),
                  
                  if (note.content.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      note.content,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  
                  const SizedBox(height: 12),
                  
                  Row(
                    children: [
                      if (section != null) ...[
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: section.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          section.name,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: section.color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      
                      Icon(
                        Icons.access_time,
                        size: 12,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        languageProvider.getRelativeTimeString(note.updatedAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade500,
                        ),
                      ),
                      
                      const Spacer(),
                      
                      if (note.tags.isNotEmpty)
                        Text(
                          '${note.tags.length} ${languageProvider.isArabic ? 'علامة' : 'tags'}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade500,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptySearchState(LanguageProvider languageProvider, bool isReminders) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            languageProvider.isArabic
                ? 'ابدأ البحث للعثور على ${isReminders ? 'التذكيرات' : 'الملاحظات'}'
                : 'Start searching to find ${isReminders ? 'reminders' : 'notes'}',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            languageProvider.isArabic
                ? 'يمكنك البحث بالعنوان أو المحتوى أو العلامات'
                : 'You can search by title, content, or tags',
            style: TextStyle(
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState(LanguageProvider languageProvider, bool isReminders) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            languageProvider.isArabic
                ? 'لم يتم العثور على ${isReminders ? 'تذكيرات' : 'ملاحظات'}'
                : 'No ${isReminders ? 'reminders' : 'notes'} found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            languageProvider.isArabic
                ? 'جرب كلمات مختلفة أو قم بتعديل المرشحات'
                : 'Try different keywords or adjust filters',
            style: TextStyle(
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog(LanguageProvider languageProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    languageProvider.isArabic ? 'المرشحات' : 'Filters',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedSectionId = null;
                        _selectedPriority = null;
                        _showCompletedReminders = true;
                        _showPinnedNotesOnly = false;
                        _dateRange = null;
                        _performSearch();
                      });
                      Navigator.of(context).pop();
                    },
                    child: Text(languageProvider.isArabic ? 'مسح الكل' : 'Clear All'),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    // Section Filter
                    _buildSectionFilter(languageProvider),
                    
                    const SizedBox(height: 24),
                    
                    // Priority Filter (for reminders)
                    _buildPriorityFilter(languageProvider),
                    
                    const SizedBox(height: 24),
                    
                    // Completion Filter
                    _buildCompletionFilter(languageProvider),
                    
                    const SizedBox(height: 24),
                    
                    // Date Range Filter
                    _buildDateRangeFilter(languageProvider),
                    
                    const SizedBox(height: 24),
                    
                    // Pinned Notes Filter
                    _buildPinnedNotesFilter(languageProvider),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    _performSearch();
                    Navigator.of(context).pop();
                  },
                  child: Text(languageProvider.isArabic ? 'تطبيق المرشحات' : 'Apply Filters'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionFilter(LanguageProvider languageProvider) {
    return Consumer<SectionProvider>(
      builder: (context, sectionProvider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              languageProvider.isArabic ? 'القسم' : 'Section',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: Text(languageProvider.isArabic ? 'الكل' : 'All'),
                  selected: _selectedSectionId == null,
                  onSelected: (selected) {
                    setState(() {
                      _selectedSectionId = null;
                    });
                  },
                ),
                ...sectionProvider.sections.map((section) {
                  return FilterChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: section.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(section.name),
                      ],
                    ),
                    selected: _selectedSectionId == section.id,
                    onSelected: (selected) {
                      setState(() {
                        _selectedSectionId = selected ? section.id : null;
                      });
                    },
                  );
                }),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildPriorityFilter(LanguageProvider languageProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          languageProvider.isArabic ? 'الأولوية' : 'Priority',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              label: Text(languageProvider.isArabic ? 'الكل' : 'All'),
              selected: _selectedPriority == null,
              onSelected: (selected) {
                setState(() {
                  _selectedPriority = null;
                });
              },
            ),
            ...Priority.values.map((priority) {
              return FilterChip(
                label: Text(languageProvider.isArabic ? priority.name : priority.nameEn),
                selected: _selectedPriority == priority,
                onSelected: (selected) {
                  setState(() {
                    _selectedPriority = selected ? priority : null;
                  });
                },
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildCompletionFilter(LanguageProvider languageProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          languageProvider.isArabic ? 'حالة الإكمال' : 'Completion Status',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        SwitchListTile(
          title: Text(languageProvider.isArabic ? 'إظهار التذكيرات المكتملة' : 'Show Completed Reminders'),
          value: _showCompletedReminders,
          onChanged: (value) {
            setState(() {
              _showCompletedReminders = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildDateRangeFilter(LanguageProvider languageProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          languageProvider.isArabic ? 'نطاق التاريخ' : 'Date Range',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        OutlinedButton(
          onPressed: () async {
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime.now().subtract(const Duration(days: 365)),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              initialDateRange: _dateRange,
            );
            
            if (picked != null) {
              setState(() {
                _dateRange = picked;
              });
            }
          },
          child: Text(
            _dateRange == null
                ? (languageProvider.isArabic ? 'اختر نطاق التاريخ' : 'Select Date Range')
                : '${languageProvider.formatDate(_dateRange!.start)} - ${languageProvider.formatDate(_dateRange!.end)}',
          ),
        ),
        
        if (_dateRange != null)
          TextButton(
            onPressed: () {
              setState(() {
                _dateRange = null;
              });
            },
            child: Text(languageProvider.isArabic ? 'مسح النطاق' : 'Clear Range'),
          ),
      ],
    );
  }

  Widget _buildPinnedNotesFilter(LanguageProvider languageProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          languageProvider.isArabic ? 'الملاحظات المثبتة' : 'Pinned Notes',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        SwitchListTile(
          title: Text(languageProvider.isArabic ? 'إظهار الملاحظات المثبتة فقط' : 'Show Pinned Notes Only'),
          value: _showPinnedNotesOnly,
          onChanged: (value) {
            setState(() {
              _showPinnedNotesOnly = value;
            });
          },
        ),
      ],
    );
  }
}

