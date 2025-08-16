import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/note_provider.dart';
import '../providers/section_provider.dart';
import '../models/note.dart';

class AddNoteScreen extends StatefulWidget {
  final Note? note; // For editing

  const AddNoteScreen({
    super.key,
    this.note,
  });

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _tagsController = TextEditingController();
  
  String? _selectedSectionId;
  bool _isPinned = false;
  bool _isLoading = false;
  List<String> _tags = [];

  bool get _isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    if (_isEditing) {
      // Editing existing note
      final note = widget.note!;
      _titleController.text = note.title;
      _contentController.text = note.content;
      _selectedSectionId = note.sectionId;
      _isPinned = note.isPinned;
      _tags = List.from(note.tags);
      _tagsController.text = _tags.join(', ');
    } else {
      // Adding new note
      // Set default section to first available section
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final sectionProvider = context.read<SectionProvider>();
        if (sectionProvider.sections.isNotEmpty && _selectedSectionId == null) {
          setState(() {
            _selectedSectionId = sectionProvider.sections.first.id;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, SectionProvider>(
      builder: (context, languageProvider, sectionProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              _isEditing
                  ? (languageProvider.isArabic ? 'تحرير الملاحظة' : 'Edit Note')
                  : (languageProvider.isArabic ? 'إضافة ملاحظة' : 'Add Note'),
            ),
            actions: [
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                TextButton(
                  onPressed: _saveNote,
                  child: Text(
                    languageProvider.isArabic ? 'حفظ' : 'Save',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Title Field
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: languageProvider.isArabic ? 'العنوان' : 'Title',
                    hintText: languageProvider.isArabic
                        ? 'أدخل عنوان الملاحظة'
                        : 'Enter note title',
                    prefixIcon: const Icon(Icons.title),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return languageProvider.isArabic
                          ? 'يرجى إدخال العنوان'
                          : 'Please enter a title';
                    }
                    return null;
                  },
                  textInputAction: TextInputAction.next,
                ),
                
                const SizedBox(height: 16),
                
                // Content Field
                TextFormField(
                  controller: _contentController,
                  decoration: InputDecoration(
                    labelText: languageProvider.isArabic ? 'المحتوى' : 'Content',
                    hintText: languageProvider.isArabic
                        ? 'أدخل محتوى الملاحظة'
                        : 'Enter note content',
                    prefixIcon: const Icon(Icons.description),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 8,
                  textInputAction: TextInputAction.newline,
                ),
                
                const SizedBox(height: 24),
                
                // Section Selection
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          languageProvider.isArabic ? 'القسم' : 'Section',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        DropdownButtonFormField<String>(
                          value: _selectedSectionId,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.folder),
                            hintText: languageProvider.isArabic
                                ? 'اختر القسم'
                                : 'Select section',
                          ),
                          items: sectionProvider.sections.map((section) {
                            return DropdownMenuItem<String>(
                              value: section.id,
                              child: Row(
                                children: [
                                  Container(
                                    width: 16,
                                    height: 16,
                                    decoration: BoxDecoration(
                                      color: section.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(section.name),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedSectionId = value;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return languageProvider.isArabic
                                  ? 'يرجى اختيار القسم'
                                  : 'Please select a section';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Tags Field
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          languageProvider.isArabic ? 'العلامات' : 'Tags',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        TextFormField(
                          controller: _tagsController,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.local_offer),
                            hintText: languageProvider.isArabic
                                ? 'أدخل العلامات مفصولة بفاصلة'
                                : 'Enter tags separated by commas',
                          ),
                          onChanged: (value) {
                            setState(() {
                              _tags = value
                                  .split(',')
                                  .map((tag) => tag.trim())
                                  .where((tag) => tag.isNotEmpty)
                                  .toList();
                            });
                          },
                        ),
                        
                        if (_tags.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _tags.map((tag) {
                              return Chip(
                                label: Text(tag),
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: () {
                                  setState(() {
                                    _tags.remove(tag);
                                    _tagsController.text = _tags.join(', ');
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Pin Setting
                Card(
                  child: SwitchListTile(
                    secondary: const Icon(Icons.push_pin),
                    title: Text(
                      languageProvider.isArabic ? 'تثبيت الملاحظة' : 'Pin Note',
                    ),
                    subtitle: Text(
                      languageProvider.isArabic
                          ? 'إظهار الملاحظة في المقدمة'
                          : 'Show note at the top',
                    ),
                    value: _isPinned,
                    onChanged: (value) {
                      setState(() {
                        _isPinned = value;
                      });
                    },
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveNote,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            _isEditing
                                ? (languageProvider.isArabic ? 'تحديث الملاحظة' : 'Update Note')
                                : (languageProvider.isArabic ? 'إضافة الملاحظة' : 'Add Note'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveNote() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final note = Note(
        id: _isEditing ? widget.note!.id : null,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        sectionId: _selectedSectionId!,
        tags: _tags,
        isPinned: _isPinned,
        createdAt: _isEditing ? widget.note!.createdAt : null,
      );

      final noteProvider = context.read<NoteProvider>();
      
      if (_isEditing) {
        await noteProvider.updateNote(note);
      } else {
        await noteProvider.addNote(note);
      }

      if (mounted) {
        final languageProvider = context.read<LanguageProvider>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? (languageProvider.isArabic ? 'تم تحديث الملاحظة بنجاح' : 'Note updated successfully')
                  : (languageProvider.isArabic ? 'تم إضافة الملاحظة بنجاح' : 'Note added successfully'),
            ),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        final languageProvider = context.read<LanguageProvider>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              languageProvider.isArabic
                  ? 'حدث خطأ أثناء حفظ الملاحظة'
                  : 'Error occurred while saving note',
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
}

