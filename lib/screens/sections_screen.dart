import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/section_provider.dart';
import 'add_section_screen.dart';

class SectionsScreen extends StatefulWidget {
  const SectionsScreen({super.key});

  @override
  State<SectionsScreen> createState() => _SectionsScreenState();
}

class _SectionsScreenState extends State<SectionsScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, SectionProvider>(
      builder: (context, languageProvider, sectionProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              languageProvider.isArabic ? 'الأقسام' : 'Sections',
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {
                  // TODO: Implement search
                },
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'sort':
                      _showSortDialog(sectionProvider, languageProvider);
                      break;
                    case 'reset':
                      _showResetDialog(sectionProvider, languageProvider);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'sort',
                    child: Row(
                      children: [
                        const Icon(Icons.sort),
                        const SizedBox(width: 8),
                        Text(languageProvider.isArabic ? 'ترتيب' : 'Sort'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'reset',
                    child: Row(
                      children: [
                        const Icon(Icons.restore),
                        const SizedBox(width: 8),
                        Text(languageProvider.isArabic ? 'إعادة تعيين' : 'Reset'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: sectionProvider.sections.isEmpty
              ? _buildEmptyState(languageProvider)
              : _buildSectionsList(sectionProvider, languageProvider),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AddSectionScreen(),
                ),
              );
            },
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(LanguageProvider languageProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            languageProvider.isArabic ? 'لا توجد أقسام' : 'No sections yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            languageProvider.isArabic
                ? 'اضغط على + لإضافة قسم جديد'
                : 'Tap + to add a new section',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionsList(SectionProvider sectionProvider, LanguageProvider languageProvider) {
    final sectionsWithStats = sectionProvider.getSectionsWithStats();
    
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sectionsWithStats.length,
      onReorder: (oldIndex, newIndex) {
        sectionProvider.reorderSections(oldIndex, newIndex);
      },
      itemBuilder: (context, index) {
        final sectionData = sectionsWithStats[index];
        final section = sectionData['section'];
        final reminderCount = sectionData['reminderCount'] as int;
        final noteCount = sectionData['noteCount'] as int;
        final totalItems = sectionData['totalItems'] as int;
        
        return Card(
          key: ValueKey(section.id),
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () {
              // TODO: Navigate to section details
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Section Icon and Color
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: section.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: section.color.withOpacity(0.3),
                          ),
                        ),
                        child: Icon(
                          section.iconData,
                          color: section.color,
                          size: 20,
                        ),
                      ),
                      
                      const SizedBox(width: 12),
                      
                      // Section Name and Description
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    section.name,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (section.isDefault)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.blue.withOpacity(0.3),
                                      ),
                                    ),
                                    child: Text(
                                      languageProvider.isArabic ? 'افتراضي' : 'Default',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.blue,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            if (section.description.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                section.description,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      
                      // Actions Menu
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, size: 20),
                        onSelected: (value) {
                          switch (value) {
                            case 'edit':
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => AddSectionScreen(section: section),
                                ),
                              );
                              break;
                            case 'duplicate':
                              sectionProvider.duplicateSection(section.id);
                              break;
                            case 'delete':
                              if (!section.isDefault) {
                                _showDeleteDialog(section.id, section.name, languageProvider);
                              }
                              break;
                          }
                        },
                        itemBuilder: (context) => [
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
                            value: 'duplicate',
                            child: Row(
                              children: [
                                const Icon(Icons.copy, size: 20),
                                const SizedBox(width: 8),
                                Text(languageProvider.isArabic ? 'نسخ' : 'Duplicate'),
                              ],
                            ),
                          ),
                          if (!section.isDefault)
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
                      
                      // Reorder Handle
                      const Icon(
                        Icons.drag_handle,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Statistics Row
                  Row(
                    children: [
                      _buildStatChip(
                        context,
                        languageProvider.isArabic ? 'تذكيرات' : 'Reminders',
                        reminderCount.toString(),
                        Icons.event_note,
                        Colors.blue,
                      ),
                      const SizedBox(width: 8),
                      _buildStatChip(
                        context,
                        languageProvider.isArabic ? 'ملاحظات' : 'Notes',
                        noteCount.toString(),
                        Icons.note,
                        Colors.green,
                      ),
                      const Spacer(),
                      Text(
                        languageProvider.isArabic
                            ? 'المجموع: $totalItems'
                            : 'Total: $totalItems',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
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

  Widget _buildStatChip(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showSortDialog(SectionProvider sectionProvider, LanguageProvider languageProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.isArabic ? 'ترتيب الأقسام' : 'Sort Sections'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: SectionSortBy.values.map((sortBy) {
            String title;
            switch (sortBy) {
              case SectionSortBy.name:
                title = languageProvider.isArabic ? 'الاسم' : 'Name';
                break;
              case SectionSortBy.createdAt:
                title = languageProvider.isArabic ? 'تاريخ الإنشاء' : 'Created Date';
                break;
              case SectionSortBy.updatedAt:
                title = languageProvider.isArabic ? 'تاريخ التحديث' : 'Updated Date';
                break;
              case SectionSortBy.sortOrder:
                title = languageProvider.isArabic ? 'الترتيب المخصص' : 'Custom Order';
                break;
            }
            
            return RadioListTile<SectionSortBy>(
              title: Text(title),
              value: sortBy,
              groupValue: sectionProvider.sortBy,
              onChanged: (value) {
                if (value != null) {
                  sectionProvider.sortSections(value);
                  Navigator.of(context).pop();
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showResetDialog(SectionProvider sectionProvider, LanguageProvider languageProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.isArabic ? 'إعادة تعيين الأقسام' : 'Reset Sections'),
        content: Text(
          languageProvider.isArabic
              ? 'هل تريد إعادة تعيين الأقسام إلى الإعدادات الافتراضية؟ سيتم حذف جميع الأقسام المخصصة.'
              : 'Do you want to reset sections to default settings? All custom sections will be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(languageProvider.isArabic ? 'إلغاء' : 'Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              sectionProvider.resetToDefaultSections();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    languageProvider.isArabic
                        ? 'تم إعادة تعيين الأقسام'
                        : 'Sections have been reset',
                  ),
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.orange),
            child: Text(languageProvider.isArabic ? 'إعادة تعيين' : 'Reset'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(String sectionId, String sectionName, LanguageProvider languageProvider) {
    final sectionProvider = context.read<SectionProvider>();
    final canDelete = sectionProvider.canDeleteSection(sectionId);
    
    if (!canDelete) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(languageProvider.isArabic ? 'لا يمكن الحذف' : 'Cannot Delete'),
          content: Text(
            languageProvider.isArabic
                ? 'لا يمكن حذف هذا القسم لأنه يحتوي على تذكيرات أو ملاحظات. يرجى نقل المحتوى إلى قسم آخر أولاً.'
                : 'Cannot delete this section because it contains reminders or notes. Please move the content to another section first.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(languageProvider.isArabic ? 'حسناً' : 'OK'),
            ),
          ],
        ),
      );
      return;
    }
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.isArabic ? 'حذف القسم' : 'Delete Section'),
        content: Text(
          languageProvider.isArabic
              ? 'هل أنت متأكد من حذف القسم "$sectionName"؟'
              : 'Are you sure you want to delete the section "$sectionName"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(languageProvider.isArabic ? 'إلغاء' : 'Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              sectionProvider.deleteSection(sectionId);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    languageProvider.isArabic
                        ? 'تم حذف القسم'
                        : 'Section deleted',
                  ),
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(languageProvider.isArabic ? 'حذف' : 'Delete'),
          ),
        ],
      ),
    );
  }
}

