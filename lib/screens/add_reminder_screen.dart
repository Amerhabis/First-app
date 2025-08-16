import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/section_provider.dart';
import '../models/reminder.dart';
import '../models/section.dart';

class AddReminderScreen extends StatefulWidget {
  final DateTime? selectedDate;
  final Reminder? reminder; // For editing

  const AddReminderScreen({
    super.key,
    this.selectedDate,
    this.reminder,
  });

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String? _selectedSectionId;
  Priority _selectedPriority = Priority.medium;
  bool _hasNotification = true;
  bool _isLoading = false;

  bool get _isEditing => widget.reminder != null;

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    if (_isEditing) {
      // Editing existing reminder
      final reminder = widget.reminder!;
      _titleController.text = reminder.title;
      _descriptionController.text = reminder.description;
      _selectedDate = DateTime(
        reminder.dateTime.year,
        reminder.dateTime.month,
        reminder.dateTime.day,
      );
      _selectedTime = TimeOfDay.fromDateTime(reminder.dateTime);
      _selectedSectionId = reminder.sectionId;
      _selectedPriority = reminder.priority;
      _hasNotification = reminder.hasNotification;
    } else {
      // Adding new reminder
      if (widget.selectedDate != null) {
        _selectedDate = widget.selectedDate!;
      }
      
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
    _descriptionController.dispose();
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
                  ? (languageProvider.isArabic ? 'تحرير التذكير' : 'Edit Reminder')
                  : (languageProvider.isArabic ? 'إضافة تذكير' : 'Add Reminder'),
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
                  onPressed: _saveReminder,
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
                        ? 'أدخل عنوان التذكير'
                        : 'Enter reminder title',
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
                
                // Description Field
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: languageProvider.isArabic ? 'الوصف' : 'Description',
                    hintText: languageProvider.isArabic
                        ? 'أدخل وصف التذكير (اختياري)'
                        : 'Enter reminder description (optional)',
                    prefixIcon: const Icon(Icons.description),
                  ),
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                ),
                
                const SizedBox(height: 24),
                
                // Date and Time Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          languageProvider.isArabic ? 'التاريخ والوقت' : 'Date & Time',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Date Picker
                        ListTile(
                          leading: const Icon(Icons.calendar_today),
                          title: Text(languageProvider.isArabic ? 'التاريخ' : 'Date'),
                          subtitle: Text(languageProvider.formatDate(_selectedDate)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _selectDate,
                        ),
                        
                        const Divider(),
                        
                        // Time Picker
                        ListTile(
                          leading: const Icon(Icons.access_time),
                          title: Text(languageProvider.isArabic ? 'الوقت' : 'Time'),
                          subtitle: Text(languageProvider.formatTime(_selectedTime)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _selectTime,
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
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
                
                // Priority Selection
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          languageProvider.isArabic ? 'الأولوية' : 'Priority',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        Row(
                          children: Priority.values.map((priority) {
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: ChoiceChip(
                                  label: Text(
                                    languageProvider.isArabic
                                        ? priority.name
                                        : priority.nameEn,
                                  ),
                                  selected: _selectedPriority == priority,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() {
                                        _selectedPriority = priority;
                                      });
                                    }
                                  },
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Notification Setting
                Card(
                  child: SwitchListTile(
                    secondary: const Icon(Icons.notifications),
                    title: Text(
                      languageProvider.isArabic ? 'تفعيل الإشعار' : 'Enable Notification',
                    ),
                    subtitle: Text(
                      languageProvider.isArabic
                          ? 'تلقي إشعار عند حلول موعد التذكير'
                          : 'Receive notification when reminder is due',
                    ),
                    value: _hasNotification,
                    onChanged: (value) {
                      setState(() {
                        _hasNotification = value;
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
                    onPressed: _isLoading ? null : _saveReminder,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            _isEditing
                                ? (languageProvider.isArabic ? 'تحديث التذكير' : 'Update Reminder')
                                : (languageProvider.isArabic ? 'إضافة التذكير' : 'Add Reminder'),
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

  Future<void> _selectDate() async {
    final languageProvider = context.read<LanguageProvider>();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      locale: Locale(languageProvider.languageCode),
    );
    
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _saveReminder() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final reminderDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final reminder = Reminder(
        id: _isEditing ? widget.reminder!.id : null,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        dateTime: reminderDateTime,
        sectionId: _selectedSectionId!,
        priority: _selectedPriority,
        hasNotification: _hasNotification,
        createdAt: _isEditing ? widget.reminder!.createdAt : null,
      );

      final reminderProvider = context.read<ReminderProvider>();
      
      if (_isEditing) {
        await reminderProvider.updateReminder(reminder);
      } else {
        await reminderProvider.addReminder(reminder);
      }

      if (mounted) {
        final languageProvider = context.read<LanguageProvider>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? (languageProvider.isArabic ? 'تم تحديث التذكير بنجاح' : 'Reminder updated successfully')
                  : (languageProvider.isArabic ? 'تم إضافة التذكير بنجاح' : 'Reminder added successfully'),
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
                  ? 'حدث خطأ أثناء حفظ التذكير'
                  : 'Error occurred while saving reminder',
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

