import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/section_provider.dart';
import '../models/reminder.dart';
import '../widgets/reminder_card.dart';
import '../widgets/quick_stats_card.dart';
import '../widgets/bottom_navigation.dart';
import 'add_reminder_screen.dart';
import 'reminder_details_screen.dart';
import 'notes_screen.dart';
import 'sections_screen.dart';
import 'settings_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;
  late TabController _tabController;

  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initializeScreens();
  }

  void _initializeScreens() {
    _screens.addAll([
      _buildHomeContent(),
      const NotesScreen(),
      const SectionsScreen(),
      const SettingsScreen(),
    ]);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, languageProvider, child) {
        return Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
          floatingActionButton: _currentIndex == 0
              ? FloatingActionButton(
                  onPressed: () => _navigateToAddReminder(),
                  child: const Icon(Icons.add),
                )
              : null,
          bottomNavigationBar: CustomBottomNavigation(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildHomeContent() {
    return Consumer3<ReminderProvider, SectionProvider, LanguageProvider>(
      builder: (context, reminderProvider, sectionProvider, languageProvider, child) {
        return CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              elevation: 0,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  languageProvider.isArabic ? 'الرئيسية' : 'Home',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
                centerTitle: true,
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _navigateToSearch(),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => _refreshData(),
                ),
              ],
            ),

            // Quick Stats
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: QuickStatsCard(
                  totalReminders: reminderProvider.totalReminders,
                  completedReminders: reminderProvider.completedReminders,
                  overdueReminders: reminderProvider.overdueReminders,
                  todayReminders: reminderProvider.todayReminders,
                ),
              ),
            ),

            // Calendar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          languageProvider.isArabic ? 'التقويم' : 'Calendar',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 16),
                        TableCalendar<Reminder>(
                          firstDay: DateTime.utc(2020, 1, 1),
                          lastDay: DateTime.utc(2030, 12, 31),
                          focusedDay: _focusedDay,
                          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                          calendarFormat: _calendarFormat,
                          eventLoader: (day) => reminderProvider.getRemindersForDate(day),
                          startingDayOfWeek: StartingDayOfWeek.saturday,
                          locale: languageProvider.languageCode,
                          headerStyle: HeaderStyle(
                            formatButtonVisible: true,
                            titleCentered: true,
                            formatButtonShowsNext: false,
                            formatButtonDecoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            formatButtonTextStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                          calendarStyle: CalendarStyle(
                            outsideDaysVisible: false,
                            weekendTextStyle: TextStyle(
                              color: Theme.of(context).primaryColor,
                            ),
                            holidayTextStyle: TextStyle(
                              color: Theme.of(context).primaryColor,
                            ),
                            markerDecoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              shape: BoxShape.circle,
                            ),
                            selectedDecoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              shape: BoxShape.circle,
                            ),
                            todayDecoration: BoxDecoration(
                              color: Theme.of(context).primaryColor.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                          ),
                          onDaySelected: (selectedDay, focusedDay) {
                            setState(() {
                              _selectedDay = selectedDay;
                              _focusedDay = focusedDay;
                            });
                          },
                          onFormatChanged: (format) {
                            setState(() {
                              _calendarFormat = format;
                            });
                          },
                          onPageChanged: (focusedDay) {
                            _focusedDay = focusedDay;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Selected Day Reminders
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          languageProvider.isArabic
                              ? 'تذكيرات ${_getSelectedDayText(languageProvider)}'
                              : 'Reminders for ${_getSelectedDayText(languageProvider)}',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        if (_isToday(_selectedDay))
                          Chip(
                            label: Text(
                              languageProvider.isArabic ? 'اليوم' : 'Today',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                            backgroundColor: Theme.of(context).primaryColor,
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildSelectedDayReminders(reminderProvider, sectionProvider),
                  ],
                ),
              ),
            ),

            // Recent Reminders
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      languageProvider.isArabic ? 'التذكيرات الأخيرة' : 'Recent Reminders',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    _buildRecentReminders(reminderProvider, sectionProvider),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSelectedDayReminders(ReminderProvider reminderProvider, SectionProvider sectionProvider) {
    final reminders = reminderProvider.getRemindersForDate(_selectedDay);
    
    if (reminders.isEmpty) {
      return Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return Container(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Icon(
                  Icons.event_available,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  languageProvider.isArabic
                      ? 'لا توجد تذكيرات في هذا اليوم'
                      : 'No reminders for this day',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                    fontFamily: 'Cairo',
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reminders.length,
      itemBuilder: (context, index) {
        final reminder = reminders[index];
        final section = sectionProvider.getSectionById(reminder.sectionId);
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: ReminderCard(
            reminder: reminder,
            section: section,
            onTap: () => _navigateToReminderDetails(reminder),
            onToggleComplete: () => _toggleReminderComplete(reminder),
          ),
        );
      },
    );
  }

  Widget _buildRecentReminders(ReminderProvider reminderProvider, SectionProvider sectionProvider) {
    final recentReminders = reminderProvider.allReminders
        .where((r) => !r.isCompleted)
        .take(5)
        .toList();

    if (recentReminders.isEmpty) {
      return Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return Container(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  languageProvider.isArabic
                      ? 'لا توجد تذكيرات معلقة'
                      : 'No pending reminders',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                    fontFamily: 'Cairo',
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: recentReminders.length,
      itemBuilder: (context, index) {
        final reminder = recentReminders[index];
        final section = sectionProvider.getSectionById(reminder.sectionId);
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: ReminderCard(
            reminder: reminder,
            section: section,
            onTap: () => _navigateToReminderDetails(reminder),
            onToggleComplete: () => _toggleReminderComplete(reminder),
          ),
        );
      },
    );
  }

  String _getSelectedDayText(LanguageProvider languageProvider) {
    if (_isToday(_selectedDay)) {
      return languageProvider.isArabic ? 'اليوم' : 'Today';
    } else if (_isTomorrow(_selectedDay)) {
      return languageProvider.isArabic ? 'غداً' : 'Tomorrow';
    } else if (_isYesterday(_selectedDay)) {
      return languageProvider.isArabic ? 'أمس' : 'Yesterday';
    } else {
      return languageProvider.formatDate(_selectedDay);
    }
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  bool _isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return date.year == tomorrow.year && date.month == tomorrow.month && date.day == tomorrow.day;
  }

  bool _isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day;
  }

  void _navigateToAddReminder() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddReminderScreen(selectedDate: _selectedDay),
      ),
    );
  }

  void _navigateToReminderDetails(Reminder reminder) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ReminderDetailsScreen(reminderId: reminder.id),
      ),
    );
  }

  void _navigateToSearch() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SearchScreen(),
      ),
    );
  }

  void _toggleReminderComplete(Reminder reminder) {
    context.read<ReminderProvider>().toggleReminderCompletion(reminder.id);
  }

  void _refreshData() {
    context.read<ReminderProvider>().refresh();
    context.read<SectionProvider>().refresh();
  }
}

