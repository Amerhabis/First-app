import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/reminder.dart';
import '../models/section.dart';
import '../providers/language_provider.dart';
import '../utils/app_theme.dart';

class ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final Section? section;
  final VoidCallback? onTap;
  final VoidCallback? onToggleComplete;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showActions;

  const ReminderCard({
    super.key,
    required this.reminder,
    this.section,
    this.onTap,
    this.onToggleComplete,
    this.onEdit,
    this.onDelete,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row
                  Row(
                    children: [
                      // Completion Checkbox
                      GestureDetector(
                        onTap: onToggleComplete,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: reminder.isCompleted
                                  ? AppTheme.successColor
                                  : Colors.grey.shade400,
                              width: 2,
                            ),
                            color: reminder.isCompleted
                                ? AppTheme.successColor
                                : Colors.transparent,
                          ),
                          child: reminder.isCompleted
                              ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                      
                      const SizedBox(width: 12),
                      
                      // Title and Section
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reminder.title,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                decoration: reminder.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: reminder.isCompleted
                                    ? Colors.grey.shade600
                                    : null,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (section != null) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: section!.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    section!.name,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: section!.color,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      
                      // Priority Indicator
                      _buildPriorityIndicator(),
                      
                      // Actions Menu
                      if (showActions)
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, size: 20),
                          onSelected: (value) {
                            switch (value) {
                              case 'edit':
                                onEdit?.call();
                                break;
                              case 'delete':
                                onDelete?.call();
                                break;
                              case 'toggle':
                                onToggleComplete?.call();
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
                              value: 'edit',
                              child: Row(
                                children: [
                                  const Icon(Icons.edit, size: 20),
                                  const SizedBox(width: 8),
                                  Text(languageProvider.isArabic ? 'تحرير' : 'Edit'),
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
                  
                  // Description
                  if (reminder.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      reminder.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: reminder.isCompleted
                            ? Colors.grey.shade500
                            : Colors.grey.shade700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  
                  const SizedBox(height: 12),
                  
                  // Footer Row
                  Row(
                    children: [
                      // Date and Time
                      Icon(
                        Icons.schedule,
                        size: 16,
                        color: _getDateTimeColor(),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDateTime(languageProvider),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _getDateTimeColor(),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      
                      const Spacer(),
                      
                      // Status Indicators
                      if (reminder.isOverdue && !reminder.isCompleted)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.errorColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.errorColor.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            languageProvider.isArabic ? 'متأخر' : 'Overdue',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.errorColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else if (reminder.isToday && !reminder.isCompleted)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.primaryColor.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            languageProvider.isArabic ? 'اليوم' : 'Today',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else if (reminder.isCompleted)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.successColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.successColor.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            languageProvider.isArabic ? 'مكتمل' : 'Completed',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.successColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      
                      // Notification Indicator
                      if (reminder.hasNotification && !reminder.isCompleted)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Icon(
                            Icons.notifications_active,
                            size: 16,
                            color: AppTheme.accentColor,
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

  Widget _buildPriorityIndicator() {
    Color priorityColor;
    switch (reminder.priority) {
      case Priority.high:
        priorityColor = AppTheme.errorColor;
        break;
      case Priority.medium:
        priorityColor = AppTheme.accentColor;
        break;
      case Priority.low:
        priorityColor = AppTheme.successColor;
        break;
    }

    return Container(
      width: 4,
      height: 40,
      decoration: BoxDecoration(
        color: priorityColor,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Color _getDateTimeColor() {
    if (reminder.isCompleted) {
      return Colors.grey.shade500;
    } else if (reminder.isOverdue) {
      return AppTheme.errorColor;
    } else if (reminder.isToday) {
      return AppTheme.primaryColor;
    } else {
      return Colors.grey.shade600;
    }
  }

  String _formatDateTime(LanguageProvider languageProvider) {
    final date = languageProvider.formatDate(reminder.dateTime);
    final time = languageProvider.formatTime(TimeOfDay.fromDateTime(reminder.dateTime));
    
    if (reminder.isToday) {
      return languageProvider.isArabic ? 'اليوم $time' : 'Today $time';
    } else if (reminder.isTomorrow) {
      return languageProvider.isArabic ? 'غداً $time' : 'Tomorrow $time';
    } else {
      return '$date $time';
    }
  }
}

