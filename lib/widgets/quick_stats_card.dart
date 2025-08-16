import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../utils/app_theme.dart';

class QuickStatsCard extends StatelessWidget {
  final int totalReminders;
  final int completedReminders;
  final int overdueReminders;
  final int todayReminders;

  const QuickStatsCard({
    super.key,
    required this.totalReminders,
    required this.completedReminders,
    required this.overdueReminders,
    required this.todayReminders,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  languageProvider.isArabic ? 'نظرة سريعة' : 'Quick Overview',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        context,
                        languageProvider,
                        icon: Icons.event_note,
                        label: languageProvider.isArabic ? 'المجموع' : 'Total',
                        value: totalReminders.toString(),
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        context,
                        languageProvider,
                        icon: Icons.check_circle,
                        label: languageProvider.isArabic ? 'مكتمل' : 'Completed',
                        value: completedReminders.toString(),
                        color: AppTheme.successColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        context,
                        languageProvider,
                        icon: Icons.schedule,
                        label: languageProvider.isArabic ? 'اليوم' : 'Today',
                        value: todayReminders.toString(),
                        color: AppTheme.accentColor,
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        context,
                        languageProvider,
                        icon: Icons.warning,
                        label: languageProvider.isArabic ? 'متأخر' : 'Overdue',
                        value: overdueReminders.toString(),
                        color: AppTheme.errorColor,
                      ),
                    ),
                  ],
                ),
                if (totalReminders > 0) ...[
                  const SizedBox(height: 16),
                  _buildProgressBar(context, languageProvider),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    LanguageProvider languageProvider, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context, LanguageProvider languageProvider) {
    final completionRate = totalReminders > 0 ? completedReminders / totalReminders : 0.0;
    final percentage = (completionRate * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              languageProvider.isArabic ? 'معدل الإنجاز' : 'Completion Rate',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '$percentage%',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.successColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: completionRate,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.successColor),
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              languageProvider.isArabic
                  ? '$completedReminders من $totalReminders'
                  : '$completedReminders of $totalReminders',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            if (overdueReminders > 0)
              Text(
                languageProvider.isArabic
                    ? '$overdueReminders متأخر'
                    : '$overdueReminders overdue',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.errorColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

