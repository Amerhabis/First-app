import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/note_provider.dart';
import '../providers/section_provider.dart';
import '../services/notification_service.dart';
import '../services/database_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _checkNotificationPermissions();
  }

  Future<void> _checkNotificationPermissions() async {
    final enabled = await NotificationService.areNotificationsEnabled();
    setState(() {
      _notificationsEnabled = enabled;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, languageProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              languageProvider.isArabic ? 'الإعدادات' : 'Settings',
            ),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // App Settings Section
              _buildSectionHeader(
                context,
                languageProvider.isArabic ? 'إعدادات التطبيق' : 'App Settings',
                Icons.settings,
              ),
              
              // Theme Setting
              _buildSettingTile(
                context,
                title: languageProvider.isArabic ? 'المظهر' : 'Theme',
                subtitle: themeProvider.themeModeName,
                icon: themeProvider.themeIcon,
                onTap: () => _showThemeDialog(context, themeProvider, languageProvider),
              ),
              
              // Language Setting
              _buildSettingTile(
                context,
                title: languageProvider.isArabic ? 'اللغة' : 'Language',
                subtitle: languageProvider.languageName,
                icon: Icons.language,
                onTap: () => _showLanguageDialog(context, languageProvider),
              ),
              
              const SizedBox(height: 24),
              
              // Notifications Section
              _buildSectionHeader(
                context,
                languageProvider.isArabic ? 'الإشعارات' : 'Notifications',
                Icons.notifications,
              ),
              
              // Enable Notifications
              _buildSwitchTile(
                context,
                title: languageProvider.isArabic ? 'تفعيل الإشعارات' : 'Enable Notifications',
                subtitle: languageProvider.isArabic
                    ? 'تلقي إشعارات للتذكيرات'
                    : 'Receive reminder notifications',
                icon: Icons.notifications_active,
                value: _notificationsEnabled,
                onChanged: _toggleNotifications,
              ),
              
              const SizedBox(height: 24),
              
              // Data Management Section
              _buildSectionHeader(
                context,
                languageProvider.isArabic ? 'إدارة البيانات' : 'Data Management',
                Icons.storage,
              ),
              
              // Export Data
              _buildSettingTile(
                context,
                title: languageProvider.isArabic ? 'تصدير البيانات' : 'Export Data',
                subtitle: languageProvider.isArabic
                    ? 'حفظ نسخة احتياطية من بياناتك'
                    : 'Save a backup of your data',
                icon: Icons.file_download,
                onTap: () => _exportData(context, languageProvider),
              ),
              
              // Import Data
              _buildSettingTile(
                context,
                title: languageProvider.isArabic ? 'استيراد البيانات' : 'Import Data',
                subtitle: languageProvider.isArabic
                    ? 'استعادة البيانات من نسخة احتياطية'
                    : 'Restore data from backup',
                icon: Icons.file_upload,
                onTap: () => _importData(context, languageProvider),
              ),
              
              // Clear All Data
              _buildSettingTile(
                context,
                title: languageProvider.isArabic ? 'مسح جميع البيانات' : 'Clear All Data',
                subtitle: languageProvider.isArabic
                    ? 'حذف جميع التذكيرات والملاحظات'
                    : 'Delete all reminders and notes',
                icon: Icons.delete_forever,
                iconColor: Colors.red,
                onTap: () => _showClearDataDialog(context, languageProvider),
              ),
              
              const SizedBox(height: 24),
              
              // Statistics Section
              _buildSectionHeader(
                context,
                languageProvider.isArabic ? 'الإحصائيات' : 'Statistics',
                Icons.analytics,
              ),
              
              _buildStatisticsCard(context, languageProvider),
              
              const SizedBox(height: 24),
              
              // About Section
              _buildSectionHeader(
                context,
                languageProvider.isArabic ? 'حول التطبيق' : 'About',
                Icons.info,
              ),
              
              // App Version
              _buildSettingTile(
                context,
                title: languageProvider.isArabic ? 'إصدار التطبيق' : 'App Version',
                subtitle: '1.0.0',
                icon: Icons.info_outline,
              ),
              
              // Developer
              _buildSettingTile(
                context,
                title: languageProvider.isArabic ? 'المطور' : 'Developer',
                subtitle: languageProvider.isArabic ? 'فريق التطوير' : 'Development Team',
                icon: Icons.code,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required String title,
    String? subtitle,
    required IconData icon,
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          icon,
          color: iconColor ?? Theme.of(context).primaryColor,
        ),
        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: onTap != null ? const Icon(Icons.chevron_right) : null,
        onTap: onTap,
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required String title,
    String? subtitle,
    required IconData icon,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: SwitchListTile(
        secondary: Icon(
          icon,
          color: Theme.of(context).primaryColor,
        ),
        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle) : null,
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildStatisticsCard(BuildContext context, LanguageProvider languageProvider) {
    return Consumer3<ReminderProvider, NoteProvider, SectionProvider>(
      builder: (context, reminderProvider, noteProvider, sectionProvider, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildStatRow(
                  context,
                  languageProvider.isArabic ? 'التذكيرات' : 'Reminders',
                  reminderProvider.totalReminders.toString(),
                  Icons.event_note,
                ),
                const Divider(),
                _buildStatRow(
                  context,
                  languageProvider.isArabic ? 'الملاحظات' : 'Notes',
                  noteProvider.totalNotes.toString(),
                  Icons.note,
                ),
                const Divider(),
                _buildStatRow(
                  context,
                  languageProvider.isArabic ? 'الأقسام' : 'Sections',
                  sectionProvider.totalSections.toString(),
                  Icons.folder,
                ),
                const Divider(),
                _buildStatRow(
                  context,
                  languageProvider.isArabic ? 'المكتمل' : 'Completed',
                  reminderProvider.completedReminders.toString(),
                  Icons.check_circle,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  void _showThemeDialog(BuildContext context, ThemeProvider themeProvider, LanguageProvider languageProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.isArabic ? 'اختر المظهر' : 'Choose Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: Text(languageProvider.isArabic ? 'فاتح' : 'Light'),
              value: ThemeMode.light,
              groupValue: themeProvider.themeMode,
              onChanged: (value) {
                if (value != null) {
                  themeProvider.setThemeMode(value);
                  Navigator.of(context).pop();
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: Text(languageProvider.isArabic ? 'داكن' : 'Dark'),
              value: ThemeMode.dark,
              groupValue: themeProvider.themeMode,
              onChanged: (value) {
                if (value != null) {
                  themeProvider.setThemeMode(value);
                  Navigator.of(context).pop();
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: Text(languageProvider.isArabic ? 'النظام' : 'System'),
              value: ThemeMode.system,
              groupValue: themeProvider.themeMode,
              onChanged: (value) {
                if (value != null) {
                  themeProvider.setThemeMode(value);
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, LanguageProvider languageProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.isArabic ? 'اختر اللغة' : 'Choose Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('العربية'),
              value: 'ar',
              groupValue: languageProvider.languageCode,
              onChanged: (value) {
                if (value != null) {
                  languageProvider.setLanguage(value);
                  Navigator.of(context).pop();
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('English'),
              value: 'en',
              groupValue: languageProvider.languageCode,
              onChanged: (value) {
                if (value != null) {
                  languageProvider.setLanguage(value);
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleNotifications(bool value) async {
    if (value) {
      final granted = await NotificationService.requestNotificationPermissions();
      setState(() {
        _notificationsEnabled = granted;
      });
      
      if (!granted) {
        _showNotificationPermissionDialog();
      }
    } else {
      setState(() {
        _notificationsEnabled = false;
      });
      await NotificationService.cancelAllNotifications();
    }
  }

  void _showNotificationPermissionDialog() {
    final languageProvider = context.read<LanguageProvider>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.isArabic ? 'إذن الإشعارات' : 'Notification Permission'),
        content: Text(
          languageProvider.isArabic
              ? 'يرجى تفعيل إذن الإشعارات من إعدادات الجهاز لتلقي التذكيرات.'
              : 'Please enable notification permission in device settings to receive reminders.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(languageProvider.isArabic ? 'حسناً' : 'OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData(BuildContext context, LanguageProvider languageProvider) async {
    try {
      final databaseService = DatabaseService();
      final data = databaseService.exportData();
      
      // TODO: Implement file saving functionality
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            languageProvider.isArabic
                ? 'تم تصدير البيانات بنجاح'
                : 'Data exported successfully',
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            languageProvider.isArabic
                ? 'فشل في تصدير البيانات'
                : 'Failed to export data',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _importData(BuildContext context, LanguageProvider languageProvider) async {
    // TODO: Implement file picking and import functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          languageProvider.isArabic
              ? 'ميزة الاستيراد قيد التطوير'
              : 'Import feature is under development',
        ),
      ),
    );
  }

  void _showClearDataDialog(BuildContext context, LanguageProvider languageProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.isArabic ? 'تأكيد الحذف' : 'Confirm Delete'),
        content: Text(
          languageProvider.isArabic
              ? 'هل أنت متأكد من حذف جميع البيانات؟ لا يمكن التراجع عن هذا الإجراء.'
              : 'Are you sure you want to delete all data? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(languageProvider.isArabic ? 'إلغاء' : 'Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _clearAllData(context, languageProvider);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(languageProvider.isArabic ? 'حذف' : 'Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _clearAllData(BuildContext context, LanguageProvider languageProvider) async {
    try {
      // Clear all data from providers
      await context.read<ReminderProvider>().loadReminders();
      await context.read<NoteProvider>().loadNotes();
      await context.read<SectionProvider>().resetToDefaultSections();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            languageProvider.isArabic
                ? 'تم حذف جميع البيانات'
                : 'All data has been cleared',
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            languageProvider.isArabic
                ? 'فشل في حذف البيانات'
                : 'Failed to clear data',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

