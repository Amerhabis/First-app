import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/note_provider.dart';
import '../providers/section_provider.dart';
import '../models/note.dart';
import '../utils/app_theme.dart';
import 'add_note_screen.dart';

class NoteDetailsScreen extends StatefulWidget {
  final String noteId;

  const NoteDetailsScreen({
    super.key,
    required this.noteId,
  });

  @override
  State<NoteDetailsScreen> createState() => _NoteDetailsScreenState();
}

class _NoteDetailsScreenState extends State<NoteDetailsScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, NoteProvider, SectionProvider>(
      builder: (context, languageProvider, noteProvider, sectionProvider, child) {
        final note = noteProvider.getNoteById(widget.noteId);
        
        if (note == null) {
          return Scaffold(
            appBar: AppBar(
              title: Text(languageProvider.isArabic ? 'الملاحظة غير موجودة' : 'Note Not Found'),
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
                        ? 'لم يتم العثور على الملاحظة'
                        : 'Note not found',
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

        final section = sectionProvider.getSectionById(note.sectionId);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              languageProvider.isArabic ? 'تفاصيل الملاحظة' : 'Note Details',
            ),
            actions: [
              IconButton(
                icon: Icon(
                  note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                  color: note.isPinned ? AppTheme.primaryColor : null,
                ),
                onPressed: () => _togglePin(note),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _editNote(note),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'duplicate':
                      _duplicateNote(note);
                      break;
                    case 'delete':
                      _showDeleteDialog(note, languageProvider);
                      break;
                  }
                },
                itemBuilder: (context) => [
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
                      // Title Card
                      _buildTitleCard(note, languageProvider),
                      
                      const SizedBox(height: 16),
                      
                      // Content Card
                      if (note.content.isNotEmpty)
                        _buildContentCard(note, languageProvider),
                      
                      if (note.content.isNotEmpty)
                        const SizedBox(height: 16),
                      
                      // Section and Tags Card
                      _buildSectionTagsCard(note, section, languageProvider),
                      
                      const SizedBox(height: 16),
                      
                      // Metadata Card
                      _buildMetadataCard(note, languageProvider),
                      
                      const SizedBox(height: 32),
                      
                      // Action Buttons
                      _buildActionButtons(note, languageProvider),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildTitleCard(Note note, LanguageProvider languageProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    note.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (note.isPinned)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.push_pin,
                          size: 14,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          languageProvider.isArabic ? 'مثبت' : 'Pinned',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 6),
                Text(
                  languageProvider.isArabic
                      ? 'آخر تحديث: ${languageProvider.getRelativeTimeString(note.updatedAt)}'
                      : 'Last updated: ${languageProvider.getRelativeTimeString(note.updatedAt)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentCard(Note note, LanguageProvider languageProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.description,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  languageProvider.isArabic ? 'المحتوى' : 'Content',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey.shade200,
                ),
              ),
              child: Text(
                note.content,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTagsCard(Note note, section, LanguageProvider languageProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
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
                  languageProvider.isArabic ? 'القسم والعلامات' : 'Section & Tags',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Section
            Row(
              children: [
                Text(
                  languageProvider.isArabic ? 'القسم:' : 'Section:',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(width: 12),
                if (section != null) ...[
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: section.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    section.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: section.color,
                    ),
                  ),
                ] else
                  Text(
                    languageProvider.isArabic ? 'غير محدد' : 'Not specified',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
              ],
            ),
            
            if (note.tags.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    languageProvider.isArabic ? 'العلامات:' : 'Tags:',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: note.tags.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppTheme.primaryColor.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetadataCard(Note note, LanguageProvider languageProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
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
              languageProvider.formatDateTime(note.createdAt),
              Icons.add_circle_outline,
            ),
            
            const SizedBox(height: 12),
            
            _buildMetadataRow(
              languageProvider.isArabic ? 'آخر تحديث' : 'Last Updated',
              languageProvider.formatDateTime(note.updatedAt),
              Icons.update,
            ),
            
            const SizedBox(height: 12),
            
            _buildMetadataRow(
              languageProvider.isArabic ? 'عدد الكلمات' : 'Word Count',
              '${note.wordCount}',
              Icons.text_fields,
            ),
            
            const SizedBox(height: 12),
            
            _buildMetadataRow(
              languageProvider.isArabic ? 'عدد الأحرف' : 'Character Count',
              '${note.characterCount}',
              Icons.format_size,
            ),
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
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey.shade700,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(Note note, LanguageProvider languageProvider) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () => _togglePin(note),
            icon: Icon(
              note.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
            ),
            label: Text(
              note.isPinned
                  ? (languageProvider.isArabic ? 'إلغاء التثبيت' : 'Unpin Note')
                  : (languageProvider.isArabic ? 'تثبيت الملاحظة' : 'Pin Note'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: note.isPinned ? AppTheme.accentColor : AppTheme.primaryColor,
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _editNote(note),
                icon: const Icon(Icons.edit),
                label: Text(languageProvider.isArabic ? 'تحرير' : 'Edit'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _duplicateNote(note),
                icon: const Icon(Icons.copy),
                label: Text(languageProvider.isArabic ? 'نسخ' : 'Duplicate'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _editNote(Note note) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddNoteScreen(note: note),
      ),
    );
  }

  void _togglePin(Note note) async {
    setState(() {
      _isLoading = true;
    });

    try {
      await context.read<NoteProvider>().toggleNotePin(note.id);
      
      if (mounted) {
        final languageProvider = context.read<LanguageProvider>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              note.isPinned
                  ? (languageProvider.isArabic ? 'تم إلغاء تثبيت الملاحظة' : 'Note unpinned')
                  : (languageProvider.isArabic ? 'تم تثبيت الملاحظة' : 'Note pinned'),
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
                  ? 'حدث خطأ أثناء تحديث الملاحظة'
                  : 'Error updating note',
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

  void _duplicateNote(Note note) async {
    try {
      final duplicatedNote = Note(
        title: '${note.title} - ${context.read<LanguageProvider>().isArabic ? 'نسخة' : 'Copy'}',
        content: note.content,
        sectionId: note.sectionId,
        tags: List.from(note.tags),
        isPinned: false,
      );
      
      await context.read<NoteProvider>().addNote(duplicatedNote);
      
      if (mounted) {
        final languageProvider = context.read<LanguageProvider>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              languageProvider.isArabic
                  ? 'تم نسخ الملاحظة بنجاح'
                  : 'Note duplicated successfully',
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
                  ? 'حدث خطأ أثناء نسخ الملاحظة'
                  : 'Error duplicating note',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showDeleteDialog(Note note, LanguageProvider languageProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.isArabic ? 'حذف الملاحظة' : 'Delete Note'),
        content: Text(
          languageProvider.isArabic
              ? 'هل أنت متأكد من حذف هذه الملاحظة؟'
              : 'Are you sure you want to delete this note?',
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
                await context.read<NoteProvider>().deleteNote(note.id);
                
                if (mounted) {
                  Navigator.of(context).pop(); // Go back to previous screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        languageProvider.isArabic
                            ? 'تم حذف الملاحظة'
                            : 'Note deleted',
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
                            ? 'حدث خطأ أثناء حذف الملاحظة'
                            : 'Error deleting note',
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

