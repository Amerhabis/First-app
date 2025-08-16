import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/section_provider.dart';
import '../models/reminder.dart';
import '../utils/app_theme.dart';
import 'add_reminder_screen.dart';

class ReminderDetailsScreen extends StatefulWidget {
  final String reminderId;

  const ReminderDetailsScreen({
    super.key,
    required this.reminderId,
  });

  @override
  State<ReminderDetailsScreen> createState() => _ReminderDetailsScreenState();
}

class _ReminderDetailsScreenState extends State<ReminderDetailsScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ReminderProvider, SectionProvider>(
      builder: (context, languageProvider, reminderProvider, sectionProvider, child) {
        final reminder = reminderProvider.getReminderById(widget.reminderId);
        
        if (reminder == null) {
          return Scaffold(
            appBar: AppBar(
              title: Text(languageProvider.isArabic ? 'التذكير غير موجود' : 'Reminder Not Found'),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    languageProvider.isArabic
                        ? 'لم يتم العثور على التذكير'
                        : 'Reminder not found',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final section = sectionProvider.getSectionById(reminder.sectionId);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              languageProvider.isArabic ? 'تفاصيل التذكير' : 'Reminder Details',
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _editReminder(reminder),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'toggle':
                      _toggleCompletion(reminder);
                      break;
                    case 'duplicate':
                      _duplicateReminder(reminder);
                      break;
                    case 'delete':
                      _showDeleteDialog(reminder, languageProvider);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'toggle',
                    child: Row(
                      children: [
                        Icon(
                          reminder.isCompleted
                              ? Icons.radio_button_unchecked
                              : Icons.check_circle_outline,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          reminder.isCompleted
                              ? (languageProvider.isArabic ? 'تحديد كمعلق' : 'Mark as Pending')
                              : (languageProvider.isArabic ? 'تحديد كمكتمل' : 'Mark as Completed'),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'duplicate',
                    child: Row(
                      children: [
                        const Icon(Icons.copy, size: 20),
                        const SizedBox(width: 8),
                        Text(languageProvider.isArabic ? 'نسخ' : 'Duplicate'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(Icons.delete, size: 20, color: Colors.red),
                        const SizedBox(width: 8),
                        Text(
                          languageProvider.isArabic ? 'حذف' : 'Delete',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Card
                      _buildStatusCard(reminder, languageProvider),
                      
                      const SizedBox(height: 16),
                      
                      // Title and Description Card
                      _buildContentCard(reminder, languageProvider),
                      
                      const SizedBox(height: 16),
                      
                      // Date and Time Card
                      _buildDateTimeCard(reminder, languageProvider),
                      
                      const SizedBox(height: 16),
                      
                      // Section and Priority Card
                      _buildSectionPriorityCard(reminder, section, languageProvider),
                      
                      const SizedBox(height: 16),
                      
                      // Notification Card
                      _buildNotificationCard(reminder, languageProvider),
                      
                      const SizedBox(height: 16),
                      
                      // Metadata Card
                      _buildMetadataCard(reminder, languageProvider),
                      
                      const SizedBox(height: 32),
                      
                      // Action Buttons
                      _buildActionButtons(reminder, languageProvider),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildStatusCard(Reminder reminder, LanguageProvider languageProvider) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (reminder.isCompleted) {
      statusColor = AppTheme.successColor;
      statusText = languageProvider.isArabic ? 'مكتمل' : 'Completed';
      statusIcon = Icons.check_circle;
    } else if (reminder.isOverdue) {
      statusColor = AppTheme.errorColor;
      statusText = languageProvider.isArabic ? 'متأخر' : 'Overdue';
      statusIcon = Icons.warning;
    } else if (reminder.isToday) {
      statusColor = AppTheme.primaryColor;
      statusText = languageProvider.isArabic ? 'اليوم' : 'Today';
      statusIcon = Icons.today;
    } else {
      statusColor = AppTheme.accentColor;
      statusText = languageProvider.isArabic ? 'معلق' : 'Pending';
      statusIcon = Icons.schedule;
    }

    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              statusColor.withOpacity(0.1),
              statusColor.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                statusIcon,
                color: statusColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    statusText,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getStatusDescription(reminder, languageProvider),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentCard(Reminder reminder, LanguageProvider languageProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.title,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  languageProvider.isArabic ? 'العنوان' : 'Title',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              reminder.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                decoration: reminder.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
            
            if (reminder.description.isNotEmpty) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(
                    Icons.description,
                    color: Theme.of(context).primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    languageProvider.isArabic ? 'الوصف' : 'Description',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                reminder.description,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  height: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimeCard(Reminder reminder, LanguageProvider languageProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  languageProvider.isArabic ? 'التاريخ والوقت' : 'Date & Time',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        languageProvider.isArabic ? 'التاريخ' : 'Date',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        languageProvider.formatDate(reminder.dateTime),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        languageProvider.isArabic ? 'الوقت' : 'Time',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        languageProvider.formatTime(TimeOfDay.fromDateTime(reminder.dateTime)),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _getTimeRemaining(reminder, languageProvider),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionPriorityCard(Reminder reminder, section, LanguageProvider languageProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.category,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  languageProvider.isArabic ? 'القسم والأولوية' : 'Section & Priority',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        languageProvider.isArabic ? 'القسم' : 'Section',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (section != null)
                        Row(
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: section.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                section.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          languageProvider.isArabic ? 'غير محدد' : 'Not specified',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        languageProvider.isArabic ? 'الأولوية' : 'Priority',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getPriorityColor(reminder.priority).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _getPriorityColor(reminder.priority).withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          languageProvider.isArabic
                              ? reminder.priority.name
                              : reminder.priority.nameEn,
                          style: TextStyle(
                            color: _getPriorityColor(reminder.priority),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(Reminder reminder, LanguageProvider languageProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              reminder.hasNotification ? Icons.notifications_active : Icons.notifications_off,
              color: reminder.hasNotification ? AppTheme.primaryColor : Colors.grey.shade400,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    languageProvider.isArabic ? 'الإشعارات' : 'Notifications',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reminder.hasNotification
                        ? (languageProvider.isArabic ? 'مفعل' : 'Enabled')
                        : (languageProvider.isArabic ? 'معطل' : 'Disabled'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: reminder.hasNotification,
              onChanged: (value) => _toggleNotification(reminder, value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetadataCard(Reminder reminder, LanguageProvider languageProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  languageProvider.isArabic ? 'معلومات إضافية' : 'Additional Info',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildMetadataRow(
              languageProvider.isArabic ? 'تاريخ الإنشاء' : 'Created',
              languageProvider.formatDateTime(reminder.createdAt),
              Icons.add_circle_outline,
            ),
            
            const SizedBox(height: 12),
            
            _buildMetadataRow(
              languageProvider.isArabic ? 'آخر تحديث' : 'Last Updated',
              languageProvider.formatDateTime(reminder.updatedAt),
              Icons.update,
            ),
            
            if (reminder.isCompleted && reminder.completedAt != null) ...[
              const SizedBox(height: 12),
              _buildMetadataRow(
                languageProvider.isArabic ? 'تاريخ الإكمال' : 'Completed',
                languageProvider.formatDateTime(reminder.completedAt!),
                Icons.check_circle_outline,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetadataRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.grey.shade600,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(Reminder reminder, LanguageProvider languageProvider) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () => _toggleCompletion(reminder),
            icon: Icon(
              reminder.isCompleted ? Icons.radio_button_unchecked : Icons.check_circle,
            ),
            label: Text(
              reminder.isCompleted
                  ? (languageProvider.isArabic ? 'تحديد كمعلق' : 'Mark as Pending')
                  : (languageProvider.isArabic ? 'تحديد كمكتمل' : 'Mark as Completed'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: reminder.isCompleted ? AppTheme.accentColor : AppTheme.successColor,
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _editReminder(reminder),
                icon: const Icon(Icons.edit),
                label: Text(languageProvider.isArabic ? 'تحرير' : 'Edit'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _duplicateReminder(reminder),
                icon: const Icon(Icons.copy),
                label: Text(languageProvider.isArabic ? 'نسخ' : 'Duplicate'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _getStatusDescription(Reminder reminder, LanguageProvider languageProvider) {
    if (reminder.isCompleted) {
      return languageProvider.isArabic
          ? 'تم إكمال هذا التذكير'
          : 'This reminder has been completed';
    } else if (reminder.isOverdue) {
      return languageProvider.isArabic
          ? 'هذا التذكير متأخر عن موعده'
          : 'This reminder is overdue';
    } else if (reminder.isToday) {
      return languageProvider.isArabic
          ? 'هذا التذكير مجدول لليوم'
          : 'This reminder is scheduled for today';
    } else {
      return languageProvider.isArabic
          ? 'هذا التذكير في انتظار التنفيذ'
          : 'This reminder is pending';
    }
  }

  String _getTimeRemaining(Reminder reminder, LanguageProvider languageProvider) {
    if (reminder.isCompleted) {
      return languageProvider.isArabic ? 'مكتمل' : 'Completed';
    }
    
    final now = DateTime.now();
    final difference = reminder.dateTime.difference(now);
    
    if (difference.isNegative) {
      final overdue = now.difference(reminder.dateTime);
      if (overdue.inDays > 0) {
        return languageProvider.isArabic
            ? 'متأخر ${overdue.inDays} يوم'
            : 'Overdue by ${overdue.inDays} days';
      } else if (overdue.inHours > 0) {
        return languageProvider.isArabic
            ? 'متأخر ${overdue.inHours} ساعة'
            : 'Overdue by ${overdue.inHours} hours';
      } else {
        return languageProvider.isArabic
            ? 'متأخر ${overdue.inMinutes} دقيقة'
            : 'Overdue by ${overdue.inMinutes} minutes';
      }
    } else {
      if (difference.inDays > 0) {
        return languageProvider.isArabic
            ? 'باقي ${difference.inDays} يوم'
            : '${difference.inDays} days remaining';
      } else if (difference.inHours > 0) {
        return languageProvider.isArabic
            ? 'باقي ${difference.inHours} ساعة'
            : '${difference.inHours} hours remaining';
      } else {
        return languageProvider.isArabic
            ? 'باقي ${difference.inMinutes} دقيقة'
            : '${difference.inMinutes} minutes remaining';
      }
    }
  }

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.high:
        return AppTheme.errorColor;
      case Priority.medium:
        return AppTheme.accentColor;
      case Priority.low:
        return AppTheme.successColor;
    }
  }

  void _editReminder(Reminder reminder) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddReminderScreen(reminder: reminder),
      ),
    );
  }

  void _toggleCompletion(Reminder reminder) async {
    setState(() {
      _isLoading = true;
    });

    try {
      await context.read<ReminderProvider>().toggleReminderCompletion(reminder.id);
      
      if (mounted) {
        final languageProvider = context.read<LanguageProvider>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              reminder.isCompleted
                  ? (languageProvider.isArabic ? 'تم تحديد التذكير كمعلق' : 'Reminder marked as pending')
                  : (languageProvider.isArabic ? 'تم تحديد التذكير كمكتمل' : 'Reminder marked as completed'),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final languageProvider = context.read<LanguageProvider>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              languageProvider.isArabic
                  ? 'حدث خطأ أثناء تحديث التذكير'
                  : 'Error updating reminder',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _toggleNotification(Reminder reminder, bool value) async {
    try {
      final updatedReminder = reminder.copyWith(hasNotification: value);
      await context.read<ReminderProvider>().updateReminder(updatedReminder);
    } catch (e) {
      if (mounted) {
        final languageProvider = context.read<LanguageProvider>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              languageProvider.isArabic
                  ? 'حدث خطأ أثناء تحديث الإشعار'
                  : 'Error updating notification',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _duplicateReminder(Reminder reminder) async {
    try {
      final duplicatedReminder = Reminder(
        title: '${reminder.title} - ${context.read<LanguageProvider>().isArabic ? 'نسخة' : 'Copy'}',
        description: reminder.description,
        dateTime: reminder.dateTime.add(const Duration(days: 1)),
        sectionId: reminder.sectionId,
        priority: reminder.priority,
        hasNotification: reminder.hasNotification,
      );
      
      await context.read<ReminderProvider>().addReminder(duplicatedReminder);
      
      if (mounted) {
        final languageProvider = context.read<LanguageProvider>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              languageProvider.isArabic
                  ? 'تم نسخ التذكير بنجاح'
                  : 'Reminder duplicated successfully',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final languageProvider = context.read<LanguageProvider>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              languageProvider.isArabic
                  ? 'حدث خطأ أثناء نسخ التذكير'
                  : 'Error duplicating reminder',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showDeleteDialog(Reminder reminder, LanguageProvider languageProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.isArabic ? 'حذف التذكير' : 'Delete Reminder'),
        content: Text(
          languageProvider.isArabic
              ? 'هل أنت متأكد من حذف هذا التذكير؟'
              : 'Are you sure you want to delete this reminder?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(languageProvider.isArabic ? 'إلغاء' : 'Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              
              try {
                await context.read<ReminderProvider>().deleteReminder(reminder.id);
                
                if (mounted) {
                  Navigator.of(context).pop(); // Go back to previous screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        languageProvider.isArabic
                            ? 'تم حذف التذكير'
                            : 'Reminder deleted',
                      ),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        languageProvider.isArabic
                            ? 'حدث خطأ أثناء حذف التذكير'
                            : 'Error deleting reminder',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(languageProvider.isArabic ? 'حذف' : 'Delete'),
          ),
        ],
      ),
    );
  }
}

