import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/section_provider.dart';
import '../models/section.dart';

class AddSectionScreen extends StatefulWidget {
  final Section? section; // For editing

  const AddSectionScreen({
    super.key,
    this.section,
  });

  @override
  State<AddSectionScreen> createState() => _AddSectionScreenState();
}

class _AddSectionScreenState extends State<AddSectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  Color _selectedColor = Colors.blue;
  String _selectedIcon = 'folder';
  bool _isLoading = false;

  bool get _isEditing => widget.section != null;

  // Available colors
  final List<Color> _availableColors = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
    Colors.amber,
    Colors.cyan,
    Colors.lime,
    Colors.deepOrange,
  ];

  // Available icons
  final Map<String, IconData> _availableIcons = {
    'folder': Icons.folder,
    'work': Icons.work,
    'school': Icons.school,
    'home': Icons.home,
    'favorite': Icons.favorite,
    'star': Icons.star,
    'shopping_cart': Icons.shopping_cart,
    'fitness_center': Icons.fitness_center,
    'local_hospital': Icons.local_hospital,
    'restaurant': Icons.restaurant,
    'directions_car': Icons.directions_car,
    'flight': Icons.flight,
    'music_note': Icons.music_note,
    'camera_alt': Icons.camera_alt,
    'book': Icons.book,
    'sports_soccer': Icons.sports_soccer,
  };

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    if (_isEditing) {
      // Editing existing section
      final section = widget.section!;
      _nameController.text = section.name;
      _descriptionController.text = section.description;
      _selectedColor = section.color;
      _selectedIcon = section.iconName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              _isEditing
                  ? (languageProvider.isArabic ? 'تحرير القسم' : 'Edit Section')
                  : (languageProvider.isArabic ? 'إضافة قسم' : 'Add Section'),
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
                  onPressed: _saveSection,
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
                // Preview Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          languageProvider.isArabic ? 'معاينة' : 'Preview',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _selectedColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedColor.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: _selectedColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _availableIcons[_selectedIcon],
                                  color: _selectedColor,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _nameController.text.isEmpty
                                          ? (languageProvider.isArabic ? 'اسم القسم' : 'Section Name')
                                          : _nameController.text,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (_descriptionController.text.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        _descriptionController.text,
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Name Field
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: languageProvider.isArabic ? 'اسم القسم' : 'Section Name',
                    hintText: languageProvider.isArabic
                        ? 'أدخل اسم القسم'
                        : 'Enter section name',
                    prefixIcon: const Icon(Icons.title),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return languageProvider.isArabic
                          ? 'يرجى إدخال اسم القسم'
                          : 'Please enter section name';
                    }
                    
                    // Check if name already exists
                    final sectionProvider = context.read<SectionProvider>();
                    if (sectionProvider.sectionNameExists(
                      value.trim(),
                      excludeId: _isEditing ? widget.section!.id : null,
                    )) {
                      return languageProvider.isArabic
                          ? 'اسم القسم موجود بالفعل'
                          : 'Section name already exists';
                    }
                    
                    return null;
                  },
                  textInputAction: TextInputAction.next,
                  onChanged: (value) {
                    setState(() {}); // Update preview
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Description Field
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: languageProvider.isArabic ? 'الوصف (اختياري)' : 'Description (Optional)',
                    hintText: languageProvider.isArabic
                        ? 'أدخل وصف القسم'
                        : 'Enter section description',
                    prefixIcon: const Icon(Icons.description),
                  ),
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                  onChanged: (value) {
                    setState(() {}); // Update preview
                  },
                ),
                
                const SizedBox(height: 24),
                
                // Color Selection
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          languageProvider.isArabic ? 'اللون' : 'Color',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: _availableColors.map((color) {
                            final isSelected = _selectedColor == color;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedColor = color;
                                });
                              },
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected ? Colors.black : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 20,
                                      )
                                    : null,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Icon Selection
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          languageProvider.isArabic ? 'الأيقونة' : 'Icon',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 6,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: _availableIcons.length,
                          itemBuilder: (context, index) {
                            final iconName = _availableIcons.keys.elementAt(index);
                            final iconData = _availableIcons[iconName]!;
                            final isSelected = _selectedIcon == iconName;
                            
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedIcon = iconName;
                                });
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? _selectedColor.withOpacity(0.2)
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isSelected
                                        ? _selectedColor
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  iconData,
                                  color: isSelected
                                      ? _selectedColor
                                      : Colors.grey.shade600,
                                  size: 20,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveSection,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            _isEditing
                                ? (languageProvider.isArabic ? 'تحديث القسم' : 'Update Section')
                                : (languageProvider.isArabic ? 'إضافة القسم' : 'Add Section'),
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

  Future<void> _saveSection() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final sectionProvider = context.read<SectionProvider>();
      
      final section = Section(
        id: _isEditing ? widget.section!.id : null,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        colorValue: _selectedColor.value,
        iconName: _selectedIcon,
        sortOrder: _isEditing ? widget.section!.sortOrder : sectionProvider.getNextSortOrder(),
        createdAt: _isEditing ? widget.section!.createdAt : null,
      );
      
      if (_isEditing) {
        await sectionProvider.updateSection(section);
      } else {
        await sectionProvider.addSection(section);
      }

      if (mounted) {
        final languageProvider = context.read<LanguageProvider>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? (languageProvider.isArabic ? 'تم تحديث القسم بنجاح' : 'Section updated successfully')
                  : (languageProvider.isArabic ? 'تم إضافة القسم بنجاح' : 'Section added successfully'),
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
                  ? 'حدث خطأ أثناء حفظ القسم'
                  : 'Error occurred while saving section',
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

