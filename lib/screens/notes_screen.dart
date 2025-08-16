import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/note_provider.dart';
import '../providers/section_provider.dart';
import 'add_note_screen.dart';
import 'note_details_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, NoteProvider>(
      builder: (context, languageProvider, noteProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              languageProvider.isArabic ? 'الملاحظات' : 'Notes',
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {
                  // TODO: Navigate to search screen
                },
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  // TODO: Handle menu actions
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
                    value: 'filter',
                    child: Row(
                      children: [
                        const Icon(Icons.filter_list),
                        const SizedBox(width: 8),
                        Text(languageProvider.isArabic ? 'تصفية' : 'Filter'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: noteProvider.notes.isEmpty
              ? _buildEmptyState(languageProvider)
              : _buildNotesList(noteProvider, languageProvider),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AddNoteScreen(),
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
            Icons.note_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            languageProvider.isArabic ? 'لا توجد ملاحظات' : 'No notes yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            languageProvider.isArabic
                ? 'اضغط على + لإضافة ملاحظة جديدة'
                : 'Tap + to add a new note',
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

  Widget _buildNotesList(NoteProvider noteProvider, LanguageProvider languageProvider) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: noteProvider.notes.length,
      itemBuilder: (context, index) {
        final note = noteProvider.notes[index];
        final section = context.read<SectionProvider>().getSectionById(note.sectionId);
        
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => NoteDetailsScreen(noteId: note.id),
                      ),
                    );
                  },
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (note.isPinned)
                        Icon(
                          Icons.push_pin,
                          size: 16,
                          color: Theme.of(context).primaryColor,
                        ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, size: 20),
                        onSelected: (value) {
                          switch (value) {
                            case 'pin':
                              noteProvider.toggleNotePin(note.id);
                              break;
                            case 'edit':
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => AddNoteScreen(note: note),
                                ),
                              );
                              break;
                            case 'delete':
                              _showDeleteDialog(note.id, languageProvider);
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'pin',
                            child: Row(
                              children: [
                                Icon(
                                  note.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  note.isPinned
                                      ? (languageProvider.isArabic ? 'إلغاء التثبيت' : 'Unpin')
                                      : (languageProvider.isArabic ? 'تثبيت' : 'Pin'),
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
                  
                  if (note.content.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      note.contentPreview,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade700,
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
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      
                      Icon(
                        Icons.access_time,
                        size: 14,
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
                      
                      if (note.tags.isNotEmpty) ...[
                        Icon(
                          Icons.local_offer,
                          size: 14,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${note.tags.length}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ],
                  ),
                  
                  if (note.tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: note.tags.take(3).map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Theme.of(context).primaryColor.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontSize: 10,
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showDeleteDialog(String noteId, LanguageProvider languageProvider) {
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
            onPressed: () {
              Navigator.of(context).pop();
              context.read<NoteProvider>().deleteNote(noteId);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    languageProvider.isArabic
                        ? 'تم حذف الملاحظة'
                        : 'Note deleted',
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

